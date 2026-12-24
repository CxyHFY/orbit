import Foundation
import Testing
@testable import OrbitCore

struct LocalizationTests {
    @Test func defaultsToSimplifiedChinese() {
        let settings = OrbitSettings()
        #expect(settings.language == .zhHans)
        #expect(settings.language.nativeName == "简体中文")

        let seed = OrbitSnapshot.seedWelcome()
        #expect(seed.settings.language == .zhHans)
        #expect(seed.scratchTabs.first?.title == "主草稿")
    }

    @Test func decodesLegacySettingsWithoutLanguageAsSimplifiedChinese() throws {
        let legacyJSON = """
        {
          "hotkey": "optionSpace",
          "appearance": "system",
          "menuBarMode": "focusTicker",
          "pomodoroMinutes": 30,
          "autoCaptureContext": true,
          "dismissOnClickOutside": false,
          "glassStyleRegular": true
        }
        """
        let decoded = try JSONDecoder().decode(OrbitSettings.self, from: Data(legacyJSON.utf8))
        #expect(decoded.language == .zhHans)
        #expect(decoded.pomodoroMinutes == 30)
        #expect(decoded.dismissOnClickOutside == false)
    }

    @Test func allSupportedLanguagesProvideNonEmptyStringsAndSeeds() {
        #expect(AppLanguage.allCases.count == 5)
        for lang in AppLanguage.allCases {
            let s = OrbitStrings(lang)
            #expect(!s.tabFocus.isEmpty)
            #expect(!s.tabStream.isEmpty)
            #expect(!s.tabScratch.isEmpty)
            #expect(!s.tabLog.isEmpty)
            #expect(!s.settingsTitle.isEmpty)
            #expect(!s.cliUsage.isEmpty)

            let seed = OrbitSnapshot.seedWelcome(language: lang)
            #expect(seed.settings.language == lang)
            #expect(seed.items.count == 3)
            #expect(seed.scratchTabs.count == 1)

            let md = StandupFormatter.formatDailyMarkdown(snapshot: seed, language: lang)
            #expect(!md.isEmpty)
        }
    }

    @Test func parsesChineseOmnibarDirectivesAndLanguageAliases() {
        let focusTask = OmnibarParser.parse("排查缓存穿透 !1 @现在 #后端")
        #expect(focusTask?.kind == .task)
        #expect(focusTask?.title == "排查缓存穿透")
        #expect(focusTask?.priority == .high)
        #expect(focusTask?.startFocusImmediately == true)
        #expect(focusTask?.tags == ["后端"])

        let floatNote = OmnibarParser.parse("笔记：整理下周架构评审议题 @稍后")
        #expect(floatNote?.kind == .note)
        #expect(floatNote?.title == "整理下周架构评审议题")
        #expect(floatNote?.bucket == .float)

        let snippet = OmnibarParser.parse("代码：kubectl get pods -A")
        #expect(snippet?.kind == .snippet)
        #expect(snippet?.title == "kubectl get pods -A")

        #expect(AppLanguage.fromCLI("zh") == .zhHans)
        #expect(AppLanguage.fromCLI("zh-TW") == .zhHant)
        #expect(AppLanguage.fromCLI("en") == .en)
        #expect(AppLanguage.fromCLI("jp") == .ja)
        #expect(AppLanguage.fromCLI("ko") == .ko)
        #expect(AppLanguage.fromCLI("unknown") == nil)
    }

    @Test func formatsDueDatesRelativeToToday() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 10))!
        let zh = OrbitStrings(.zhHans)

        let overdue = cal.date(from: DateComponents(year: 2026, month: 12, day: 23))!
        let overdueInfo = zh.formatDueDate(overdue, relativeTo: now, calendar: cal)
        #expect(overdueInfo.isOverdue == true)
        #expect(overdueInfo.isToday == false)
        #expect(overdueInfo.label == "已逾期 · 昨日")

        let todayInfo = zh.formatDueDate(now, relativeTo: now, calendar: cal)
        #expect(todayInfo.isToday == true)
        #expect(todayInfo.isOverdue == false)
        #expect(todayInfo.label == "今天")

        let tomorrow = cal.date(from: DateComponents(year: 2026, month: 12, day: 25))!
        #expect(zh.formatDueDate(tomorrow, relativeTo: now, calendar: cal).label == "明天")

        let afterTomorrow = cal.date(from: DateComponents(year: 2026, month: 12, day: 26))!
        #expect(zh.formatDueDate(afterTomorrow, relativeTo: now, calendar: cal).label == "后天")

        let future = cal.date(from: DateComponents(year: 2026, month: 12, day: 29))!
        let futureInfo = zh.formatDueDate(future, relativeTo: now, calendar: cal)
        #expect(futureInfo.isOverdue == false)
        #expect(futureInfo.isToday == false)
        #expect(futureInfo.label == "12/29")
    }

    @Test func notchSettingsDefaultAndMigrateLegacyJSON() throws {
        let defaults = OrbitSettings()
        #expect(defaults.notchMode == .auto)
        #expect(defaults.notchHoverToExpand == true)

        let legacyJSON = """
        {
          "language": "zh-Hans",
          "hotkey": "optionSpace"
        }
        """
        let decoded = try JSONDecoder().decode(OrbitSettings.self, from: Data(legacyJSON.utf8))
        #expect(decoded.notchMode == .auto)
        #expect(decoded.notchHoverToExpand == true)

        for lang in AppLanguage.allCases {
            let s = OrbitStrings(lang)
            #expect(!s.settingNotchMode.isEmpty)
            #expect(!s.notchDropTitle.isEmpty)
            #expect(!s.notchPulseClipboard.isEmpty)
        }
    }

    @Test func versionAndCLIInstallerStringsAreConsistent() {
        #expect(OrbitVersion.current == "1.0.0")
        #expect(OrbitVersion.bundleIdentifier == "io.github.cxyhfy.orbit")
        #expect(OrbitVersion.repositoryURL == "https://github.com/CxyHFY/orbit")
        #expect(OrbitStore.changeNotification.rawValue == "\(OrbitVersion.bundleIdentifier).storeDidChange")

        for lang in AppLanguage.allCases {
            let s = OrbitStrings(lang)
            #expect(!s.actionInstallCLI.isEmpty)
            #expect(!s.actionCLIInstalled.isEmpty)
            #expect(!s.toastCLIInstalled("~/.local/bin/orbit").isEmpty)
            #expect(!s.toastCLIInstallFailed("err").isEmpty)
            #expect(!s.tipOpenGitHub.isEmpty)
            #expect(s.cliUsage.contains("--version"))
        }
    }
}
