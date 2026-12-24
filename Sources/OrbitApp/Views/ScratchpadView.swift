import AppKit
import SwiftUI
import OrbitCore

struct ScratchpadView: View {
    @Bindable var vm: OrbitViewModel
    let palette: OrbitPalette

    @State private var renamingTabID: UUID?
    @State private var renameDraft: String = ""
    @State private var hoveredTabID: UUID?
    @State private var currentLineOrSelection: String = ""
    @FocusState private var isRenameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Tab strip with full-capsule click targets & double-click rename
            HStack(spacing: 6) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(vm.snapshot.scratchTabs) { tab in
                            tabChip(for: tab)
                        }

                        OrbitIconButton(
                            icon: "plus",
                            palette: palette,
                            size: 24,
                            iconSize: 10.5,
                            cornerRadius: 12,
                            persistentFill: palette.surfaceCard.opacity(0.65),
                            tooltip: vm.s.tipNewScratchSheet
                        ) {
                            vm.addScratchTab()
                        }
                    }
                }

                Spacer(minLength: 4)

                OrbitIconButton(
                    icon: "doc.on.doc",
                    palette: palette,
                    size: 26,
                    iconSize: 10.5,
                    cornerRadius: 7,
                    persistentFill: palette.surfaceSunken,
                    tooltip: vm.s.tipCopySheet
                ) {
                    if let content = vm.activeScratchTab?.content {
                        vm.copyText(content, toast: vm.s.toastCopiedSheet)
                    }
                }

                OrbitPillButton(
                    title: vm.s.actionToFocus,
                    icon: "arrow.up.right",
                    palette: palette,
                    tooltip: vm.s.tipSendCurrentLine
                ) {
                    let candidate = currentLineOrSelection.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !candidate.isEmpty {
                        vm.sendLineToFocus(candidate)
                    } else if let content = vm.activeScratchTab?.content,
                              let firstLine = content.components(separatedBy: "\n").first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
                        vm.sendLineToFocus(firstLine)
                    }
                }
            }

            // Clean full-width plain Markdown editor
            if let tab = vm.activeScratchTab {
                PlainScratchEditorRepresentable(
                    text: Binding(
                        get: { tab.content },
                        set: { vm.updateScratchContent($0) }
                    ),
                    tabID: tab.id,
                    isDark: palette.isDark,
                    onSelectionOrLineChanged: { text in
                        currentLineOrSelection = text
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(palette.surfaceSunken)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.7)
                )

                HStack(spacing: 8) {
                    Text(vm.s.scratchHintAutoSave)
                        .font(.system(size: 10))
                        .foregroundStyle(palette.inkTertiary)
                    Spacer()
                    Text(vm.s.scratchStats(lines: lineCount(for: tab.content), chars: tab.content.count))
                        .font(OrbitTypography.mono(10))
                        .monospacedDigit()
                        .foregroundStyle(palette.inkTertiary)
                }
                .padding(.horizontal, 4)
            }
        }
    }

    @ViewBuilder
    private func tabChip(for tab: ScratchTab) -> some View {
        let selected = (vm.activeScratchTab?.id == tab.id)
        let hovered = (hoveredTabID == tab.id)
        let isRenaming = (renamingTabID == tab.id)

        if isRenaming {
            TextField("", text: $renameDraft)
                .textFieldStyle(.plain)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(palette.inkPrimary)
                .frame(width: 92)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .focused($isRenameFocused)
                .background(palette.surfaceRaised, in: Capsule())
                .overlay(Capsule().strokeBorder(palette.orbitCyan.opacity(0.75), lineWidth: 0.9))
                .onSubmit {
                    commitRename(tab.id)
                }
                .onChange(of: isRenameFocused) { _, focused in
                    if !focused && renamingTabID == tab.id {
                        commitRename(tab.id)
                    }
                }
        } else {
            HStack(spacing: 5) {
                Text(tab.title)
                    .font(.system(size: 11, weight: selected ? .semibold : .medium))
                    .foregroundStyle(selected ? palette.inkPrimary : (hovered ? palette.inkPrimary : palette.inkSecondary))
                    .lineLimit(1)

                if selected && vm.snapshot.scratchTabs.count > 1 {
                    OrbitIconButton(icon: "xmark", palette: palette, size: 15, iconSize: 7.5, cornerRadius: 7.5) {
                        vm.deleteScratchTab(tab.id)
                    }
                }
            }
            .padding(.leading, 10)
            .padding(.trailing, (selected && vm.snapshot.scratchTabs.count > 1) ? 4 : 10)
            .padding(.vertical, 4.5)
            .background(
                selected ? palette.surfaceRaised : (hovered ? palette.surfaceCardHover : palette.surfaceCard.opacity(0.6)),
                in: Capsule()
            )
            .overlay(
                Capsule().strokeBorder(selected ? palette.hairlineStrong : palette.hairline.opacity(hovered ? 0.9 : 0.55), lineWidth: 0.6)
            )
            .contentShape(Capsule())
            .onTapGesture(count: 2) {
                vm.selectScratchTab(tab.id)
                renameDraft = tab.title
                renamingTabID = tab.id
                isRenameFocused = true
            }
            .onTapGesture(count: 1) {
                vm.selectScratchTab(tab.id)
            }
            .onHover { isHover in
                if isHover {
                    hoveredTabID = tab.id
                } else if hoveredTabID == tab.id {
                    hoveredTabID = nil
                }
            }
            .help(vm.s.tipRenameTab)
        }
    }

    private func commitRename(_ id: UUID) {
        vm.renameScratchTab(id, title: renameDraft)
        renamingTabID = nil
    }

    private func lineCount(for text: String) -> Int {
        guard !text.isEmpty else { return 0 }
        return text.components(separatedBy: "\n").count
    }
}

private struct PlainScratchEditorRepresentable: NSViewRepresentable {
    @Binding var text: String
    let tabID: UUID
    let isDark: Bool
    let onSelectionOrLineChanged: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder

        let textView = NSTextView()
        textView.delegate = context.coordinator
        textView.drawsBackground = false
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isEditable = true
        textView.isSelectable = true
        textView.usesFindBar = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.textContainerInset = NSSize(width: 14, height: 12)
        textView.font = NSFont.monospacedSystemFont(ofSize: 12.5, weight: .regular)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.lineFragmentPadding = 0

        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = 21
        paragraph.maximumLineHeight = 21
        textView.defaultParagraphStyle = paragraph
        textView.typingAttributes = Self.typingAttributes(isDark: isDark, paragraph: paragraph)
        textView.insertionPointColor = isDark ? .white : .black
        textView.textColor = isDark ? NSColor(white: 0.94, alpha: 1) : NSColor(white: 0.1, alpha: 1)
        textView.string = text

        scrollView.documentView = textView
        context.coordinator.currentTabID = tabID
        context.coordinator.lastIsDark = isDark
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        context.coordinator.parent = self

        if context.coordinator.lastIsDark != isDark {
            context.coordinator.lastIsDark = isDark
            let paragraph = NSMutableParagraphStyle()
            paragraph.minimumLineHeight = 21
            paragraph.maximumLineHeight = 21
            textView.typingAttributes = Self.typingAttributes(isDark: isDark, paragraph: paragraph)
            textView.insertionPointColor = isDark ? .white : .black
            textView.textColor = isDark ? NSColor(white: 0.94, alpha: 1) : NSColor(white: 0.1, alpha: 1)
            textView.needsDisplay = true
        }

        if context.coordinator.currentTabID != tabID || textView.string != text {
            context.coordinator.currentTabID = tabID
            let previousSelection = textView.selectedRange()
            textView.string = text
            let maxLen = (text as NSString).length
            textView.setSelectedRange(NSRange(location: min(previousSelection.location, maxLen), length: 0))
            context.coordinator.reportSelection(from: textView)
        }
    }

    private static func typingAttributes(isDark: Bool, paragraph: NSParagraphStyle) -> [NSAttributedString.Key: Any] {
        [
            .font: NSFont.monospacedSystemFont(ofSize: 12.5, weight: .regular),
            .foregroundColor: isDark ? NSColor(white: 0.94, alpha: 1) : NSColor(white: 0.1, alpha: 1),
            .paragraphStyle: paragraph
        ]
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: PlainScratchEditorRepresentable
        var currentTabID: UUID?
        var lastIsDark: Bool?

        init(_ parent: PlainScratchEditorRepresentable) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
            reportSelection(from: textView)
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            reportSelection(from: textView)
        }

        func reportSelection(from textView: NSTextView) {
            let ns = textView.string as NSString
            guard ns.length > 0 else {
                parent.onSelectionOrLineChanged("")
                return
            }
            let sel = textView.selectedRange()
            if sel.length > 0 && NSMaxRange(sel) <= ns.length {
                parent.onSelectionOrLineChanged(ns.substring(with: sel))
            } else {
                let loc = min(sel.location, ns.length)
                let lineRange = ns.lineRange(for: NSRange(location: loc, length: 0))
                parent.onSelectionOrLineChanged(ns.substring(with: lineRange))
            }
        }
    }
}
