//
//  SwitchNoticeViewModel.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import SwiftUI

@MainActor
final class SwitchNoticeViewModel: ObservableObject {
    @Published var outcome: ProfileSwitchOutcome?
    @Published var isExpanded = false
    /// Size of the hardware notch, or nil on a display without one.
    @Published var notchSize: CGSize?

    var title: String {
        guard let outcome else { return "" }

        switch outcome.result {
        case .switched, .switchedWithoutKey: return outcome.profile.name
        case .failed: return Constants.Strings.switchFailed
        }
    }

    var detail: String {
        guard let outcome else { return "" }

        switch outcome.result {
        case .switched: return Constants.Strings.globalIdentity(email: outcome.profile.userEmail)
        case .switchedWithoutKey: return Constants.Strings.sshKeyNotAdded
        case .failed(let message): return message
        }
    }

    var systemImage: String {
        switch outcome?.result {
        case .switched, nil: return Constants.SystemImage.checkmark
        case .switchedWithoutKey: return Constants.SystemImage.warning
        case .failed: return Constants.SystemImage.failure
        }
    }

    var tint: Color {
        switch outcome?.result {
        case .switched, nil: return .green
        case .switchedWithoutKey: return .orange
        case .failed: return .red
        }
    }

    var duration: Duration {
        outcome?.result == .switched
            ? Constants.SwitchNotice.successDuration
            : Constants.SwitchNotice.problemDuration
    }
}
