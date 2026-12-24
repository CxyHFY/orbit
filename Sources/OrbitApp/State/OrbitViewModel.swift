import AppKit
import Foundation
import Observation
import OSLog
import OrbitCore

enum OrbitTab: String, CaseIterable, Identifiable {
    case focus
    case stream
    case scratch
    case log

    var id: String { rawValue }

    var label: String {
        localizedLabel(in: .zhHans)
    }

    func localizedLabel(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .focus: return s.tabFocus
        case .stream: return s.tabStream
        case .scratch: return s.tabScratch
        case .log: return s.tabLog
        }
    }

    var symbolName: String {
        switch self {
        case .focus: return "scope"
        case .stream: return "note.text"
        case .scratch: return "square.and.pencil"
        case .log: return "checkmark.circle"
        }
    }

    var shortcutHint: String {
        switch self {
        case .focus: return "⌘1"
        case .stream: return "⌘2"
        case .scratch: return "⌘3"
        case .log: return "⌘4"
        }
    }
}

@MainActor
@Observable
final class OrbitViewModel {
    let store: OrbitStore

    var snapshot: OrbitSnapshot
    var activeTab: OrbitTab = .focus
    var omnibarText: String = ""
    var searchQuery: String = ""
    var selectedTagFilter: String?
    var selectedContextFilter: String?
    var expandedItemID: UUID?
    var editingItem: OrbitItem?
    var showCommandPalette: Bool = false
    var commandPaletteQuery: String = ""
    var commandPaletteSelectedIndex: Int = 0
    var commandPaletteActionCount: Int = 0
    var commandPaletteTriggerToken: Int = 0
    var showSettings: Bool = false
    var isMiniHUDVisible: Bool = false
    var capsuleClipboardJustCaptured: Bool = false
    var notchPulseMessage: String?
    var notchPulseIcon: String = "checkmark.circle.fill"
    var notchQuickInput: String = ""
    var pendingCapturedContext: CaptureContext?
    var toastMessage: String?
    var canUndo: Bool = false
    var copiedItemID: UUID?
    var omnibarFocusToken: Int = 0
    var loginItemStatus: LoginItemManager.StatusInfo = LoginItemManager.status
    var loginItemError: String?
    var isCLIInstalled: Bool = CLIInstaller.isInstalled

    var onStatusBarNeedsRefresh: (() -> Void)?
    var onAppearanceChanged: ((AppearanceMode, Bool) -> Void)?
    var onHotkeyChanged: ((HotkeyPreset) -> Bool)?
    var onToggleMiniHUDPanel: ((Bool) -> Void)?
    var onFocusRunningChanged: ((Bool) -> Void)?
    var onNotchSettingsChanged: ((NotchMode, Bool) -> Void)?
    var onNotchPulseTriggered: ((Bool) -> Void)?
    var onRequestHideHUD: (() -> Void)?

    private var focusTimer: Timer?
    private var tickSaveCounter: Int = 0
    private var toastDismissTask: Task<Void, Never>?
    private var copiedResetTask: Task<Void, Never>?
    private var capsulePulseTask: Task<Void, Never>?
    private var notchPulseTask: Task<Void, Never>?
    private var scratchSaveTask: Task<Void, Never>?
    private var hasPendingScratchSave = false
    private let logger = Logger(subsystem: OrbitVersion.bundleIdentifier, category: "store")
    private var undoSnapshot: OrbitSnapshot?
    private var distributedObserver: NSObjectProtocol?
    private var suppressNextDistributedReload = false

    private var shouldPersistCapsulePrefs: Bool {
        ProcessInfo.processInfo.environment["ORBIT_VAULT_DIR"] == nil
    }

    init(store: OrbitStore = OrbitStore()) {
        self.store = store
        do {
            self.snapshot = try store.loadOrCreate()
        } catch {
            self.snapshot = OrbitSnapshot.seedWelcome()
        }

        setupDistributedObserver()
        startFocusTimerIfNeeded()
    }

    var lang: AppLanguage {
        snapshot.settings.language
    }

    var s: OrbitStrings {
        OrbitStrings(lang)
    }

    // MARK: - Computed slices

    var activeFocusItem: OrbitItem? {
        guard let id = snapshot.focusSession.activeItemID else { return nil }
        return snapshot.items.first(where: { $0.id == id && !$0.isCompleted })
    }

    var todayTasks: [OrbitItem] {
        let activeID = snapshot.focusSession.activeItemID
        return snapshot.items
            .filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .today }
            .sorted {
                if $0.id == activeID { return true }
                if $1.id == activeID { return false }
                if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
                if $0.priority != $1.priority { return $0.priority > $1.priority }
                return $0.sortOrder < $1.sortOrder
            }
    }

    var floatTasks: [OrbitItem] {
        snapshot.items
            .filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .float }
            .sorted {
                if $0.priority != $1.priority { return $0.priority > $1.priority }
                return $0.sortOrder < $1.sortOrder
            }
    }

    var openTodayCount: Int {
        todayTasks.count
    }

    var streamItems: [OrbitItem] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return snapshot.items
            .filter { $0.kind != .task }
            .filter { item in
                if let tag = selectedTagFilter, !item.tags.contains(tag) {
                    return false
                }
                if let ctx = selectedContextFilter, item.context?.contextFilterKey != ctx {
                    return false
                }
                if !query.isEmpty {
                    let hay = [
                        item.title,
                        item.body,
                        item.tags.joined(separator: " "),
                        item.context?.displayBadge ?? ""
                    ].joined(separator: " ").lowercased()
                    return hay.contains(query)
                }
                return true
            }
            .sorted {
                if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
                return $0.createdAt > $1.createdAt
            }
    }

    var availableStreamTags: [String] {
        let tags = snapshot.items
            .filter { $0.kind != .task }
            .flatMap(\.tags)
        return Array(Set(tags)).sorted()
    }

    var availableStreamContexts: [String] {
        let contexts = snapshot.items
            .filter { $0.kind != .task }
            .compactMap { $0.context?.contextFilterKey }
        return Array(Set(contexts)).sorted()
    }

    var completedTasksGroupedByDay: [(dayLabel: String, date: Date, items: [OrbitItem])] {
        let calendar = Calendar.current
        let done = snapshot.items
            .filter { $0.kind == .task && $0.isCompleted }
            .sorted { ($0.completedAt ?? $0.updatedAt) > ($1.completedAt ?? $1.updatedAt) }

        let grouped = Dictionary(grouping: done) { item -> Date in
            calendar.startOfDay(for: item.completedAt ?? item.updatedAt)
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: lang.localeIdentifier)
        formatter.setLocalizedDateFormatFromTemplate("MMMdEEEE")

        return grouped
            .map { (day, items) in
                let label: String
                if calendar.isDateInToday(day) {
                    label = s.todayLabel
                } else if calendar.isDateInYesterday(day) {
                    label = s.yesterdayLabel
                } else {
                    label = formatter.string(from: day)
                }
                return (label, day, items)
            }
            .sorted { $0.date > $1.date }
    }

    var completedTodayCount: Int {
        let calendar = Calendar.current
        return snapshot.items.filter {
            $0.kind == .task && $0.isCompleted && ($0.completedAt.map { calendar.isDateInToday($0) } ?? false)
        }.count
    }

    var focusSecondsToday: Int {
        let calendar = Calendar.current
        return snapshot.items.reduce(0) { total, item in
            let relevant: Bool
            if item.isCompleted, let done = item.completedAt {
                relevant = calendar.isDateInToday(done)
            } else {
                relevant = item.bucket == .today
            }
            return total + (relevant ? item.focusSeconds : 0)
        }
    }

    var selectedScratchTabIndex: Int? {
        guard let id = snapshot.selectedScratchTabID else {
            return snapshot.scratchTabs.isEmpty ? nil : 0
        }
        return snapshot.scratchTabs.firstIndex(where: { $0.id == id }) ?? (snapshot.scratchTabs.isEmpty ? nil : 0)
    }

    var activeScratchTab: ScratchTab? {
        guard let idx = selectedScratchTabIndex else { return nil }
        return snapshot.scratchTabs[idx]
    }

    var parsedOmnibarPreview: ParsedCapture? {
        let defaultKind: OrbitItemKind = (activeTab == .stream) ? .note : .task
        return OmnibarParser.parse(omnibarText, defaultKind: defaultKind == .note ? .note : nil)
    }

    // MARK: - HUD Lifecycle

    func prepareForSummon(capturedContext: CaptureContext?) {
        if snapshot.settings.autoCaptureContext, let capturedContext, !capturedContext.isEmpty {
            pendingCapturedContext = capturedContext
        } else {
            pendingCapturedContext = nil
        }
        loginItemStatus = LoginItemManager.status
        isCLIInstalled = CLIInstaller.isInstalled
        omnibarFocusToken += 1
        refreshStatusBar()
        triggerNotchPulse(icon: "terminal.fill", message: s.notchPulseCLISync)
    }

    func focusOmnibar() {
        omnibarFocusToken += 1
    }

    func clearPendingContext() {
        pendingCapturedContext = nil
    }

    // MARK: - Capture & CRUD

    func captureFromOmnibar() {
        let trimmed = omnibarText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let defaultKind: OrbitItemKind? = (activeTab == .stream) ? .note : nil
        guard let parsed = OmnibarParser.parse(trimmed, defaultKind: defaultKind) else { return }

        let now = Date()
        let nextOrder = (snapshot.items.map(\.sortOrder).min() ?? 0) - 1
        let item = OrbitItem(
            kind: parsed.kind,
            title: parsed.title,
            body: parsed.body,
            priority: parsed.priority,
            bucket: parsed.bucket,
            tags: parsed.tags,
            context: pendingCapturedContext,
            createdAt: now,
            updatedAt: now,
            dueDate: parsed.dueDate,
            sortOrder: nextOrder
        )

        snapshot.items.insert(item, at: 0)
        omnibarText = ""

        if parsed.startFocusImmediately && item.kind == .task {
            activateFocus(for: item.id, autoStart: true)
            activeTab = .focus
            showToast(s.toastInOrbit(item.title))
        } else if item.kind != .task {
            if activeTab != .stream { activeTab = .stream }
            showToast(s.toastSavedKind(item.kind.localizedName(in: lang)))
        } else {
            if activeTab != .focus { activeTab = .focus }
            showToast(item.bucket == .float ? s.toastAddedFloat : s.toastAddedToday)
        }

        persist()
    }

    func captureClipboard(context: CaptureContext?) {
        guard let text = NSPasteboard.general.string(forType: .string)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            showToast(s.toastClipboardEmpty)
            return
        }

        let lines = text.components(separatedBy: "\n")
        let titleRaw = lines.first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? s.kindSnippet
        let title = titleRaw.count > 90 ? String(titleRaw.prefix(89)) + "…" : titleRaw
        let parsed = OmnibarParser.parse(text, defaultKind: lines.count > 1 ? .snippet : .note)

        let now = Date()
        let item = OrbitItem(
            kind: parsed?.kind ?? .note,
            title: parsed?.title ?? title,
            body: parsed?.body ?? (lines.count > 1 ? text : ""),
            priority: parsed?.priority ?? .none,
            bucket: .today,
            tags: parsed?.tags ?? [],
            context: context,
            createdAt: now,
            updatedAt: now,
            sortOrder: (snapshot.items.map(\.sortOrder).min() ?? 0) - 1
        )
        snapshot.items.insert(item, at: 0)
        persist()
        pulseCapsuleClipboard()
        triggerNotchPulse(icon: "doc.on.clipboard.fill", message: s.notchPulseClipboard)
        showToast(s.toastClipboardCaptured)
    }

    func captureFromNotchInput(context: CaptureContext? = nil) {
        let trimmed = notchQuickInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let parsed = OmnibarParser.parse(trimmed) else { return }

        let now = Date()
        let item = OrbitItem(
            kind: parsed.kind,
            title: parsed.title,
            body: parsed.body,
            priority: parsed.priority,
            bucket: parsed.bucket,
            tags: parsed.tags,
            context: context ?? pendingCapturedContext,
            createdAt: now,
            updatedAt: now,
            dueDate: parsed.dueDate,
            sortOrder: (snapshot.items.map(\.sortOrder).min() ?? 0) - 1
        )
        snapshot.items.insert(item, at: 0)
        notchQuickInput = ""

        if parsed.startFocusImmediately && item.kind == .task {
            activateFocus(for: item.id, autoStart: true)
            triggerNotchPulse(icon: "scope", message: s.toastInOrbit(item.title))
        } else {
            persist()
            triggerNotchPulse(icon: "checkmark.circle.fill", message: item.kind == .task ? s.toastAddedToday : s.toastSavedKind(item.kind.localizedName(in: lang)))
        }
    }

    @discardableResult
    func captureDropped(urls: [URL], texts: [String], context: CaptureContext?) -> Bool {
        let now = Date()
        let nextOrder = (snapshot.items.map(\.sortOrder).min() ?? 0) - 1

        let fileURLs = urls.filter { $0.isFileURL }
        if !fileURLs.isEmpty {
            let title: String
            if fileURLs.count == 1 {
                title = fileURLs[0].lastPathComponent
            } else {
                title = "\(fileURLs[0].lastPathComponent) +\(fileURLs.count - 1)"
            }
            let body = fileURLs.map(\.path).joined(separator: "\n")
            let item = OrbitItem(
                kind: .note,
                title: title,
                body: body,
                bucket: .today,
                tags: ["file"],
                context: context,
                createdAt: now,
                updatedAt: now,
                sortOrder: nextOrder
            )
            snapshot.items.insert(item, at: 0)
            persist()
            triggerNotchPulse(icon: "doc.fill", message: s.notchPulseDropped(title))
            return true
        }

        let webURLs = urls.filter { !$0.isFileURL }
        if let firstWeb = webURLs.first {
            let host = firstWeb.host ?? firstWeb.absoluteString
            let label = firstWeb.path.count > 1 ? "\(host)\(firstWeb.path.prefix(24))" : host
            let body = webURLs.map(\.absoluteString).joined(separator: "\n")
            let item = OrbitItem(
                kind: .note,
                title: label,
                body: body,
                bucket: .today,
                tags: ["link"],
                context: context,
                createdAt: now,
                updatedAt: now,
                sortOrder: nextOrder
            )
            snapshot.items.insert(item, at: 0)
            persist()
            triggerNotchPulse(icon: "link", message: s.notchPulseDropped(label))
            return true
        }

        if let rawText = texts.first?.trimmingCharacters(in: .whitespacesAndNewlines), !rawText.isEmpty {
            let isMultiLine = rawText.contains("\n")
            let parsed = OmnibarParser.parse(rawText, defaultKind: isMultiLine ? .snippet : .note)
            let fallbackTitle = rawText.count > 44 ? String(rawText.prefix(43)) + "…" : rawText
            let item = OrbitItem(
                kind: parsed?.kind ?? .note,
                title: parsed?.title ?? fallbackTitle,
                body: parsed?.body ?? (isMultiLine ? rawText : ""),
                priority: parsed?.priority ?? .none,
                bucket: parsed?.bucket ?? .today,
                tags: parsed?.tags ?? [],
                context: context,
                createdAt: now,
                updatedAt: now,
                dueDate: parsed?.dueDate,
                sortOrder: nextOrder
            )
            snapshot.items.insert(item, at: 0)
            persist()
            let short = item.title.count > 18 ? String(item.title.prefix(17)) + "…" : item.title
            triggerNotchPulse(icon: item.kind == .snippet ? "chevron.left.forwardslash.chevron.right" : "sparkles", message: s.notchPulseDropped(short))
            return true
        }

        return false
    }

    func triggerNotchPulse(icon: String, message: String, durationSeconds: Double = 1.9) {
        notchPulseIcon = icon
        notchPulseMessage = message
        onNotchPulseTriggered?(true)
        notchPulseTask?.cancel()
        notchPulseTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(durationSeconds * 1_000_000_000))
            guard !Task.isCancelled, let self else { return }
            self.notchPulseMessage = nil
            self.onNotchPulseTriggered?(false)
        }
    }

    private func pulseCapsuleClipboard() {
        capsuleClipboardJustCaptured = true
        capsulePulseTask?.cancel()
        capsulePulseTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            self.capsuleClipboardJustCaptured = false
        }
    }

    func toggleComplete(_ item: OrbitItem) {
        guard let idx = snapshot.items.firstIndex(where: { $0.id == item.id }) else { return }
        recordUndoCheckpoint()

        let now = Date()
        let wasCompleted = snapshot.items[idx].isCompleted
        snapshot.items[idx].isCompleted = !wasCompleted
        snapshot.items[idx].completedAt = wasCompleted ? nil : now
        snapshot.items[idx].updatedAt = now

        if !wasCompleted && snapshot.focusSession.activeItemID == item.id {
            snapshot.focusSession.isRunning = false
            snapshot.focusSession.elapsedSeconds = 0
            snapshot.focusSession.lastTickAt = nil
            snapshot.focusSession.activeItemID = nextCandidateFocusTask(excluding: item.id)?.id
            stopFocusTimer()
            showToast(s.toastCompletedTitle(item.title), offerUndo: true)
        } else if !wasCompleted {
            showToast(s.toastCompleted, offerUndo: true)
        } else {
            showToast(s.toastRestored)
        }

        persist()
    }

    func completeActiveFocusItem() {
        guard let active = activeFocusItem else { return }
        toggleComplete(active)
    }

    func promoteToToday(_ item: OrbitItem) {
        guard let idx = snapshot.items.firstIndex(where: { $0.id == item.id }) else { return }
        snapshot.items[idx].kind = .task
        snapshot.items[idx].isCompleted = false
        snapshot.items[idx].completedAt = nil
        snapshot.items[idx].bucket = .today
        snapshot.items[idx].updatedAt = Date()
        snapshot.items[idx].sortOrder = (snapshot.items.map(\.sortOrder).min() ?? 0) - 1
        persist()
        activeTab = .focus
        showToast(s.toastPromotedToday)
    }

    func demoteToFloat(_ item: OrbitItem) {
        guard let idx = snapshot.items.firstIndex(where: { $0.id == item.id }) else { return }
        snapshot.items[idx].bucket = .float
        snapshot.items[idx].updatedAt = Date()
        if snapshot.focusSession.activeItemID == item.id {
            snapshot.focusSession.isRunning = false
            snapshot.focusSession.activeItemID = nextCandidateFocusTask(excluding: item.id)?.id
            stopFocusTimer()
        }
        persist()
        showToast(s.toastMovedFloat)
    }

    func togglePin(_ item: OrbitItem) {
        guard let idx = snapshot.items.firstIndex(where: { $0.id == item.id }) else { return }
        snapshot.items[idx].isPinned.toggle()
        snapshot.items[idx].updatedAt = Date()
        persist()
    }

    func deleteItem(_ item: OrbitItem) {
        recordUndoCheckpoint()
        snapshot.items.removeAll { $0.id == item.id }
        if expandedItemID == item.id { expandedItemID = nil }
        if editingItem?.id == item.id { editingItem = nil }
        if snapshot.focusSession.activeItemID == item.id {
            snapshot.focusSession.isRunning = false
            snapshot.focusSession.elapsedSeconds = 0
            snapshot.focusSession.activeItemID = nextCandidateFocusTask(excluding: item.id)?.id
            stopFocusTimer()
        }
        persist()
        showToast(s.toastDeleted, offerUndo: true)
    }

    func saveEditedItem(_ updated: OrbitItem) {
        guard let idx = snapshot.items.firstIndex(where: { $0.id == updated.id }) else { return }
        var item = updated
        item.updatedAt = Date()
        snapshot.items[idx] = item
        editingItem = nil
        persist()
        showToast(s.toastSavedChanges)
    }

    func copyItemToClipboard(_ item: OrbitItem) {
        let content = item.body.isEmpty ? item.title : (item.kind == .snippet ? item.body : "\(item.title)\n\n\(item.body)")
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(content, forType: .string)
        copiedItemID = item.id
        copiedResetTask?.cancel()
        copiedResetTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if self.copiedItemID == item.id {
                self.copiedItemID = nil
            }
        }
        showToast(s.toastCopiedClipboard)
    }

    func copyText(_ text: String, toast: String? = nil) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        showToast(toast ?? s.toastCopied)
    }

    // MARK: - Focus Engine

    func activateFocus(for itemID: UUID, autoStart: Bool = true) {
        guard let idx = snapshot.items.firstIndex(where: { $0.id == itemID }) else { return }
        snapshot.items[idx].bucket = .today
        snapshot.items[idx].isCompleted = false
        snapshot.focusSession.activeItemID = itemID
        snapshot.focusSession.elapsedSeconds = 0
        snapshot.focusSession.targetSeconds = snapshot.settings.pomodoroMinutes * 60
        snapshot.focusSession.isRunning = autoStart
        snapshot.focusSession.lastTickAt = autoStart ? Date() : nil
        if autoStart {
            startFocusTimerIfNeeded()
        } else {
            stopFocusTimer()
        }
        persist()
    }

    func toggleFocusRunning() {
        if snapshot.focusSession.activeItemID == nil {
            if let first = todayTasks.first {
                activateFocus(for: first.id, autoStart: true)
            } else {
                showToast(s.toastAddTaskToFocus)
            }
            return
        }

        snapshot.focusSession.isRunning.toggle()
        if snapshot.focusSession.isRunning {
            snapshot.focusSession.lastTickAt = Date()
            startFocusTimerIfNeeded()
        } else {
            snapshot.focusSession.lastTickAt = nil
            stopFocusTimer()
        }
        persist()
    }

    func resetFocusTimer() {
        snapshot.focusSession.elapsedSeconds = 0
        snapshot.focusSession.isRunning = false
        snapshot.focusSession.lastTickAt = nil
        stopFocusTimer()
        persist()
    }

    func toggleFocusMode() {
        snapshot.focusSession.mode = (snapshot.focusSession.mode == .pomodoro) ? .stopwatch : .pomodoro
        snapshot.focusSession.targetSeconds = snapshot.settings.pomodoroMinutes * 60
        persist()
    }

    func toggleMiniHUD() {
        isMiniHUDVisible.toggle()
        if shouldPersistCapsulePrefs {
            UserDefaults.standard.set(isMiniHUDVisible, forKey: "orbit.capsule.visible")
        }
        onToggleMiniHUDPanel?(isMiniHUDVisible)
    }

    private func startFocusTimerIfNeeded() {
        guard snapshot.focusSession.isRunning else { return }
        if focusTimer != nil { return }
        let timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.handleFocusTick()
            }
        }
        timer.tolerance = 0.2
        focusTimer = timer
    }

    private func stopFocusTimer() {
        focusTimer?.invalidate()
        focusTimer = nil
    }

    private func handleFocusTick() {
        guard snapshot.focusSession.isRunning else {
            stopFocusTimer()
            return
        }

        snapshot.focusSession.elapsedSeconds += 1
        snapshot.focusSession.lastTickAt = Date()

        if let activeID = snapshot.focusSession.activeItemID,
           let idx = snapshot.items.firstIndex(where: { $0.id == activeID }) {
            snapshot.items[idx].focusSeconds += 1
        }

        if snapshot.focusSession.mode == .pomodoro && snapshot.focusSession.remainingSeconds == 0 {
            snapshot.focusSession.isRunning = false
            snapshot.focusSession.lastTickAt = nil
            stopFocusTimer()
            NSSound(named: NSSound.Name("Glass"))?.play()
            triggerNotchPulse(icon: "checkmark.circle.fill", message: s.notchPulseFocusDone, durationSeconds: 2.6)
            showToast(s.toastFocusComplete)
            persist()
            return
        }

        tickSaveCounter += 1
        refreshStatusBar()
        if tickSaveCounter >= 15 {
            tickSaveCounter = 0
            persist(mirrorMarkdown: false, notify: false)
        }
    }

    private func nextCandidateFocusTask(excluding excludedID: UUID) -> OrbitItem? {
        snapshot.items
            .filter { $0.kind == .task && !$0.isCompleted && $0.bucket == .today && $0.id != excludedID }
            .sorted {
                if $0.priority != $1.priority { return $0.priority > $1.priority }
                return $0.sortOrder < $1.sortOrder
            }
            .first
    }

    // MARK: - Scratchpad

    func selectScratchTab(_ id: UUID) {
        flushPendingPersistence()
        snapshot.selectedScratchTabID = id
        persist(mirrorMarkdown: false, notify: false)
    }

    func moveCommandPaletteSelection(delta: Int) {
        let count = commandPaletteActionCount
        guard count > 0 else { return }
        let next = (commandPaletteSelectedIndex + delta + count) % count
        commandPaletteSelectedIndex = next
    }

    func resetCommandPalette() {
        commandPaletteQuery = ""
        commandPaletteSelectedIndex = 0
    }

    func addScratchTab() {
        flushPendingPersistence()
        let index = snapshot.scratchTabs.count + 1
        let tab = ScratchTab(title: s.scratchTabTitle(index), content: "")
        snapshot.scratchTabs.append(tab)
        snapshot.selectedScratchTabID = tab.id
        persist()
    }

    func renameScratchTab(_ id: UUID, title: String) {
        flushPendingPersistence()
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty,
              let idx = snapshot.scratchTabs.firstIndex(where: { $0.id == id }) else { return }
        guard snapshot.scratchTabs[idx].title != cleaned else { return }
        snapshot.scratchTabs[idx].title = cleaned
        snapshot.scratchTabs[idx].updatedAt = Date()
        persist()
    }

    func deleteScratchTab(_ id: UUID) {
        flushPendingPersistence()
        guard snapshot.scratchTabs.count > 1 else {
            if let idx = snapshot.scratchTabs.firstIndex(where: { $0.id == id }) {
                snapshot.scratchTabs[idx].content = ""
                snapshot.scratchTabs[idx].updatedAt = Date()
                persist()
                showToast(s.toastClearedScratch)
            }
            return
        }
        snapshot.scratchTabs.removeAll { $0.id == id }
        snapshot.selectedScratchTabID = snapshot.scratchTabs.first?.id
        persist()
    }

    func updateScratchContent(_ content: String) {
        guard let idx = selectedScratchTabIndex else { return }
        guard snapshot.scratchTabs[idx].content != content else { return }
        snapshot.scratchTabs[idx].content = content
        snapshot.scratchTabs[idx].updatedAt = Date()
        hasPendingScratchSave = true
        scratchSaveTask?.cancel()
        scratchSaveTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled, let self, self.hasPendingScratchSave else { return }
            self.hasPendingScratchSave = false
            self.persist()
        }
    }

    func flushPendingPersistence(forceSave: Bool = false) {
        scratchSaveTask?.cancel()
        scratchSaveTask = nil
        if hasPendingScratchSave || forceSave {
            hasPendingScratchSave = false
            persist(mirrorMarkdown: true, notify: true)
        }
    }

    func prepareForTermination() {
        stopFocusTimer()
        flushPendingPersistence(forceSave: true)
    }

    func sendLineToFocus(_ line: String) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"^[-*]\s*\[\s*[xX ]?\s*\]\s*"#, with: "", options: .regularExpression)
        guard !trimmed.isEmpty else { return }
        let parsed = OmnibarParser.parse(trimmed, defaultKind: .task)
        let item = OrbitItem(
            kind: .task,
            title: parsed?.title ?? trimmed,
            priority: parsed?.priority ?? .none,
            bucket: .today,
            tags: parsed?.tags ?? [],
            sortOrder: (snapshot.items.map(\.sortOrder).min() ?? 0) - 1
        )
        snapshot.items.insert(item, at: 0)
        persist()
        showToast(s.toastSentToFocus)
    }

    // MARK: - Standup & Vault

    func copyStandupToPasteboard() {
        let md = StandupFormatter.formatDailyMarkdown(snapshot: snapshot, date: Date())
        copyText(md, toast: s.toastStandupCopied)
    }

    func revealVaultInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([store.vaultURL])
    }

    func installCLI() {
        do {
            let dest = try CLIInstaller.install()
            isCLIInstalled = CLIInstaller.isInstalled
            showToast(s.toastCLIInstalled(dest.path))
        } catch {
            isCLIInstalled = CLIInstaller.isInstalled
            logger.error("Failed to install orbit CLI: \(error.localizedDescription, privacy: .public)")
            showToast(s.toastCLIInstallFailed(error.localizedDescription))
        }
    }

    func openGitHubRepository() {
        guard let url = URL(string: OrbitVersion.repositoryURL) else { return }
        NSWorkspace.shared.open(url)
    }

    // MARK: - Settings

    func updateLanguage(_ language: AppLanguage) {
        snapshot.settings.language = language
        persist()
        showToast(OrbitStrings(language).toastLanguageChanged(language.nativeName))
    }

    func updateHotkey(_ preset: HotkeyPreset) {
        snapshot.settings.hotkey = preset
        let ok = onHotkeyChanged?(preset) ?? true
        persist()
        showToast(ok ? s.toastHotkeySet(preset.displayLabel) : s.toastHotkeyConflict)
    }

    func updateAppearance(_ mode: AppearanceMode) {
        snapshot.settings.appearance = mode
        onAppearanceChanged?(mode, snapshot.settings.glassStyleRegular)
        persist()
    }

    func updateGlassStyle(regular: Bool) {
        snapshot.settings.glassStyleRegular = regular
        onAppearanceChanged?(snapshot.settings.appearance, regular)
        persist()
    }

    func updateMenuBarMode(_ mode: MenuBarDisplayMode) {
        snapshot.settings.menuBarMode = mode
        persist()
    }

    func updatePomodoroMinutes(_ minutes: Int) {
        snapshot.settings.pomodoroMinutes = minutes
        if !snapshot.focusSession.isRunning {
            snapshot.focusSession.targetSeconds = minutes * 60
            snapshot.focusSession.elapsedSeconds = 0
        }
        persist()
    }

    func toggleAutoCaptureContext(_ enabled: Bool) {
        snapshot.settings.autoCaptureContext = enabled
        persist()
    }

    func toggleDismissOnClickOutside(_ enabled: Bool) {
        snapshot.settings.dismissOnClickOutside = enabled
        persist()
    }

    func updateNotchMode(_ mode: NotchMode) {
        snapshot.settings.notchMode = mode
        onNotchSettingsChanged?(mode, snapshot.settings.notchHoverToExpand)
        persist()
    }

    func toggleNotchHoverToExpand(_ enabled: Bool) {
        snapshot.settings.notchHoverToExpand = enabled
        onNotchSettingsChanged?(snapshot.settings.notchMode, enabled)
        persist()
    }

    func cycleNotchVisibility() {
        let next: NotchMode = (snapshot.settings.notchMode == .off) ? .auto : .off
        updateNotchMode(next)
    }

    func toggleLoginItem(_ enabled: Bool) {
        loginItemError = nil
        do {
            try LoginItemManager.setEnabled(enabled)
            loginItemStatus = LoginItemManager.status
            showToast(enabled ? s.toastLoginUpdated : s.toastLoginDisabled)
        } catch {
            loginItemStatus = LoginItemManager.status
            loginItemError = s.loginError(error.localizedDescription)
        }
    }

    // MARK: - Undo & Toast

    func undoLastAction() {
        guard let previous = undoSnapshot else { return }
        snapshot = previous
        undoSnapshot = nil
        canUndo = false
        startFocusTimerIfNeeded()
        persist()
        showToast(s.toastUndone)
    }

    private func recordUndoCheckpoint() {
        undoSnapshot = snapshot
        canUndo = true
    }

    private func showToast(_ message: String, offerUndo: Bool = false) {
        toastMessage = message
        if !offerUndo {
            canUndo = false
        } else {
            canUndo = true
        }
        toastDismissTask?.cancel()
        toastDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: offerUndo ? 4_000_000_000 : 1_800_000_000)
            self.toastMessage = nil
            self.canUndo = false
        }
    }

    // MARK: - Persistence & Cross-Process Sync

    private func persist(mirrorMarkdown: Bool = true, notify: Bool = true) {
        refreshStatusBar()
        if notify {
            suppressNextDistributedReload = true
        }
        do {
            try store.save(snapshot, notify: notify, mirrorMarkdown: mirrorMarkdown)
        } catch {
            suppressNextDistributedReload = false
            logger.error("Failed to save Orbit snapshot: \(error.localizedDescription, privacy: .public)")
            showToast(s.toastSaveFailed)
        }
    }

    private func refreshStatusBar() {
        onStatusBarNeedsRefresh?()
        onFocusRunningChanged?(snapshot.focusSession.isRunning)
    }

    private func setupDistributedObserver() {
        distributedObserver = DistributedNotificationCenter.default().addObserver(
            forName: OrbitStore.changeNotification,
            object: store.vaultURL.path,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleExternalStoreChange()
            }
        }
    }

    private func handleExternalStoreChange() {
        if suppressNextDistributedReload {
            suppressNextDistributedReload = false
            return
        }
        guard let reloaded = try? store.load() else { return }
        snapshot = reloaded
        if snapshot.focusSession.isRunning {
            startFocusTimerIfNeeded()
        } else {
            stopFocusTimer()
        }
        refreshStatusBar()
        triggerNotchPulse(icon: "terminal.fill", message: s.notchPulseCLISync)
    }
}
