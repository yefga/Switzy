//
//  GitProfile.swift
//  Switzy
//
//  Created by Yefga on 26/03/2026
//

import Foundation

enum GitProvider: String, CaseIterable, Codable, Identifiable {
    case github
    case gitlab
    case bitbucket
    case azureDevOps
    case codeberg
    case other

    var id: String { rawValue }
}

struct GitProfile: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var userName: String
    var userEmail: String
    var gitProvider: GitProvider?
    var signingKey: String?
    var sshKeyPath: String?
    var isActive: Bool
    /// Directories whose repositories use this profile via an `includeIf` rule.
    /// Optional so profiles saved before directory rules existed still decode.
    var directoryRules: [String]?

    init(
        id: UUID = UUID(),
        name: String,
        userName: String,
        userEmail: String,
        gitProvider: GitProvider? = nil,
        signingKey: String? = nil,
        sshKeyPath: String? = nil,
        isActive: Bool = false,
        directoryRules: [String]? = nil
    ) {
        self.id = id
        self.name = name
        self.userName = userName
        self.userEmail = userEmail
        self.gitProvider = gitProvider
        self.signingKey = signingKey
        self.sshKeyPath = sshKeyPath
        self.isActive = isActive
        self.directoryRules = directoryRules
    }

    var resolvedGitProvider: GitProvider {
        gitProvider ?? .other
    }

    var resolvedDirectoryRules: [String] {
        directoryRules ?? []
    }

    /// An SSH signing key is given as a path; a GPG key is a key id.
    var usesSSHSigningKey: Bool {
        guard let signingKey else { return false }
        return signingKey.hasPrefix("/") || signingKey.hasPrefix("~") || signingKey.contains(".ssh/")
    }
}

extension GitProfile {
    static let example = GitProfile(
        name: "Personal",
        userName: "John Doe",
        userEmail: "john@personal.com",
        sshKeyPath: "~/.ssh/id_ed25519",
        isActive: true
    )

    static let examples: [GitProfile] = [
        GitProfile(
            name: "Personal",
            userName: "John Doe",
            userEmail: "john@personal.com",
            sshKeyPath: "~/.ssh/id_ed25519_personal",
            isActive: true
        ),
        GitProfile(
            name: "Work",
            userName: "John Doe",
            userEmail: "john.doe@company.com",
            sshKeyPath: "~/.ssh/id_ed25519_work",
            isActive: false
        ),
    ]
}
