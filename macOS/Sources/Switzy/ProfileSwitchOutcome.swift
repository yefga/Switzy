//
//  ProfileSwitchOutcome.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import Foundation

/// How a switch the user asked for ended.
struct ProfileSwitchOutcome {
    enum Result: Equatable {
        case switched
        /// The identity changed, but `ssh-add` rejected the profile's key.
        case switchedWithoutKey
        case failed(String)
    }

    let profile: GitProfile
    let result: Result
}
