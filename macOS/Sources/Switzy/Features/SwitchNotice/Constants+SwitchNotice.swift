//
//  Constants+SwitchNotice.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import SwiftUI

extension Constants {
    enum SwitchNotice {
        static let width: CGFloat = 340
        static let contentHeight: CGFloat = 60
        static let pillTopGap: CGFloat = 8
        /// Room around the shape for the spring's overshoot and the shadow.
        static let panelMargin: CGFloat = 24
        static let topCornerRadius: CGFloat = 8
        static let bottomCornerRadius: CGFloat = 20
        static let collapsedCornerRadius: CGFloat = 8
        static let iconSize: CGFloat = 24
        static let springResponse: Double = 0.38
        static let springDamping: Double = 0.78
        static let fadeDuration: Double = 0.2
        static let shadowOpacity: Double = 0.35
        static let shadowRadius: CGFloat = 10
        static let successDuration: Duration = .seconds(2)
        /// Problems carry more text and matter more, so they stay longer.
        static let problemDuration: Duration = .seconds(5)
        static let collapseDuration: Duration = .milliseconds(450)
    }
}
