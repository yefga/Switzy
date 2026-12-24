//
//  ShortcutService.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import Combine
import Foundation
import KeyboardShortcuts

extension Constants {
    /// Stored in user defaults by KeyboardShortcuts. Names must not contain a dot.
    enum ShortcutName {
        static let nextProfile = "nextProfile"
        static let profilePrefix = "profile-"
    }
}

extension KeyboardShortcuts.Name {
    static let nextProfile = Self(Constants.ShortcutName.nextProfile)

    static func profile(_ id: UUID) -> Self {
        Self(Constants.ShortcutName.profilePrefix + id.uuidString)
    }
}

/// Connects global shortcuts to profile switching, and keeps the per-profile
/// ones in step with the saved profiles.
@MainActor
final class ShortcutService {

    private let appModel: AppModel
    private var registeredIDs = Set<UUID>()
    private var profilesCancellable: AnyCancellable?

    init(appModel: AppModel) {
        self.appModel = appModel
    }

    func start() {
        KeyboardShortcuts.onKeyDown(for: .nextProfile) { [weak self] in
            self?.appModel.requestSwitchToNextProfile()
        }

        profilesCancellable = appModel.$availableProfiles
            .map { Set($0.map(\.id)) }
            .removeDuplicates()
            .sink { [weak self] ids in
                self?.syncProfileShortcuts(with: ids)
            }
    }

    private func syncProfileShortcuts(with ids: Set<UUID>) {
        for id in ids.subtracting(registeredIDs) {
            KeyboardShortcuts.onKeyDown(for: .profile(id)) { [weak self] in
                self?.switchToProfile(id: id)
            }
        }

        // Forget a deleted profile's keys so they can be assigned again.
        for id in registeredIDs.subtracting(ids) {
            KeyboardShortcuts.removeHandler(for: .profile(id))
            KeyboardShortcuts.setShortcut(nil, for: .profile(id))
        }

        registeredIDs = ids
    }

    private func switchToProfile(id: UUID) {
        guard let profile = appModel.availableProfiles.first(where: { $0.id == id }) else { return }
        appModel.requestSwitch(to: profile)
    }

    // MARK: - Validation

    /// The recorder checks macOS and menu shortcuts but not Switzy's own, and
    /// one key combination would otherwise trigger two switches.
    static func validate(
        _ shortcut: KeyboardShortcuts.Shortcut,
        for name: KeyboardShortcuts.Name?,
        profiles: [GitProfile]
    ) -> KeyboardShortcuts.ValidationResult {
        if name != .nextProfile, KeyboardShortcuts.getShortcut(for: .nextProfile) == shortcut {
            return .disallow(reason: Constants.Strings.shortcutUsedByNextProfile)
        }

        let owner = profiles.first { profile in
            let profileName = KeyboardShortcuts.Name.profile(profile.id)
            return profileName != name && KeyboardShortcuts.getShortcut(for: profileName) == shortcut
        }
        if let owner {
            return .disallow(reason: Constants.Strings.shortcutUsed(byProfile: owner.name))
        }
        return .allow
    }
}
