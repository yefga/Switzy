//
//  ProfileFormView.swift
//  
//
//  Created by Yefga on 28/03/26.
//

import KeyboardShortcuts
import SwiftUI

struct ProfileFormView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var managementViewModel: ManagementViewModel
    @StateObject private var viewModel = ProfileFormViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Constants.Spacing.xxxxl) {
                    if managementViewModel.showProfileForm {
                        profileForm
                    }
                    existingProfilesList
                }
                .padding(Constants.Spacing.xxxxl)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onChange(of: appModel.selectedProfileID) { _ in
            if managementViewModel.showProfileForm && !managementViewModel.isCreatingNewProfile {
                viewModel.loadProfile(currentProfile: appModel.selectedProfile)
            }
        }
        .onAppear {
            if appModel.availableProfiles.isEmpty {
                managementViewModel.showProfileForm = true
                managementViewModel.isCreatingNewProfile = true
            }
            viewModel.loadProfile(currentProfile: appModel.selectedProfile)
            viewModel.scanSSHKeys()
        }
        .onExitCommand {
            if managementViewModel.showProfileForm {
                withAnimation(.easeInOut(duration: Constants.Animation.defaultDuration)) {
                    managementViewModel.showProfileForm = false
                    managementViewModel.isCreatingNewProfile = false
                }
            }
        }
        // Sync local view model state with global management state
        .onChange(of: managementViewModel.isCreatingNewProfile) { isCreating in
            viewModel.isCreatingNewProfile = isCreating
            if isCreating {
                viewModel.resetForm()
            }
        }
        .onChange(of: managementViewModel.showProfileForm) { show in
            viewModel.showForm = show
        }
        // And vice-versa for when save is clicked
        .onChange(of: viewModel.showForm) { show in
            managementViewModel.showProfileForm = show
        }
        .onChange(of: viewModel.isCreatingNewProfile) { isCreating in
            managementViewModel.isCreatingNewProfile = isCreating
        }
    }

    // MARK: - Form

    @ViewBuilder
    private var profileForm: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxxl) {
            identitySection
            sshKeySection
            signingKeySection
            folderRulesSection
            shortcutSection
            saveButton
        }
        .padding(Constants.Spacing.xxxl)
        .panelBackground(cornerRadius: Constants.Layout.cornerRadius)
    }

    @ViewBuilder
    private var identitySection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxxl) {
            Text(Constants.Strings.identity)
                .font(.system(
                    size: Constants.FontSize.caption,
                    weight: .semibold
                ))
                .foregroundStyle(.secondary)

            formField(
                label: Constants.Placeholder.profileName,
                text: $viewModel.profileName
            )

            formField(
                label: Constants.Placeholder.gitUserName,
                text: $viewModel.gitUserName
            )

            formField(
                label: Constants.Placeholder.gitEmail,
                text: $viewModel.gitEmail
            )

            VStack(alignment: .leading, spacing: Constants.Spacing.sm) {
                Text(Constants.Label.gitHost)
                    .font(.system(size: Constants.FontSize.caption))
                    .foregroundStyle(.tertiary)

                Picker("", selection: $viewModel.gitProvider) {
                    ForEach(GitProvider.allCases) { provider in
                        Text(provider.displayName).tag(provider)
                    }
                }
                .labelsHidden()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    @ViewBuilder
    private var sshKeySection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxl) {
            Text(Constants.Label.sshKey)
                .font(.system(
                    size: Constants.FontSize.caption,
                    weight: .semibold
                ))
                .foregroundStyle(.secondary)

            HStack {
                if viewModel.availableKeys.isEmpty {
                    Text(Constants.Strings.selectYourKey)
                        .font(.system(size: Constants.FontSize.body))
                        .foregroundStyle(.tertiary)
                } else {
                    Picker("", selection: $viewModel.selectedSSHKey) {
                        Text(Constants.Strings.selectYourKey).tag("")
                        ForEach(viewModel.availableKeys, id: \.self) { key in
                            Text((key as NSString).lastPathComponent).tag(key)
                        }
                    }
                    .labelsHidden()
                }

                Spacer()
            }
        }
    }

    @ViewBuilder
    private var signingKeySection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxl) {
            Text(Constants.Label.signingKey)
                .font(.system(
                    size: Constants.FontSize.caption,
                    weight: .semibold
                ))
                .foregroundStyle(.secondary)

            HStack {
                if viewModel.availableKeys.isEmpty {
                    Text(Constants.Strings.selectYourKey)
                        .font(.system(size: Constants.FontSize.body))
                        .foregroundStyle(.tertiary)
                } else {
                    Picker("", selection: $viewModel.selectedSigningKey) {
                        Text(Constants.Strings.noSigningKey).tag("")
                        ForEach(viewModel.availableKeys, id: \.self) { key in
                            Text((key as NSString).lastPathComponent).tag(key)
                        }
                    }
                    .labelsHidden()
                }

                Spacer()
            }
        }
    }

    @ViewBuilder
    private var folderRulesSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxl) {
            VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                Text(Constants.Label.folderRules)
                    .font(.system(
                        size: Constants.FontSize.caption,
                        weight: .semibold
                    ))
                    .foregroundStyle(.secondary)

                Text(Constants.Strings.folderRulesHint)
                    .font(.system(size: Constants.FontSize.caption))
                    .foregroundStyle(.tertiary)
            }

            if viewModel.directoryRules.isEmpty {
                Text(Constants.Strings.noFolderRules)
                    .font(.system(size: Constants.FontSize.body))
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(viewModel.directoryRules, id: \.self) { directory in
                    folderRuleRow(directory)
                }
            }

            Button {
                chooseDirectory()
            } label: {
                HStack(spacing: Constants.Spacing.sm) {
                    Image(systemName: Constants.SystemImage.plusCircle)
                    Text(Constants.Strings.addFolder)
                }
                .font(.system(size: Constants.FontSize.body))
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
        }
    }

    @ViewBuilder
    private var shortcutSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxl) {
            VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                Text(Constants.Label.shortcut)
                    .font(.system(
                        size: Constants.FontSize.caption,
                        weight: .semibold
                    ))
                    .foregroundStyle(.secondary)

                Text(Constants.Strings.profileShortcutHint)
                    .font(.system(size: Constants.FontSize.caption))
                    .foregroundStyle(.tertiary)
            }

            KeyboardShortcuts.Recorder(shortcut: $viewModel.shortcut)
                .shortcutValidation { shortcut in
                    ShortcutService.validate(
                        shortcut,
                        for: viewModel.isCreatingNewProfile
                            ? nil
                            : appModel.selectedProfile.map { .profile($0.id) },
                        profiles: appModel.availableProfiles
                    )
                }
                .accessibilityLabel(Constants.Strings.profileShortcutHint)
        }
    }

    @ViewBuilder
    private func folderRuleRow(_ directory: String) -> some View {
        HStack(spacing: Constants.Spacing.lg) {
            Image(systemName: Constants.SystemImage.folder)
                .font(.system(size: Constants.FontSize.caption))
                .foregroundStyle(.tertiary)

            Text(abbreviated(directory))
                .font(.system(size: Constants.FontSize.body))
                .lineLimit(1)
                .truncationMode(.head)

            Spacer()

            Button {
                viewModel.removeDirectoryRule(directory)
            } label: {
                Image(systemName: Constants.SystemImage.minusCircle)
                    .font(.system(size: Constants.FontSize.body))
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
        }
    }

    private func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        viewModel.addDirectoryRule(url.path)
    }

    private func abbreviated(_ path: String) -> String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        guard path.hasPrefix(home) else { return path }
        return "~" + path.dropFirst(home.count)
    }

    @ViewBuilder
    private func formField(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.sm) {
            Text(label)
                .font(.system(size: Constants.FontSize.caption))
                .foregroundStyle(.tertiary)

            TextField("", text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: Constants.FontSize.body))
        }
    }

    @ViewBuilder
    private var saveButton: some View {
        Button {
            viewModel.saveProfile(appModel: appModel, currentProfile: appModel.selectedProfile)
        } label: {
            Text(viewModel.isCreatingNewProfile
                ? Constants.Strings.createProfile
                : Constants.Strings.saveChanges
            )
                .font(.system(
                    size: Constants.FontSize.body,
                    weight: .semibold
                ))
                .frame(maxWidth: .infinity)
                .padding(.vertical, Constants.Spacing.lg)
        }
        .disabled(!viewModel.isFormValid)
        .buttonStyle(.borderedProminent)
    }

    // MARK: - List

    @ViewBuilder
    private var existingProfilesList: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xxl) {
            ForEach(appModel.availableProfiles) { profile in
                if !viewModel.showForm || (viewModel.showForm && !viewModel.isCreatingNewProfile && appModel.selectedProfileID == profile.id) {
                    ProfileRowView(
                        viewModel: viewModel,
                        profile: profile,
                        isSelected: appModel.selectedProfileID == profile.id
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
    }
}
