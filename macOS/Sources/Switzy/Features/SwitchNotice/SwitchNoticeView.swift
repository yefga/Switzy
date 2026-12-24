//
//  SwitchNoticeView.swift
//  Switzy
//
//  Created by Yefga on 24/12/2026.
//

import SwiftUI

struct SwitchNoticeView: View {
    @ObservedObject var viewModel: SwitchNoticeViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        notice
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .environment(\.colorScheme, .dark)
            .animation(animation, value: viewModel.isExpanded)
    }

    @ViewBuilder
    private var notice: some View {
        if let notchSize = viewModel.notchSize {
            notchNotice(notchSize: notchSize)
        } else {
            pillNotice
        }
    }

    // MARK: - Notch

    /// Grows out of the hardware notch. Collapsed, it is the notch's own size
    /// and black, so it cannot be told apart from it.
    @ViewBuilder
    private func notchNotice(notchSize: CGSize) -> some View {
        let isLarge = viewModel.isExpanded || reduceMotion

        content
            .frame(width: Constants.SwitchNotice.width, height: Constants.SwitchNotice.contentHeight)
            .opacity(viewModel.isExpanded ? 1 : 0)
            .padding(.top, notchSize.height)
            .frame(
                width: isLarge ? Constants.SwitchNotice.width : notchSize.width,
                height: isLarge ? notchSize.height + Constants.SwitchNotice.contentHeight : notchSize.height,
                alignment: .top
            )
            .background(Color.black)
            .clipShape(
                NotchShape(
                    topRadius: isLarge ? Constants.SwitchNotice.topCornerRadius : 0,
                    bottomRadius: isLarge
                        ? Constants.SwitchNotice.bottomCornerRadius
                        : Constants.SwitchNotice.collapsedCornerRadius
                )
            )
            .opacity(reduceMotion && !viewModel.isExpanded ? 0 : 1)
    }

    // MARK: - Pill

    @ViewBuilder
    private var pillNotice: some View {
        let hiddenOffset = reduceMotion ? 0 : -Constants.SwitchNotice.contentHeight / 2

        content
            .frame(width: Constants.SwitchNotice.width, height: Constants.SwitchNotice.contentHeight)
            .background(Color.black)
            .clipShape(Capsule(style: .continuous))
            .shadow(
                color: .black.opacity(Constants.SwitchNotice.shadowOpacity),
                radius: Constants.SwitchNotice.shadowRadius
            )
            .padding(.top, Constants.SwitchNotice.pillTopGap)
            .offset(y: viewModel.isExpanded ? 0 : hiddenOffset)
            .opacity(viewModel.isExpanded ? 1 : 0)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        HStack(spacing: Constants.Spacing.xxl) {
            Image(systemName: viewModel.systemImage)
                .font(.system(size: Constants.SwitchNotice.iconSize))
                .foregroundStyle(viewModel.tint)

            VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                Text(viewModel.title)
                    .font(.system(size: Constants.FontSize.body, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(viewModel.detail)
                    .font(.system(size: Constants.FontSize.caption))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let provider = viewModel.outcome?.profile.resolvedGitProvider {
                GitProviderBadge(provider: provider)
            }
        }
        .padding(.horizontal, Constants.Spacing.xxxxl)
    }

    private var animation: Animation {
        reduceMotion
            ? .easeInOut(duration: Constants.SwitchNotice.fadeDuration)
            : .spring(
                response: Constants.SwitchNotice.springResponse,
                dampingFraction: Constants.SwitchNotice.springDamping
            )
    }
}
