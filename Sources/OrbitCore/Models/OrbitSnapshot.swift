import Foundation

public struct OrbitSnapshot: Codable, Equatable, Sendable {
    public static let currentSchemaVersion = 1

    public var schemaVersion: Int
    public var items: [OrbitItem]
    public var scratchTabs: [ScratchTab]
    public var selectedScratchTabID: UUID?
    public var focusSession: FocusSession
    public var settings: OrbitSettings
    public var updatedAt: Date

    public init(
        schemaVersion: Int = OrbitSnapshot.currentSchemaVersion,
        items: [OrbitItem] = [],
        scratchTabs: [ScratchTab] = [],
        selectedScratchTabID: UUID? = nil,
        focusSession: FocusSession = FocusSession(),
        settings: OrbitSettings = OrbitSettings(),
        updatedAt: Date = Date()
    ) {
        self.schemaVersion = schemaVersion
        self.items = items
        self.scratchTabs = scratchTabs
        self.selectedScratchTabID = selectedScratchTabID
        self.focusSession = focusSession
        self.settings = settings
        self.updatedAt = updatedAt
    }

    public static func seedWelcome(now: Date = Date(), language: AppLanguage = .zhHans) -> OrbitSnapshot {
        let heroTaskID = UUID()
        let secondTaskID = UUID()
        let snippetID = UUID()
        let mainScratchID = UUID()

        let copy = seedCopy(for: language)

        let heroTask = OrbitItem(
            id: heroTaskID,
            kind: .task,
            title: copy.heroTitle,
            body: copy.heroBody,
            priority: .high,
            bucket: .today,
            tags: ["orbit", "focus"],
            context: CaptureContext(appName: "Orbit", windowTitle: copy.guideWindow),
            isPinned: true,
            createdAt: now,
            updatedAt: now,
            focusSeconds: 0,
            sortOrder: 0
        )

        let secondTask = OrbitItem(
            id: secondTaskID,
            kind: .task,
            title: copy.secondTitle,
            body: copy.secondBody,
            priority: .medium,
            bucket: .today,
            tags: ["tips"],
            createdAt: now,
            updatedAt: now,
            sortOrder: 1
        )

        let welcomeSnippet = OrbitItem(
            id: snippetID,
            kind: .snippet,
            title: "orbit standup | pbcopy",
            body: copy.snippetBody,
            priority: .none,
            bucket: .today,
            tags: ["cli", "workflow"],
            context: CaptureContext(appName: "Terminal", gitRepo: "orbit", gitBranch: "main"),
            createdAt: now,
            updatedAt: now,
            sortOrder: 2
        )

        let mainTab = ScratchTab(
            id: mainScratchID,
            title: copy.scratchTabTitle,
            content: copy.scratchContent,
            updatedAt: now
        )

        return OrbitSnapshot(
            schemaVersion: currentSchemaVersion,
            items: [heroTask, secondTask, welcomeSnippet],
            scratchTabs: [mainTab],
            selectedScratchTabID: mainScratchID,
            focusSession: FocusSession(
                activeItemID: heroTaskID,
                mode: .pomodoro,
                targetSeconds: 25 * 60,
                elapsedSeconds: 0,
                isRunning: false
            ),
            settings: OrbitSettings(language: language),
            updatedAt: now
        )
    }

    private struct SeedCopy {
        let heroTitle: String
        let heroBody: String
        let guideWindow: String
        let secondTitle: String
        let secondBody: String
        let snippetBody: String
        let scratchTabTitle: String
        let scratchContent: String
    }

    private static func seedCopy(for language: AppLanguage) -> SeedCopy {
        switch language {
        case .zhHans:
            return SeedCopy(
                heroTitle: "体验零延迟的悬浮专注流",
                heroBody: "在任意全屏 IDE 或终端里按下 ⌥ Space，即可在当前屏幕直接唤出 Orbit，不打断工作空间。",
                guideWindow: "新手指南",
                secondTitle: "试试速记语法：!1 @现在 #接口",
                secondBody: "用 `$ ` 记录命令片段，用 `. ` 记录笔记，!1 标紧急，@稍后 放入浮流，#标签 自动归类。",
                snippetBody: "# 终端伴侣（与桌面端实时共享 ~/.orbit）\norbit add \"修复重试退避 !1 @现在 #net\"\norbit ls\norbit standup | pbcopy",
                scratchTabTitle: "主草稿",
                scratchContent: """
                # 今日排查与随手记

                - [ ] 复核接口超时与重试退避策略
                - [ ] 整理待提 PR 的变更说明
                - [ ] 下班前执行 `orbit standup | pbcopy` 生成日报

                ## 临时上下文
                把零散日志、会议要点或 SQL 草稿先丢在这里，自动同步至 ~/.orbit/scratch/。
                """
            )
        case .zhHant:
            return SeedCopy(
                heroTitle: "體驗零延遲的懸浮專注流",
                heroBody: "在任意全螢幕 IDE 或終端機按下 ⌥ Space，即可在目前桌面直接喚出 Orbit，不中斷工作空間。",
                guideWindow: "入門指南",
                secondTitle: "試試速記語法：!1 @現在 #介面",
                secondBody: "用 `$ ` 記錄命令片段，用 `. ` 記錄筆記，!1 標緊急，@稍後 放入浮流，#標籤 自動歸類。",
                snippetBody: "# 終端機伴侶（與桌面端即時共享 ~/.orbit）\norbit add \"修復重試退避 !1 @現在 #net\"\norbit ls\norbit standup | pbcopy",
                scratchTabTitle: "主草稿",
                scratchContent: """
                # 今日排查與隨手記

                - [ ] 複核介面逾時與重試退避策略
                - [ ] 整理待提 PR 的變更說明
                - [ ] 下班前執行 `orbit standup | pbcopy` 產生日報

                ## 臨時上下文
                把零散日誌、會議重點或 SQL 草稿先放在這裡，自動同步至 ~/.orbit/scratch/。
                """
            )
        case .en:
            return SeedCopy(
                heroTitle: "Ship zero-latency focus flow",
                heroBody: "Press ⌥ Space from any full-screen IDE or terminal to summon Orbit without breaking Space context.",
                guideWindow: "Welcome Guide",
                secondTitle: "Try omnibar syntax: !1 @now #api",
                secondBody: "Prefix `$ ` for shell snippets, `. ` for quick notes, `!1` for urgent, `@float` for backlog, and `#tags` to cluster.",
                snippetBody: "# Terminal companion (shares ~/.orbit live)\norbit add \"Fix retry backoff !1 @now #net\"\norbit ls\norbit standup | pbcopy",
                scratchTabTitle: "Main",
                scratchContent: """
                # Quick Notes & Debugging Scratch

                - [ ] Check retry backoff & timeout config
                - [ ] Draft PR summary before review
                - [ ] Run `orbit standup | pbcopy` at end of day

                ## Working Context
                Drop logs, meeting notes, or SQL drafts here — auto-saved to ~/.orbit/scratch/.
                """
            )
        case .ja:
            return SeedCopy(
                heroTitle: "ゼロ遅延のフロー集中を体験する",
                heroBody: "フルスクリーンのIDEやターミナルから ⌥ Space で Orbit を瞬時に呼び出せます。",
                guideWindow: "ウェルカムガイド",
                secondTitle: "入力構文を試す: !1 @now #api",
                secondBody: "`$ ` でコマンドスニペット、`. ` でメモ、!1 で緊急、@float で保留、#タグ で自動分類。",
                snippetBody: "# ターミナル連携（~/.orbit をリアルタイム共有）\norbit add \"リトライ処理修正 !1 @now #net\"\norbit ls\norbit standup | pbcopy",
                scratchTabTitle: "メイン",
                scratchContent: """
                # 調査メモ・スクラッチ

                - [ ] タイムアウトとリトライ間隔を確認
                - [ ] PR の変更概要を整理
                - [ ] 終業前に `orbit standup | pbcopy` を実行

                ## 一時コンテキスト
                ログや会議メモ、SQL下書きをここに保存。~/.orbit/scratch/ に自動同期されます。
                """
            )
        case .ko:
            return SeedCopy(
                heroTitle: "지연 없는 플로우 집중 경험하기",
                heroBody: "전체 화면 IDE나 터미널에서 ⌥ Space를 눌러 현재 공간을 벗어나지 않고 Orbit을 호출하세요.",
                guideWindow: "시작 가이드",
                secondTitle: "입력 문법 사용해보기: !1 @now #api",
                secondBody: "`$ `로 명령 스니펫, `. `로 메모, !1은 긴급, @float은 보류함, #태그로 자동 분류됩니다.",
                snippetBody: "# 터미널 컴패니언 (~/.orbit 실시간 공유)\norbit add \"재시도 백오프 수정 !1 @now #net\"\norbit ls\norbit standup | pbcopy",
                scratchTabTitle: "메인",
                scratchContent: """
                # 디버깅 메모 및 스크래치

                - [ ] 타임아웃 및 재시도 백오프 설정 점검
                - [ ] PR 변경 요약 정리
                - [ ] 퇴근 전 `orbit standup | pbcopy` 실행

                ## 임시 컨텍스트
                로그, 회의 메모, SQL 초안을 여기에 두면 ~/.orbit/scratch/에 자동 저장됩니다.
                """
            )
        }
    }
}
