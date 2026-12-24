//
//  AppDelegate.swift
//  
//
//  Created by Yefga on 28/03/26.
//

import Cocoa
import Combine
import SwiftUI
#if canImport(Sparkle)
import Sparkle
#endif

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var cancellables = Set<AnyCancellable>()
    
    #if canImport(Sparkle)
    private var updaterController: SPUStandardUpdaterController?
    #endif
    private let updaterService = UpdaterService()

    let appModel = AppModel()
    private lazy var shortcutService = ShortcutService(appModel: appModel)
    private let switchNoticeController = SwitchNoticeController()

    // MARK: - NSApplicationDelegate

    func applicationDidFinishLaunching(_ notification: Notification) {
        appModel.loadOnLaunch()
        setupStatusItem()
        setupPopover()
        shortcutService.start()
        setupSwitchNotice()
        
        // Initialize Sparkle Updater
        #if canImport(Sparkle)
        updaterController = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: updaterService,
            userDriverDelegate: updaterService
        )
        
        if let updater = updaterController?.updater {
            updaterService.setup(with: updater)
        }
        #endif
    }

    // MARK: - Status Item

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(
            withLength: NSStatusItem.variableLength
        )

        if let button = statusItem?.button {
            if let image = NSImage(named: "img_status_bar") {
                image.isTemplate = true
                button.image = image
            } else {
                button.image = NSImage(
                    systemSymbolName: Constants.SystemImage.info,
                    accessibilityDescription: Constants.Strings.appName
                )
                button.image?.size = NSSize(
                    width: Constants.Layout.statusBarIconSize,
                    height: Constants.Layout.statusBarIconSize
                )
            }
            button.action = #selector(togglePopover(_:))
            button.target = self
            button.imagePosition = .imageLeading
        }

        // `@Published` emits in `willSet`, so the model still holds the previous
        // value while the subscriber runs. Hopping to the next main-queue turn
        // guarantees the title is built from the committed state.
        Publishers.CombineLatest4(
            appModel.$statusBarDisplayMode,
            appModel.$activeProfileID,
            appModel.$availableProfiles,
            appModel.$availableSSHKeyCount
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _, _, _, _ in
            self?.updateStatusItemTitle()
        }
        .store(in: &cancellables)

        updateStatusItemTitle()
    }

    private func updateStatusItemTitle() {
        guard let button = statusItem?.button else { return }

        let spacing = "\u{00A0}"
        guard let title = appModel.statusBarTitle, !title.isEmpty else {
            button.imagePosition = .imageOnly
            button.title = ""
            return
        }

        button.imagePosition = .imageLeading
        button.title = spacing + title
    }

    // MARK: - Switch Notice

    private func setupSwitchNotice() {
        appModel.switchOutcomes
            .sink { [weak self] outcome in
                guard let self, appModel.showsSwitchNotice else { return }
                switchNoticeController.show(outcome)
            }
            .store(in: &cancellables)
    }

    // MARK: - Popover

    private func setupPopover() {
        let contentView = MenuBarView()
            .environmentObject(appModel)
            .environmentObject(updaterService)

        let popover = NSPopover()
        popover.contentSize = NSSize(
            width: Constants.Layout.popoverWidth,
            height: Constants.Layout.popoverHeight
        )
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(rootView: contentView)

        self.popover = popover
    }

    @objc private func togglePopover(_ sender: AnyObject?) {
        guard let popover, let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(
                relativeTo: button.bounds,
                of: button,
                preferredEdge: .minY
            )
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    @objc func checkForUpdates(_ sender: Any?) {
        #if canImport(Sparkle)
        updaterController?.checkForUpdates(sender)
        #endif
    }
}
