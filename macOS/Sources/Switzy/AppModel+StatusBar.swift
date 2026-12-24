//
//  AppModel+StatusBar.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import Foundation

// MARK: - Status Bar

extension AppModel {

    var statusBarTitle: String? {
        switch statusBarDisplayMode {
        case .iconOnly:
            return nil
        case .activeProfile:
            return activeProfileStatusTitle
        case .profileCount:
            return Constants.Strings.profileCount(availableProfiles.count)
        case .sshKeyCount:
            return Constants.Strings.sshKeyCount(availableSSHKeyCount)
        }
    }

    func statusBarOptionLabel(for mode: Constants.StatusBarDisplayMode) -> String {
        if mode == .iconOnly {
            return mode.title
        }
        return Constants.Strings.settingOption(
            title: mode.title,
            value: statusBarValue(for: mode)
        )
    }

    func statusBarValue(for mode: Constants.StatusBarDisplayMode) -> String {
        switch mode {
        case .iconOnly:
            return Constants.Strings.noAdditionalText
        case .activeProfile:
            return activeProfileStatusTitle
        case .profileCount:
            return Constants.Strings.profileCount(availableProfiles.count)
        case .sshKeyCount:
            return Constants.Strings.sshKeyCount(availableSSHKeyCount)
        }
    }

    private var activeProfileStatusTitle: String {
        guard let activeProfile else {
            return Constants.Strings.noActiveProfile
        }

        return Constants.Strings.profilePlatform(
            name: activeProfile.name,
            platform: activeProfile.resolvedGitProvider.statusBarName
        )
    }
}
