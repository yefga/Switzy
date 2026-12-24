//
//  SwitchNoticeController.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import Cocoa
import SwiftUI

/// Shows the result of a switch at the notch, or below the menu bar on displays
/// without one. The panel never takes focus or clicks, so whatever the user is
/// typing in when they press the shortcut keeps its focus.
@MainActor
final class SwitchNoticeController {

    private let viewModel = SwitchNoticeViewModel()
    private var panel: NSPanel?
    private var dismissTask: Task<Void, Never>?

    deinit {
        dismissTask?.cancel()
    }

    func show(_ outcome: ProfileSwitchOutcome) {
        // The screen with keyboard focus, which is where the user is looking.
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }

        dismissTask?.cancel()

        let panel = panel ?? makePanel()
        self.panel = panel

        viewModel.outcome = outcome
        viewModel.notchSize = screen.notchSize
        panel.setFrame(panelFrame(on: screen), display: true)
        panel.orderFrontRegardless()
        announce()

        dismissTask = Task { [weak self, viewModel] in
            // Let the collapsed state render first, so there is something to grow from.
            await Task.yield()
            guard !Task.isCancelled else { return }
            viewModel.isExpanded = true

            try? await Task.sleep(for: viewModel.duration)
            guard !Task.isCancelled else { return }
            viewModel.isExpanded = false

            try? await Task.sleep(for: Constants.SwitchNotice.collapseDuration)
            guard !Task.isCancelled else { return }
            self?.panel?.orderOut(nil)
        }
    }

    // MARK: - Private Helpers

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.contentView = NSHostingView(
            rootView: SwitchNoticeView(viewModel: viewModel).ignoresSafeArea()
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        // Above the menu bar, and present in every space including full screen.
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        return panel
    }

    private func panelFrame(on screen: NSScreen) -> NSRect {
        let margin = Constants.SwitchNotice.panelMargin
        let width = Constants.SwitchNotice.width + margin * 2
        let height = (screen.notchSize?.height ?? 0) + Constants.SwitchNotice.contentHeight + margin
        let top = screen.notchSize == nil ? screen.visibleFrame.maxY : screen.frame.maxY

        return NSRect(
            x: screen.frame.midX - width / 2,
            y: top - height,
            width: width,
            height: height
        )
    }

    private func announce() {
        NSAccessibility.post(
            element: NSApp as Any,
            notification: .announcementRequested,
            userInfo: [
                .announcement: Constants.Strings.announcement(
                    title: viewModel.title,
                    detail: viewModel.detail
                ),
                .priority: NSAccessibilityPriorityLevel.high.rawValue
            ]
        )
    }
}

// MARK: - Notch Geometry

private extension NSScreen {
    /// The gap between the two menu bar areas beside the camera housing.
    var notchSize: CGSize? {
        guard
            safeAreaInsets.top > 0,
            let left = auxiliaryTopLeftArea,
            let right = auxiliaryTopRightArea
        else {
            return nil
        }
        return CGSize(width: right.minX - left.maxX, height: safeAreaInsets.top)
    }
}
