import Foundation

public struct OrbitStrings: Sendable {
    public let language: AppLanguage

    public init(_ language: AppLanguage = .zhHans) {
        self.language = language
    }

    private func pick(_ zhHans: String, _ zhHant: String, _ en: String, _ ja: String, _ ko: String) -> String {
        switch language {
        case .zhHans: return zhHans
        case .zhHant: return zhHant
        case .en: return en
        case .ja: return ja
        case .ko: return ko
        }
    }

    // MARK: - Brand & Tabs

    public var appName: String { "Orbit" }

    public var tabFocus: String { pick("焦点", "焦點", "Focus", "フォーカス", "집중") }
    public var tabStream: String { pick("浮流", "浮流", "Stream", "ストリーム", "스트림") }
    public var tabScratch: String { pick("草稿", "草稿", "Scratch", "スクラッチ", "스크래치") }
    public var tabLog: String { pick("轨迹", "軌跡", "Log", "ログ", "기록") }

    // MARK: - Models

    public var kindTask: String { pick("任务", "任務", "Task", "タスク", "작업") }
    public var kindNote: String { pick("笔记", "筆記", "Note", "メモ", "메모") }
    public var kindSnippet: String { pick("代码片段", "程式碼片段", "Snippet", "スニペット", "스니펫") }

    public var priorityNone: String { pick("普通", "普通", "Normal", "標準", "보통") }
    public var priorityLow: String { pick("低", "低", "Low", "低", "낮음") }
    public var priorityMedium: String { pick("中", "中", "Medium", "中", "보통+") }
    public var priorityHigh: String { pick("紧急", "緊急", "Urgent", "緊急", "긴급") }

    public var bucketToday: String { pick("今日", "今日", "Today", "今日", "오늘") }
    public var bucketFloat: String { pick("稍后", "稍後", "Float", "あとで", "보류") }
    public var bucketArchived: String { pick("归档", "封存", "Archived", "アーカイブ", "보관") }

    public var focusModePomodoro: String { pick("番茄计时", "番茄計時", "Timer", "タイマー", "타이머") }
    public var focusModeStopwatch: String { pick("自由流动", "自由流動", "Flow", "フロー", "플로우") }

    public var appearanceSystem: String { pick("跟随系统", "跟隨系統", "System", "システム", "시스템") }
    public var appearanceLight: String { pick("釉白玻璃", "釉白玻璃", "Porcelain", "ライト", "라이트") }
    public var appearanceDark: String { pick("深空曜石", "深空曜石", "Obsidian", "ダーク", "다크") }

    public var menuBarModeTicker: String { pick("专注动态", "專注動態", "Focus Ticker", "フォーカス表示", "집중 티커") }
    public var menuBarModeCount: String { pick("待办计数", "待辦計數", "Open Count", "残タスク数", "할 일 수") }
    public var menuBarModeIcon: String { pick("仅图标", "僅圖示", "Icon Only", "アイコンのみ", "아이콘만") }

    public var glassRegular: String { pick("标准", "標準", "Regular", "標準", "표준") }
    public var glassClear: String { pick("通透", "通透", "Clear", "クリア", "투명") }

    // MARK: - Header & Footer

    public var tipCommandPalette: String { pick("命令面板 (⌘K)", "命令面板 (⌘K)", "Command Palette (⌘K)", "コマンドパレット (⌘K)", "명령 팔레트 (⌘K)") }
    public var tipMiniPill: String { pick("悬浮专注胶囊 (⌘⇧P)", "懸浮專注膠囊 (⌘⇧P)", "Float Mini Focus Pill (⌘⇧P)", "ミニ集中ピル (⌘⇧P)", "미니 집중 필 (⌘⇧P)") }
    public var tipSettings: String { pick("设置 (⌘,)", "設定 (⌘,)", "Settings (⌘,)", "設定 (⌘,)", "설정 (⌘,)") }
    public var tipHide: String { pick("收起 (Esc)", "收起 (Esc)", "Hide (Esc)", "閉じる (Esc)", "숨기기 (Esc)") }

    public var hintCommands: String { pick("命令", "命令", "Commands", "コマンド", "명령") }
    public var hintSwitch: String { pick("切换", "切換", "Switch", "切替", "전환") }
    public var hintMiniPill: String { pick("悬浮胶囊", "懸浮膠囊", "Mini Pill", "ミニピル", "미니 필") }
    public var tipOpenVault: String { pick("在访达中打开本地 Markdown 仓库", "在 Finder 中打開本機 Markdown 倉庫", "Open local Markdown vault in Finder", "FinderでローカルVaultを開く", "Finder에서 로컬 Vault 열기") }

    // MARK: - Omnibar

    public var omnibarPlaceholderFocus: String {
        pick(
            "添加任务、`$ 命令`、`. 笔记`  (!1 @现在 #标签)",
            "新增任務、`$ 命令`、`. 筆記`  (!1 @現在 #標籤)",
            "Add task, `$ snippet`, `. note`  (!1 @now #tag)",
            "タスク追加、`$ コマンド`、`. メモ`  (!1 @now #タグ)",
            "할 일, `$ 명령`, `. 메모` 추가  (!1 @now #태그)"
        )
    }

    public var omnibarPlaceholderStream: String {
        pick(
            "速记笔记或 `$ 命令` 代码片段…",
            "速記筆記或 `$ 命令` 程式碼片段…",
            "Capture a note or `$ command` snippet…",
            "メモや `$ コマンド` スニペットを保存…",
            "메모 또는 `$ 명령` 스니펫 저장…"
        )
    }

    public var chipStartFocus: String { pick("立即专注", "立即專注", "Start Focus", "すぐ集中", "즉시 집중") }
    public var chipToday: String { pick("今天", "今天", "Today", "今日", "오늘") }
    public var chipTomorrow: String { pick("明天", "明天", "Tomorrow", "明日", "내일") }
    public var chipDayAfterTomorrow: String { pick("后天", "後天", "In 2 days", "明後日", "모레") }
    public var dueDateLabel: String { pick("截止日期", "截止日期", "Due", "期限", "기한") }
    public var dueNone: String { pick("无", "無", "None", "なし", "없음") }
    public var dueOverdue: String { pick("已逾期", "已逾期", "Overdue", "期限切れ", "지연됨") }
    public var dueCustom: String { pick("自选", "自選", "Date", "指定", "직접") }

    public func formatDueDate(
        _ date: Date,
        relativeTo now: Date = Date(),
        calendar: Calendar = .current
    ) -> (label: String, isOverdue: Bool, isToday: Bool) {
        let startToday = calendar.startOfDay(for: now)
        let startTarget = calendar.startOfDay(for: date)
        let days = calendar.dateComponents([.day], from: startToday, to: startTarget).day ?? 0

        if days < 0 {
            let dateText: String
            if days == -1 {
                dateText = yesterdayLabel
            } else {
                let formatter = DateFormatter()
                formatter.locale = Locale(identifier: "en_US_POSIX")
                formatter.dateFormat = "M/d"
                dateText = formatter.string(from: date)
            }
            return (label: "\(dueOverdue) · \(dateText)", isOverdue: true, isToday: false)
        }
        if days == 0 {
            return (label: chipToday, isOverdue: false, isToday: true)
        }
        if days == 1 {
            return (label: chipTomorrow, isOverdue: false, isToday: false)
        }
        if days == 2 {
            return (label: chipDayAfterTomorrow, isOverdue: false, isToday: false)
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "M/d"
        return (label: formatter.string(from: date), isOverdue: false, isToday: false)
    }

    // MARK: - Focus Hero & Mini HUD

    public var heroInOrbit: String { pick("专注中", "專注中", "IN ORBIT", "集中モード", "집중 중") }
    public var heroOnDeck: String { pick("待命", "待命", "ON DECK", "待機中", "대기 중") }
    public func heroTimerMinutes(_ minutes: Int) -> String {
        pick("\(minutes) 分钟计时", "\(minutes) 分鐘計時", "\(minutes)m timer", "\(minutes)分タイマー", "\(minutes)분 타이머")
    }
    public var heroOpenFlow: String { pick("自由计时", "自由計時", "open flow", "フロー計測", "자유 타이머") }
    public var tipPauseTimer: String { pick("暂停专注计时", "暫停專注計時", "Pause focus timer", "タイマーを一時停止", "집중 타이머 일시정지") }
    public var tipStartTimer: String { pick("开始专注计时", "開始專注計時", "Start focus timer", "タイマーを開始", "집중 타이머 시작") }
    public var tipSwitchFocusMode: String { pick("在倒计时与自由正向计时之间切换", "在倒數計時與自由正計時之間切換", "Switch between countdown timer and open flow stopwatch", "カウントダウンとストップウォッチを切替", "카운트다운/자유 타이머 전환") }
    public var tipResetTimer: String { pick("重置计时", "重設計時", "Reset timer", "タイマーをリセット", "타이머 초기화") }
    public var tipCompleteTask: String { pick("完成任务", "完成任務", "Complete task", "タスクを完了", "작업 완료") }
    public var miniHudReady: String { pick("Orbit 专注就绪", "Orbit 專注就緒", "Orbit Focus Ready", "Orbit 集中待機中", "Orbit 집중 대기 중") }
    public var capsuleTipOpen: String { pick("唤出 / 收起 Orbit（可按住任意位置拖动胶囊）", "喚出 / 收起 Orbit（可按住任意位置拖動膠囊）", "Show / hide Orbit (drag anywhere to move)", "Orbitを表示/非表示（ドラッグで移動）", "Orbit 열기/숨기기 (드래그하여 이동)") }
    public var capsuleTipScratch: String { pick("打开随手草稿板", "打開隨手草稿板", "Open Scratchpad", "スクラッチを開く", "스크래치 열기") }
    public var capsuleTipClipboard: String { pick("静默收集当前剪贴板", "靜默收集目前剪貼簿", "Silent capture clipboard", "クリップボードを保存", "클립보드 빠른 캡처") }
    public var capsuleTipFocus: String { pick("开始专注顶部任务", "開始專注頂部任務", "Start focus on top task", "先頭タスクに集中開始", "상단 작업 집중 시작") }
    public var capsuleMenuHide: String { pick("隐藏悬浮胶囊", "隱藏懸浮膠囊", "Hide Capsule", "カプセルを隠す", "캡슐 숨기기") }
    public var capsuleMenuResetPos: String { pick("重置到右下角", "重設到右下角", "Reset Position", "位置をリセット", "위치 초기화") }
    public var settingNotchMode: String { pick("灵动刘海", "靈動瀏海", "Notch Island", "ノッチアイランド", "노치 아일랜드") }
    public var notchModeAuto: String { pick("自动适配", "自動適配", "Auto", "自動", "자동") }
    public var notchModeBuiltIn: String { pick("仅刘海屏", "僅瀏海螢幕", "Notch Only", "ノッチのみ", "노치 전용") }
    public var notchModeOff: String { pick("关闭", "關閉", "Off", "オフ", "끄기") }
    public var settingNotchHoverTitle: String { pick("悬停刘海自动展开", "懸停瀏海自動展開", "Hover notch to expand", "ホバーで自動展開", "노치 호버 시 자동 확장") }
    public var settingNotchHoverSubtitle: String { pick("光标移至刘海停顿片刻即可下拉控制舱", "游標移至瀏海停頓片刻即可下拉控制艙", "Pause cursor on the notch to pull down controls", "ノッチ上に少し置くとコントロールを表示", "노치에 커서를 잠시 올리면 컨트롤이 열립니다") }
    public var notchQuickAddPlaceholder: String { pick("快速添加任务或笔记… (!1 @现在 #标签)", "快速新增任務或筆記… (!1 @現在 #標籤)", "Quick capture… (!1 @now #tag)", "クイック追加… (!1 @now #タグ)", "빠른 추가… (!1 @now #태그)") }
    public var notchDropTitle: String { pick("松手投入 Orbit 浮流", "放開投入 Orbit 浮流", "Drop into Orbit Stream", "ドロップして Orbit へ保存", "Orbit 스트림에 놓기") }
    public var notchDropSubtitle: String { pick("支持文本 · 链接 · 文件路径", "支援文字 · 連結 · 檔案路徑", "Text · Links · File paths", "テキスト・リンク・ファイル", "텍스트 · 링크 · 파일 경로") }
    public var notchPulseClipboard: String { pick("已速记剪贴板", "已速記剪貼簿", "Clipboard captured", "クリップボードを保存", "클립보드 저장됨") }
    public var notchPulseCLISync: String { pick("终端已实时同步", "終端機已即時同步", "Synced from CLI", "CLIから同期しました", "CLI에서 동기화됨") }
    public func notchPulseDropped(_ label: String) -> String {
        pick("已收纳 · \(label)", "已收納 · \(label)", "Saved · \(label)", "保存 · \(label)", "저장 · \(label)")
    }
    public var notchPulseFocusDone: String { pick("专注已完成", "專注已完成", "Focus session complete", "集中セッション完了", "집중 세션 완료") }
    public var notchEmptyToday: String { pick("今日队列已清空，直接输入添加", "今日佇列已清空，直接輸入新增", "Queue clear — type above to add", "今日のタスクは空です", "오늘 할 일이 비어 있습니다") }
    public var notchOpenFullHUD: String { pick("展开完整浮窗", "展開完整浮窗", "Open full Orbit", "フルウィンドウを開く", "전체 Orbit 열기") }
    public var menuToggleNotch: String { pick("显示 / 隐藏灵动刘海", "顯示 / 隱藏靈動瀏海", "Toggle Notch Island", "ノッチアイランド切替", "노치 아일랜드 전환") }
    public var cmdToggleNotch: String { pick("开关灵动刘海", "開關靈動瀏海", "Toggle Notch Island", "ノッチアイランドを切替", "노치 아일랜드 켜기/끄기") }
    public var statusBarFallbackFocus: String { pick("专注", "專注", "Focus", "集中", "집중") }

    // MARK: - Focus List

    public var sectionToday: String { pick("今日焦点", "今日焦點", "TODAY", "今日", "오늘") }
    public var sectionFloat: String { pick("稍后浮流", "稍後浮流", "FLOAT", "あとで", "보류") }
    public var badgeRollover: String { pick("顺延", "順延", "Rollover", "繰越", "이월") }
    public var emptyTodayTitle: String { pick("今日队列已清空", "今日佇列已清空", "Zero gravity — queue clear", "今日のタスクはありません", "오늘 할 일이 비어 있습니다") }
    public var emptyTodaySubtitle: String {
        pick(
            "在上方输入回车添加，或按 ⌥⇧ Space 静默收集剪贴板。",
            "在上方輸入 Enter 新增，或按 ⌥⇧ Space 靜默收集剪貼簿。",
            "Type above and press Enter, or press ⌥⇧ Space to capture clipboard.",
            "上の入力欄から追加するか、⌥⇧ Spaceでクリップボードを保存。",
            "위에 입력 후 Enter, 또는 ⌥⇧ Space로 클립보드를 캡처하세요."
        )
    }

    public var actionFocusThis: String { pick("设为专注", "設為專注", "Focus this task", "集中タスクに設定", "집중 작업으로 설정") }
    public var actionMoveToday: String { pick("移至今日", "移至今日", "Move to Today", "今日に移動", "오늘로 이동") }
    public var actionMoveFloat: String { pick("移至稍后", "移至稍後", "Move to Float", "あとでに移動", "보류로 이동") }
    public var actionEdit: String { pick("编辑", "編輯", "Edit", "編集", "편집") }
    public var actionDelete: String { pick("删除", "刪除", "Delete", "削除", "삭제") }

    // MARK: - Stream View

    public var streamFilterPlaceholder: String { pick("筛选笔记与代码片段…", "篩選筆記與程式碼片段…", "Filter notes & snippets…", "メモ・スニペットを絞り込み…", "메모 및 스니펫 필터…") }
    public var actionClear: String { pick("清除", "清除", "Clear", "クリア", "지우기") }
    public var emptyStreamTitle: String { pick("暂无笔记或代码片段", "暫無筆記或程式碼片段", "No notes or snippets yet", "メモやスニペットがありません", "아직 메모나 스니펫이 없습니다") }
    public var emptyStreamSubtitle: String {
        pick(
            "在输入框用 `$ ` 开头记录命令，用 `. ` 开头记录笔记。",
            "在輸入框用 `$ ` 開頭記錄命令，用 `. ` 開頭記錄筆記。",
            "Prefix `$ ` for shell commands or `. ` for notes in the omnibar.",
            "入力欄で `$ ` を付けるとコマンド、`. ` でメモになります。",
            "입력창에서 `$ `로 명령어, `. `로 메모를 빠르게 저장하세요."
        )
    }
    public var badgeSnippet: String { pick("代码", "代碼", "SNIPPET", "スニペット", "스니펫") }
    public var badgeNote: String { pick("笔记", "筆記", "NOTE", "メモ", "메모") }
    public var actionCopy: String { pick("复制", "複製", "Copy", "コピー", "복사") }
    public var actionCopied: String { pick("已复制", "已複製", "Copied", "コピー済", "복사됨") }
    public var actionPromoteTask: String { pick("转为今日任务", "轉為今日任務", "Promote to Today Task", "今日のタスクに昇格", "오늘 작업으로 승격") }

    // MARK: - Scratchpad

    public var tipNewScratchSheet: String { pick("新建草稿页", "新增草稿頁", "New scratch sheet", "新しいシート", "새 스크래치 시트") }
    public var tipCopySheet: String { pick("复制整页内容", "複製整頁內容", "Copy entire sheet", "シート全体をコピー", "전체 시트 복사") }
    public var actionToFocus: String { pick("转为任务", "轉為任務", "To Focus", "タスク化", "작업으로") }
    public var tipSendCurrentLine: String {
        pick(
            "将选中文本或当前行转为今日任务",
            "將選取文字或目前行轉為今日任務",
            "Send selected text or current line to Today tasks",
            "選択テキストまたは現在行を今日のタスクへ送る",
            "선택한 텍스트 또는 현재 줄을 오늘 작업으로 보내기"
        )
    }
    public var tipRenameTab: String {
        pick("双击重命名", "雙擊重新命名", "Double-click to rename", "ダブルクリックで名前変更", "두 번 클릭하여 이름 변경")
    }
    public var scratchHintAutoSave: String {
        pick(
            "自动保存至 ~/.orbit/scratch/ · 双击标签重命名",
            "自動儲存至 ~/.orbit/scratch/ · 雙擊標籤重新命名",
            "Auto-saved to ~/.orbit/scratch/ · Double-click tab to rename",
            "~/.orbit/scratch/ に自動保存 · ダブルクリックで名前変更",
            "~/.orbit/scratch/에 자동 저장 · 탭 더블클릭으로 이름 변경"
        )
    }
    public func scratchStats(lines: Int, chars: Int) -> String {
        pick(
            "\(lines) 行 · \(chars) 字",
            "\(lines) 行 · \(chars) 字",
            "\(lines) lines · \(chars) chars",
            "\(lines) 行 · \(chars) 文字",
            "\(lines)줄 · \(chars)자"
        )
    }
    public func scratchTabTitle(_ index: Int) -> String {
        pick("草稿 \(index)", "草稿 \(index)", "Sheet \(index)", "シート \(index)", "시트 \(index)")
    }

    // MARK: - Daily Log

    public var statDoneToday: String { pick("今日完成", "今日完成", "DONE TODAY", "今日の完了", "오늘 완료") }
    public var statFocusTime: String { pick("累计专注", "累計專注", "FOCUS TIME", "集中時間", "집중 시간") }
    public var statOpenQueue: String { pick("待办队列", "待辦佇列", "OPEN QUEUE", "残タスク", "남은 작업") }
    public var actionCopyStandup: String { pick("复制日报", "複製日報", "Copy Standup", "日報をコピー", "스탠드업 복사") }
    public var tipCopyStandup: String { pick("复制今日 Markdown 日报到剪贴板", "複製今日 Markdown 日報到剪貼簿", "Copy today's Markdown standup report to clipboard", "今日のMarkdown日報をコピー", "오늘의 Markdown 스탠드업 복사") }
    public var emptyLogTitle: String { pick("你的推进轨迹将记录在这里", "你的推進軌跡將記錄在這裡", "Your momentum log starts here", "完了した記録がここに残ります", "완료 기록이 여기에 쌓입니다") }
    public var emptyLogSubtitle: String { pick("在焦点页完成任务后，自动生成今日日报。", "在焦點頁完成任務後，自動產生今日日報。", "Complete tasks in Focus to automatically build your daily standup.", "タスクを完了すると日報が自動生成されます。", "작업을 완료하면 일일 스탠드업이 자동 생성됩니다.") }
    public var tipRestoreTask: String { pick("恢复到待办队列", "恢復到待辦佇列", "Restore to active queue", "タスクを未完了に戻す", "활성 대기열로 복원") }
    public var todayLabel: String { pick("今日", "今日", "Today", "今日", "오늘") }
    public var yesterdayLabel: String { pick("昨日", "昨日", "Yesterday", "昨日", "어제") }

    // MARK: - Item Detail Sheet

    public var editItemTitle: String { pick("编辑条目", "編輯條目", "Edit Item", "項目を編集", "항목 편집") }
    public var fieldTitlePlaceholder: String { pick("标题", "標題", "Title", "タイトル", "제목") }
    public var fieldTagsPlaceholder: String { pick("标签（逗号分隔，例如 api, auth）", "標籤（逗號分隔，例如 api, auth）", "Tags (comma-separated, e.g. api, auth)", "タグ（カンマ区切り 例: api, auth）", "태그 (쉼표로 구분, 예: api, auth)") }
    public var fieldBodyCodeLabel: String { pick("代码 / 命令内容", "程式碼 / 命令內容", "CODE / SNIPPET BODY", "コード / スニペット内容", "코드 / 스니펫 본문") }
    public var fieldBodyNoteLabel: String { pick("详细备注", "詳細備註", "NOTES", "メモ本文", "메모 내용") }
    public func capturedFrom(_ badge: String) -> String {
        pick("捕获自 \(badge)", "擷取自 \(badge)", "Captured from \(badge)", "\(badge) から取得", "\(badge)에서 캡처됨")
    }
    public var actionCancel: String { pick("取消", "取消", "Cancel", "キャンセル", "취소") }
    public var actionSaveChanges: String { pick("保存修改", "儲存變更", "Save Changes", "変更を保存", "변경 사항 저장") }

    // MARK: - Command Palette

    public var commandPlaceholder: String { pick("输入命令或跳转至任务…", "輸入命令或跳轉至任務…", "Type a command or jump to task…", "コマンド検索またはタスクへ移動…", "명령어 입력 또는 작업으로 이동…") }
    public var cmdPauseFocus: String { pick("暂停专注计时", "暫停專注計時", "Pause Focus Timer", "集中タイマーを一時停止", "집중 타이머 일시정지") }
    public var cmdStartFocus: String { pick("开始专注计时", "開始專注計時", "Start Focus Timer", "集中タイマーを開始", "집중 타이머 시작") }
    public var cmdHideMiniPill: String { pick("隐藏悬浮专注胶囊", "隱藏懸浮專注膠囊", "Hide Mini Focus Pill", "ミニ集中ピルを非表示", "미니 집중 필 숨기기") }
    public var cmdShowMiniPill: String { pick("显示悬浮专注胶囊", "顯示懸浮專注膠囊", "Float Mini Focus Pill", "ミニ集中ピルを表示", "미니 집중 필 띄우기") }
    public var cmdCopyStandup: String { pick("复制今日 Markdown 日报", "複製今日 Markdown 日報", "Copy Daily Standup Markdown", "今日のMarkdown日報をコピー", "오늘의 Markdown 스탠드업 복사") }
    public var cmdQuickCapture: String { pick("快速收集剪贴板", "快速收集剪貼簿", "Quick Capture Clipboard", "クリップボードを速記", "클립보드 빠른 캡처") }
    public var cmdNewScratch: String { pick("新建草稿页", "新增草稿頁", "New Scratchpad Sheet", "新しいスクラッチシート", "새 스크래치 시트") }
    public var cmdRevealVault: String { pick("在访达中打开 ~/.orbit", "在 Finder 中打開 ~/.orbit", "Reveal ~/.orbit Vault in Finder", "Finderで ~/.orbit を開く", "Finder에서 ~/.orbit 열기") }
    public var cmdOpenSettings: String { pick("打开设置", "打開設定", "Open Settings", "設定を開く", "설정 열기") }
    public func cmdSwitchTab(_ tabName: String) -> String {
        pick("切换到\(tabName)", "切換至\(tabName)", "Switch to \(tabName)", "\(tabName)へ切替", "\(tabName)(으)로 전환")
    }
    public func cmdFocusTask(_ title: String) -> String {
        pick("专注：\(title)", "專注：\(title)", "Focus: \(title)", "集中: \(title)", "집중: \(title)")
    }
    public func cmdSwitchLanguage(_ target: AppLanguage) -> String {
        switch target {
        case .zhHans: return "语言：简体中文"
        case .zhHant: return "語言：繁體中文"
        case .en: return "Language: English"
        case .ja: return "言語：日本語"
        case .ko: return "언어: 한국어"
        }
    }

    // MARK: - Settings

    public var settingsTitle: String { pick("Orbit 设置", "Orbit 設定", "Orbit Settings", "Orbit 設定", "Orbit 설정") }
    public var settingLanguage: String { pick("显示语言", "顯示語言", "Language", "表示言語", "표시 언어") }
    public var settingHotkey: String { pick("全局唤出快捷键", "全域喚出快捷鍵", "Global Summon Hotkey", "グローバル起動キー", "전역 호출 단축키") }
    public var settingMenuBar: String { pick("菜单栏显示", "選單列顯示", "Menu Bar Display", "メニューバー表示", "메뉴 막대 표시") }
    public var settingAppearance: String { pick("外观主题", "外觀主題", "Appearance", "外観テーマ", "테마") }
    public var settingGlassDensity: String { pick("液态玻璃质感", "液態玻璃質感", "Liquid Glass Density", "Liquid Glass 濃度", "Liquid Glass 투명도") }
    public var settingFocusDuration: String { pick("专注时长", "專注時長", "Focus Timer", "集中時間", "집중 시간") }
    public var settingAutoContextTitle: String { pick("自动捕获前台应用上下文", "自動擷取前景應用上下文", "Auto-capture frontmost app context", "前面アプリのコンテキストを自動記録", "활성 앱 컨텍스트 자동 캡처") }
    public var settingAutoContextSubtitle: String { pick("自动关联当前 IDE 或窗口名称", "自動關聯目前 IDE 或視窗名稱", "Links tasks & snippets to your active IDE/window", "タスク・スニペットを現在のIDEやウィンドウに紐付け", "작업 및 스니펫을 현재 IDE/창에 연결") }
    public var settingDismissTitle: String { pick("点击外部自动收起", "點擊外部自動收起", "Dismiss when clicking outside", "外側クリックで自動で閉じる", "외부 클릭 시 자동 닫기") }
    public var settingDismissSubtitle: String { pick("类似聚焦搜索的轻盈浮窗体验", "類似聚焦搜尋的輕盈浮窗體驗", "Quick floating behavior like Spotlight", "Spotlightのような軽快な挙動", "Spotlight 같은 빠른 플로팅 동작") }
    public var settingLoginTitle: String { pick("开机自启", "開機自啟", "Launch at Login", "ログイン時に自動起動", "로그인 시 자동 실행") }
    public func settingLoginSubtitle(_ statusLabel: String) -> String {
        pick("当前状态：\(statusLabel)", "目前狀態：\(statusLabel)", "Status: \(statusLabel)", "ステータス: \(statusLabel)", "상태: \(statusLabel)")
    }
    public var loginEnabled: String { pick("已启用", "已啟用", "Enabled", "有効", "활성화됨") }
    public var loginPending: String { pick("请在系统设置中允许", "請在系統設定中允許", "Pending approval in System Settings", "システム設定で許可待ち", "시스템 설정에서 승인 필요") }
    public var loginOff: String { pick("未启用", "未啟用", "Off", "オフ", "꺼짐") }
    public func loginError(_ detail: String) -> String {
        pick(
            "请先将 Orbit.app 移至 /Applications 再开启自启（\(detail)）。",
            "請先將 Orbit.app 移至 /Applications 再開啟自啟（\(detail)）。",
            "Move Orbit.app to /Applications to enable Launch at Login (\(detail)).",
            "自動起動を有効にするには Orbit.app を /Applications に移動してください（\(detail)）。",
            "자동 실행을 켜려면 Orbit.app을 /Applications로 이동하세요 (\(detail))."
        )
    }
    public var actionRevealVault: String { pick("打开 ~/.orbit", "打開 ~/.orbit", "Reveal ~/.orbit", "~/.orbit を開く", "~/.orbit 열기") }
    public var actionInstallCLI: String { pick("安装 CLI", "安裝 CLI", "Install CLI", "CLI をインストール", "CLI 설치") }
    public var actionCLIInstalled: String { pick("CLI 已就绪", "CLI 已就緒", "CLI Installed", "CLI 導入済み", "CLI 설치됨") }
    public var tipInstallCLI: String {
        pick(
            "将内置 orbit 命令软链到 ~/.local/bin/orbit",
            "將內建 orbit 指令連結至 ~/.local/bin/orbit",
            "Symlink bundled orbit CLI to ~/.local/bin/orbit",
            "内蔵 orbit コマンドを ~/.local/bin/orbit にリンク",
            "내장 orbit 명령을 ~/.local/bin/orbit에 연결"
        )
    }
    public func toastCLIInstalled(_ path: String) -> String {
        pick(
            "已安装 orbit CLI 至 \(path)",
            "已安裝 orbit CLI 至 \(path)",
            "Installed orbit CLI to \(path)",
            "orbit CLI を \(path) にリンクしました",
            "orbit CLI가 \(path)에 설치되었습니다"
        )
    }
    public func toastCLIInstallFailed(_ detail: String) -> String {
        pick(
            "安装 CLI 失败：\(detail)",
            "安裝 CLI 失敗：\(detail)",
            "Failed to install CLI: \(detail)",
            "CLI のインストールに失敗: \(detail)",
            "CLI 설치 실패: \(detail)"
        )
    }
    public var tipOpenGitHub: String {
        pick("在浏览器中打开 GitHub 开源仓库", "在瀏覽器中打開 GitHub 開源倉庫", "Open GitHub repository in browser", "ブラウザで GitHub リポジトリを開く", "브라우저에서 GitHub 저장소 열기")
    }
    public var settingsClipboardHint: String { pick("剪贴板速记：⌥⇧ Space", "剪貼簿速記：⌥⇧ Space", "Clipboard Capture: ⌥⇧ Space", "クリップボード速記: ⌥⇧ Space", "클립보드 캡처: ⌥⇧ Space") }

    // MARK: - Status Bar Menu

    public func statusBarTooltip(_ hotkey: String) -> String {
        pick("Orbit — 点击或按 \(hotkey) 唤出", "Orbit — 點擊或按 \(hotkey) 喚出", "Orbit — Click or press \(hotkey)", "Orbit — クリックまたは \(hotkey) で表示", "Orbit — 클릭 또는 \(hotkey)로 열기")
    }
    public var menuShowHide: String { pick("显示 / 隐藏 Orbit", "顯示 / 隱藏 Orbit", "Show / Hide Orbit", "Orbit を表示 / 非表示", "Orbit 보기 / 숨기기") }
    public var menuPauseFocus: String { pick("暂停专注计时", "暫停專注計時", "Pause Focus Timer", "集中タイマーを停止", "집중 타이머 일시정지") }
    public var menuStartFocus: String { pick("开始专注计时", "開始專注計時", "Start Focus Timer", "集中タイマーを開始", "집중 타이머 시작") }
    public var menuToggleMiniHUD: String { pick("显示 / 隐藏悬浮专注胶囊", "顯示 / 隱藏懸浮專注膠囊", "Toggle Mini Focus Pill", "ミニ集中ピルを切替", "미니 집중 필 전환") }
    public var menuQuickCapture: String { pick("快速收集剪贴板", "快速收集剪貼簿", "Quick Capture Clipboard", "クリップボードを保存", "클립보드 빠른 캡처") }
    public var menuOpenVault: String { pick("在访达中打开 ~/.orbit 仓库", "在 Finder 中打開 ~/.orbit 倉庫", "Reveal ~/.orbit Vault", "~/.orbit を Finder で開く", "Finder에서 ~/.orbit 열기") }
    public var menuLaunchAtLogin: String { pick("开机自启", "開機自啟", "Launch at Login", "ログイン時に起動", "로그인 시 자동 실행") }
    public var menuQuit: String { pick("退出 Orbit", "結束 Orbit", "Quit Orbit", "Orbit を終了", "Orbit 종료") }

    // MARK: - Toasts & Undo

    public var actionUndo: String { pick("撤销", "復原", "Undo", "元に戻す", "실행 취소") }
    public var toastUndone: String { pick("已撤销", "已復原", "Undone", "元に戻しました", "실행 취소됨") }
    public var toastCopied: String { pick("已复制", "已複製", "Copied", "コピーしました", "복사됨") }
    public var toastCopiedClipboard: String { pick("已复制到剪贴板", "已複製到剪貼簿", "Copied to clipboard", "クリップボードにコピーしました", "클립보드에 복사됨") }
    public var toastCopiedSheet: String { pick("已复制整页草稿", "已複製整頁草稿", "Copied scratch sheet", "シート全体をコピーしました", "전체 시트 복사됨") }
    public var toastStandupCopied: String { pick("已复制今日 Markdown 日报", "已複製今日 Markdown 日報", "Standup Markdown copied", "日報Markdownをコピーしました", "스탠드업 Markdown 복사됨") }
    public func toastInOrbit(_ title: String) -> String {
        pick("已进入专注 · \(title)", "已進入專注 · \(title)", "In Orbit · \(title)", "集中開始 · \(title)", "집중 시작 · \(title)")
    }
    public func toastSavedKind(_ kindName: String) -> String {
        pick("已保存\(kindName)", "已儲存\(kindName)", "Saved \(kindName.lowercased())", "\(kindName)を保存しました", "\(kindName) 저장됨")
    }
    public var toastAddedFloat: String { pick("已存入稍后浮流", "已存入稍後浮流", "Parked in Float", "あとでに追加しました", "보류함에 추가됨") }
    public var toastAddedToday: String { pick("已添加到今日", "已新增到今日", "Added to Today", "今日に追加しました", "오늘에 추가됨") }
    public var toastClipboardEmpty: String { pick("剪贴板为空", "剪貼簿為空", "Clipboard is empty", "クリップボードは空です", "클립보드가 비어 있습니다") }
    public var toastClipboardCaptured: String { pick("已从剪贴板速记", "已從剪貼簿速記", "Captured from clipboard", "クリップボードから保存しました", "클립보드에서 저장됨") }
    public func toastCompletedTitle(_ title: String) -> String {
        pick("已完成 · \(title)", "已完成 · \(title)", "Completed · \(title)", "完了 · \(title)", "완료 · \(title)")
    }
    public var toastCompleted: String { pick("已完成", "已完成", "Completed", "完了しました", "완료됨") }
    public var toastRestored: String { pick("已恢复到队列", "已恢復到佇列", "Restored to queue", "タスクを戻しました", "대기열로 복원됨") }
    public var toastPromotedToday: String { pick("已转为今日任务", "已轉為今日任務", "Promoted to Today", "今日のタスクにしました", "오늘 작업으로 승격됨") }
    public var toastMovedFloat: String { pick("已移至稍后", "已移至稍後", "Moved to Float", "あとでに移動しました", "보류함으로 이동됨") }
    public var toastDeleted: String { pick("已删除", "已刪除", "Deleted", "削除しました", "삭제됨") }
    public var toastSavedChanges: String { pick("已保存修改", "已儲存變更", "Saved changes", "変更を保存しました", "변경 사항 저장됨") }
    public var toastSaveFailed: String { pick("保存失败，请检查 ~/.orbit 磁盘空间与权限", "儲存失敗，請檢查 ~/.orbit 磁碟空間與權限", "Save failed — check ~/.orbit disk space and permissions", "保存に失敗しました（~/.orbit の権限と容量を確認）", "저장 실패 — ~/.orbit 디스크 공간과 권한을 확인하세요") }
    public var toastAddTaskToFocus: String { pick("请先添加一条任务", "請先新增一條任務", "Add a task to start focus", "集中するタスクを追加してください", "먼저 집중할 작업을 추가하세요") }
    public var toastFocusComplete: String { pick("本次专注已完成", "本次專注已完成", "Focus session complete", "集中セッション完了", "집중 세션 완료") }
    public var toastClearedScratch: String { pick("已清空草稿", "已清空草稿", "Cleared scratchpad", "草稿をクリアしました", "스크래치를 비웠습니다") }
    public var toastSentToFocus: String { pick("已发送至今日任务", "已發送至今日任務", "Sent to Focus", "タスクに送りました", "집중 작업으로 보냄") }
    public func toastHotkeySet(_ label: String) -> String {
        pick("唤出快捷键已设为 \(label)", "喚出快捷鍵已設為 \(label)", "Hotkey set to \(label)", "起動キーを \(label) に設定", "단축키를 \(label)(으)로 설정")
    }
    public var toastHotkeyConflict: String { pick("快捷键可能与系统冲突", "快捷鍵可能與系統衝突", "Hotkey may conflict with system", "システムと競合する可能性があります", "시스템 단축키와 충돌할 수 있습니다") }
    public var toastLoginUpdated: String { pick("已更新开机自启设置", "已更新開機自啟設定", "Launch at login updated", "ログイン時起動を更新しました", "자동 실행 설정 업데이트됨") }
    public var toastLoginDisabled: String { pick("已关闭开机自启", "已關閉開機自啟", "Launch at login disabled", "ログイン時起動をオフにしました", "자동 실행 꺼짐") }
    public func toastLanguageChanged(_ nativeName: String) -> String {
        pick("已切换为 \(nativeName)", "已切換為 \(nativeName)", "Language switched to \(nativeName)", "言語を \(nativeName) に変更しました", "언어를 \(nativeName)(으)로 변경했습니다")
    }

    // MARK: - Standup & Markdown Mirrors

    public func standupHeader(_ dayLabel: String) -> String {
        pick("# Orbit 每日站会记录 — \(dayLabel)", "# Orbit 每日站會記錄 — \(dayLabel)", "# Orbit Daily Standup — \(dayLabel)", "# Orbit デイリースタンドアップ — \(dayLabel)", "# Orbit 일일 스탠드업 — \(dayLabel)")
    }
    public var mdCompletedLabel: String { pick("已完成", "已完成", "Completed", "完了", "완료") }
    public var mdInProgressLabel: String { pick("进行中 / 今日", "進行中 / 今日", "In Progress / Today", "進行中 / 今日", "진행 중 / 오늘") }
    public var mdTotalFocusLabel: String { pick("累计专注", "累計專注", "Total Focus", "合計集中時間", "총 집중 시간") }
    public var mdDoneHeading: String { pick("已完成", "已完成", "Done", "完了", "완료") }
    public var mdDoneEmpty: String { pick("_今日暂无已完成任务。_", "_今日暫無已完成任務。_", "_No tasks completed yet today._", "_今日はまだ完了したタスクがありません。_", "_오늘 완료한 작업이 아직 없습니다._") }
    public var mdNextHeading: String { pick("进行中 / 专注队列", "進行中 / 專注佇列", "Next / In Orbit", "次へ / 集中中", "다음 / 집중 중") }
    public var mdNextEmpty: String { pick("_队列已清空。_", "_佇列已清空。_", "_Queue clear._", "_キューは空です。_", "_대기열이 비어 있습니다._") }
    public var mdCapturedHeading: String { pick("速记与代码片段", "速記與程式碼片段", "Captured Notes & Snippets", "メモ・スニペット", "캡처된 메모 및 스니펫") }
    public var mdVaultTitle: String { pick("# Orbit 本地仓库", "# Orbit 本機倉庫", "# Orbit Vault", "# Orbit ローカルVault", "# Orbit 로컬 Vault") }
    public var mdTodayHeading: String { pick("今日", "今日", "Today", "今日", "오늘") }
    public var mdFloatHeading: String { pick("稍后", "稍後", "Float", "あとで", "보류") }
    public var mdStreamHeading: String { pick("浮流", "浮流", "Stream", "ストリーム", "스트림") }

    // MARK: - CLI

    public var cliUsage: String {
        pick(
            """
            Orbit CLI — Orbit 终端伴侣（与桌面端实时共享 ~/.orbit）

            用法:
              orbit add <内容>         添加任务（支持 !1 !2 !3 @现在 @明天 @稍后 #标签）
              orbit note <内容>        速记笔记（支持管道: `pbpaste | orbit note`）
              orbit snip <命令>        保存代码/终端片段
              orbit ls [--all|--stream|--done]
              orbit focus [<编号>]     查看当前专注或切换专注任务
              orbit done <编号>        标记任务完成
              orbit standup            输出今日 Markdown 日报
              orbit lang [语言代码]    查看或切换语言 (zh-Hans|zh-Hant|en|ja|ko)
              orbit path               打印 Orbit 仓库路径
              orbit --version          显示版本号
            """,
            """
            Orbit CLI — Orbit 終端伴侶（與桌面端即時共享 ~/.orbit）

            用法:
              orbit add <內容>         新增任務（支援 !1 !2 !3 @現在 @明天 @稍後 #標籤）
              orbit note <內容>        速記筆記（支援管線: `pbpaste | orbit note`）
              orbit snip <命令>        儲存程式碼/終端片段
              orbit ls [--all|--stream|--done]
              orbit focus [<編號>]     檢視目前專注或切換專注任務
              orbit done <編號>        標記任務完成
              orbit standup            輸出今日 Markdown 日報
              orbit lang [語言代碼]    檢視或切換語言 (zh-Hans|zh-Hant|en|ja|ko)
              orbit path               列印 Orbit 倉庫路徑
              orbit --version          顯示版本號
            """,
            """
            Orbit CLI — Terminal companion for Orbit (shares ~/.orbit live)

            Usage:
              orbit add <text>       Capture task (supports !1 !2 !3 @now @tmr @float #tag)
              orbit note <text>      Capture note (or pipe stdin: `pbpaste | orbit note`)
              orbit snip <cmd>       Capture code/shell snippet
              orbit ls [--all|--stream|--done]
              orbit focus [<id>]     Show active focus task or focus a task by ID/title
              orbit done <id>        Mark task completed
              orbit standup          Print today's Markdown standup
              orbit lang [code]      Show or switch language (zh-Hans|zh-Hant|en|ja|ko)
              orbit path             Print Orbit vault directory
              orbit --version        Print CLI version
            """,
            """
            Orbit CLI — Orbit ターミナル連携（~/.orbit をリアルタイム共有）

            使い方:
              orbit add <内容>         タスク追加（!1 !2 !3 @now @tmr @float #タグ対応）
              orbit note <内容>        メモ追加（パイプ対応: `pbpaste | orbit note`）
              orbit snip <コマンド>    スニペット保存
              orbit ls [--all|--stream|--done]
              orbit focus [<ID>]       現在の集中タスク確認・切替
              orbit done <ID>          タスク完了
              orbit standup            今日のMarkdown日報を出力
              orbit lang [コード]      言語確認・切替 (zh-Hans|zh-Hant|en|ja|ko)
              orbit path               Vaultパスを表示
              orbit --version          バージョンを表示
            """,
            """
            Orbit CLI — Orbit 터미널 컴패니언 (~/.orbit 실시간 공유)

            사용법:
              orbit add <내용>         작업 추가 (!1 !2 !3 @now @tmr @float #태그)
              orbit note <내용>        메모 추가 (파이프 지원: `pbpaste | orbit note`)
              orbit snip <명령>        코드/셸 스니펫 저장
              orbit ls [--all|--stream|--done]
              orbit focus [<ID>]       현재 집중 작업 확인/전환
              orbit done <ID>          작업 완료 처리
              orbit standup            오늘의 Markdown 스탠드업 출력
              orbit lang [코드]        언어 확인/변경 (zh-Hans|zh-Hant|en|ja|ko)
              orbit path               Vault 디렉토리 출력
              orbit --version          버전 표시
            """
        )
    }

    public func cliAdded(kind: String, code: String, priority: String, title: String, badge: String) -> String {
        pick(
            "已添加\(kind) \(code)\(priority)：\(title)\(badge)",
            "已新增\(kind) \(code)\(priority)：\(title)\(badge)",
            "Added \(kind) \(code)\(priority): \(title)\(badge)",
            "\(kind) \(code)\(priority) を追加: \(title)\(badge)",
            "\(kind) \(code)\(priority) 추가됨: \(title)\(badge)"
        )
    }
    public var cliPromotedFocus: String {
        pick("→ 已置入当前专注并启动计时器。", "→ 已置入目前專注並啟動計時器。", "→ Promoted to Active Orbit & started focus timer.", "→ 集中タスクに設定しタイマーを開始しました。", "→ 집중 작업으로 전환하고 타이머를 시작했습니다.")
    }
    public var cliQueueClear: String {
        pick("  队列已清空 — 使用 `orbit add \"...\"` 快速添加", "  佇列已清空 — 使用 `orbit add \"...\"` 快速新增", "  Queue clear — summon with `orbit add \"...\"`", "  キューは空です — `orbit add \"...\"` で追加", "  대기열이 비어 있습니다 — `orbit add \"...\"`로 추가")
    }
    public var cliEmpty: String { pick("  （空）", "  （空）", "  (empty)", "  (空)", "  (비어 있음)") }
    public var cliNoActiveFocus: String {
        pick("当前无专注任务，可使用 `orbit focus <编号>` 开启。", "目前無專注任務，可使用 `orbit focus <編號>` 開啟。", "No active focus task. Use `orbit focus <id>` to start one.", "集中タスクはありません。`orbit focus <ID>` で開始できます。", "활성 집중 작업이 없습니다. `orbit focus <ID>`로 시작하세요.")
    }
    public func cliFocusing(code: String, title: String) -> String {
        pick("◉ 正在专注 \(code)：\(title)", "◉ 正在專注 \(code)：\(title)", "◉ Focusing \(code): \(title)", "◉ 集中開始 \(code): \(title)", "◉ 집중 중 \(code): \(title)")
    }
    public func cliCompleted(code: String, title: String) -> String {
        pick("✓ 已完成 \(code)：\(title)", "✓ 已完成 \(code)：\(title)", "✓ Completed \(code): \(title)", "✓ 完了 \(code): \(title)", "✓ 완료 \(code): \(title)")
    }
    public func cliNoMatch(_ query: String) -> String {
        pick("未找到匹配的待办任务：'\(query)'", "找不到符合的待辦任務：'\(query)'", "No open task matching '\(query)'.", "一致する未完了タスクが見つかりません: '\(query)'", "일치하는 미완료 작업이 없습니다: '\(query)'")
    }
    public func cliUnknownCommand(_ cmd: String) -> String {
        pick("未知命令：\(cmd)", "未知命令：\(cmd)", "Unknown command: \(cmd)", "不明なコマンド: \(cmd)", "알 수 없는 명령어: \(cmd)")
    }
    public func cliCurrentLanguage(_ lang: AppLanguage) -> String {
        pick(
            "当前语言：\(lang.nativeName) (\(lang.rawValue))",
            "目前語言：\(lang.nativeName) (\(lang.rawValue))",
            "Current language: \(lang.nativeName) (\(lang.rawValue))",
            "現在の言語: \(lang.nativeName) (\(lang.rawValue))",
            "현재 언어: \(lang.nativeName) (\(lang.rawValue))"
        )
    }
    public func cliLanguageSwitched(_ lang: AppLanguage) -> String {
        pick(
            "已将 Orbit 语言切换为：\(lang.nativeName) (\(lang.rawValue))",
            "已將 Orbit 語言切換為：\(lang.nativeName) (\(lang.rawValue))",
            "Switched Orbit language to: \(lang.nativeName) (\(lang.rawValue))",
            "Orbit の言語を \(lang.nativeName) (\(lang.rawValue)) に変更しました",
            "Orbit 언어를 \(lang.nativeName) (\(lang.rawValue))(으)로 변경했습니다"
        )
    }
    public func cliInvalidLanguage(_ raw: String) -> String {
        pick(
            "不支持的语言代码：'\(raw)'。可选值：zh-Hans, zh-Hant, en, ja, ko",
            "不支援的語言代碼：'\(raw)'。可選值：zh-Hans, zh-Hant, en, ja, ko",
            "Unsupported language: '\(raw)'. Choices: zh-Hans, zh-Hant, en, ja, ko",
            "非対応の言語コード: '\(raw)'。候補: zh-Hans, zh-Hant, en, ja, ko",
            "지원하지 않는 언어 코드: '\(raw)'. 선택 가능: zh-Hans, zh-Hant, en, ja, ko"
        )
    }
    public var cliStatusRunning: String { pick("计时中", "計時中", "RUNNING", "実行中", "실행 중") }
    public var cliStatusPaused: String { pick("已暂停", "已暫停", "PAUSED", "一時停止", "일시정지") }
}
