//
//  ProfileFormViewModel.swift
//  
//
//  Created by Yefga on 28/03/26.
//

import KeyboardShortcuts
import SwiftUI

@MainActor
final class ProfileFormViewModel: ObservableObject {
    @Published var profileName: String = ""
    @Published var gitUserName: String = ""
    @Published var gitEmail: String = ""
    @Published var gitProvider: GitProvider = .other
    @Published var selectedSSHKey: String = ""
    @Published var selectedSigningKey: String = ""
    @Published var directoryRules: [String] = []
    @Published var shortcut: KeyboardShortcuts.Shortcut?
    @Published var availableKeys: [String] = []

    @Published var isCreatingNewProfile: Bool = false
    @Published var showForm: Bool = false
    
    var isFormValid: Bool {
        !profileName.trimmingCharacters(in: .whitespaces).isEmpty
            && !gitUserName.trimmingCharacters(in: .whitespaces).isEmpty
            && !gitEmail.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    func loadProfile(currentProfile: GitProfile?) {
        guard let profile = currentProfile else { return }
        profileName = profile.name
        gitUserName = profile.userName
        gitEmail = profile.userEmail
        gitProvider = profile.resolvedGitProvider
        selectedSSHKey = profile.sshKeyPath ?? ""
        selectedSigningKey = profile.signingKey ?? ""
        directoryRules = profile.resolvedDirectoryRules
        shortcut = KeyboardShortcuts.getShortcut(for: .profile(profile.id))
    }

    func resetForm() {
        profileName = ""
        gitUserName = ""
        gitEmail = ""
        gitProvider = .other
        selectedSSHKey = ""
        selectedSigningKey = ""
        directoryRules = []
        shortcut = nil
    }

    func addDirectoryRule(_ directory: String) {
        guard !directoryRules.contains(directory) else { return }
        directoryRules.append(directory)
    }

    func removeDirectoryRule(_ directory: String) {
        directoryRules.removeAll { $0 == directory }
    }

    func saveProfile(appModel: AppModel, currentProfile: GitProfile?) {
        if isCreatingNewProfile {
            let newProfile = GitProfile(
                name: profileName,
                userName: gitUserName,
                userEmail: gitEmail,
                gitProvider: gitProvider,
                signingKey: selectedSigningKey.isEmpty ? nil : selectedSigningKey,
                sshKeyPath: selectedSSHKey.isEmpty ? nil : selectedSSHKey,
                directoryRules: directoryRules.isEmpty ? nil : directoryRules
            )
            appModel.addOrUpdateProfile(newProfile)
            KeyboardShortcuts.setShortcut(shortcut, for: .profile(newProfile.id))
            appModel.selectedProfileID = newProfile.id
            withAnimation {
                isCreatingNewProfile = false
                showForm = false
            }
        } else {
            guard let existing = currentProfile else { return }
            var updated = existing
            updated.name = profileName
            updated.userName = gitUserName
            updated.userEmail = gitEmail
            updated.gitProvider = gitProvider
            updated.signingKey = selectedSigningKey.isEmpty ? nil : selectedSigningKey
            updated.sshKeyPath = selectedSSHKey.isEmpty ? nil : selectedSSHKey
            updated.directoryRules = directoryRules.isEmpty ? nil : directoryRules
            appModel.addOrUpdateProfile(updated)
            KeyboardShortcuts.setShortcut(shortcut, for: .profile(updated.id))
            withAnimation {
                showForm = false
            }
        }
    }

    func scanSSHKeys() {
        let service = SSHKeyService()
        Task { [weak self] in
            if let keys = try? await service.scanKeys() {
                // Ensure we don't update if task was cancelled
                if !Task.isCancelled {
                    self?.availableKeys = keys.map(\.privateKeyPath)
                }
            }
        }
    }
    
    func toggleFormState(appModel: AppModel) {
        withAnimation(.easeInOut(duration: Constants.Animation.defaultDuration)) {
            if !showForm {
                showForm = true
                isCreatingNewProfile = true
                resetForm()
            } else if isCreatingNewProfile {
                showForm = false
                isCreatingNewProfile = false
            } else {
                isCreatingNewProfile = true
                resetForm()
            }
        }
    }
}
