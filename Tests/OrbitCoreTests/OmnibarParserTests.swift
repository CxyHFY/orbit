import Foundation
import Testing
@testable import OrbitCore

struct OmnibarParserTests {
    @Test func parsesTaskWithPriorityOrbitAndTags() {
        let parsed = OmnibarParser.parse("Fix OAuth refresh race !1 @now #Auth #backend")
        #expect(parsed != nil)
        #expect(parsed?.kind == .task)
        #expect(parsed?.title == "Fix OAuth refresh race")
        #expect(parsed?.priority == .high)
        #expect(parsed?.bucket == .today)
        #expect(parsed?.startFocusImmediately == true)
        #expect(parsed?.tags == ["auth", "backend"])
    }

    @Test func parsesShellSnippetPrefix() {
        let parsed = OmnibarParser.parse("$ docker compose logs -f api #ops")
        #expect(parsed?.kind == .snippet)
        #expect(parsed?.title == "docker compose logs -f api")
        #expect(parsed?.tags == ["ops"])
    }

    @Test func parsesNotePrefixAndFloatBucket() {
        let parsed = OmnibarParser.parse(". Remember to rotate staging certs @float !2 #Infra")
        #expect(parsed?.kind == .note)
        #expect(parsed?.title == "Remember to rotate staging certs")
        #expect(parsed?.priority == .medium)
        #expect(parsed?.bucket == .float)
        #expect(parsed?.tags == ["infra"])
    }

    @Test func parsesTomorrowDueDate() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 10))!
        let parsed = OmnibarParser.parse("Audit SQL indexes @tmr #db", now: now, calendar: calendar)
        let expected = calendar.date(from: DateComponents(year: 2026, month: 12, day: 24))!
        #expect(parsed?.dueDate == expected)
        #expect(parsed?.bucket == .today)
    }

    @Test func handlesMultiLineBodyAndCJKTags() {
        let raw = "排查慢查询 !3 #数据库\nSELECT * FROM orders WHERE status = 'pending';"
        let parsed = OmnibarParser.parse(raw)
        #expect(parsed?.title == "排查慢查询")
        #expect(parsed?.priority == .low)
        #expect(parsed?.tags == ["数据库"])
        #expect(parsed?.body.contains("SELECT * FROM orders") == true)
    }

    @Test func returnsNilForBlankInput() {
        #expect(OmnibarParser.parse("   \n\t  ") == nil)
    }

    @Test func parsesNoSpaceFullWidthChineseDirectives() {
        let urgentNow = OmnibarParser.parse("修改材料！！@现在")
        #expect(urgentNow?.kind == .task)
        #expect(urgentNow?.title == "修改材料")
        #expect(urgentNow?.priority == .high)
        #expect(urgentNow?.bucket == .today)
        #expect(urgentNow?.startFocusImmediately == true)

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 9))!

        let fullWidthTomorrow = OmnibarParser.parse("修改材料！1@明天#软著", now: now, calendar: calendar)
        let tomorrow = calendar.date(from: DateComponents(year: 2026, month: 12, day: 25))!
        #expect(fullWidthTomorrow?.title == "修改材料")
        #expect(fullWidthTomorrow?.priority == .high)
        #expect(fullWidthTomorrow?.dueDate == tomorrow)
        #expect(fullWidthTomorrow?.tags == ["软著"])

        let mediumFloat = OmnibarParser.parse("排查超时!2@稍后#后端", now: now, calendar: calendar)
        #expect(mediumFloat?.title == "排查超时")
        #expect(mediumFloat?.priority == .medium)
        #expect(mediumFloat?.bucket == .float)
        #expect(mediumFloat?.tags == ["后端"])
    }

    @Test func preservesLoneExclamationEmailsAndURLFragments() {
        let sentence = OmnibarParser.parse("搞定了！")
        #expect(sentence?.title == "搞定了！")
        #expect(sentence?.priority == OrbitPriority.none)

        let links = OmnibarParser.parse("联系 foo@now.com 参考 https://example.com/doc#intro")
        #expect(links?.title == "联系 foo@now.com 参考 https://example.com/doc#intro")
        #expect(links?.startFocusImmediately == false)
        #expect(links?.tags.isEmpty == true)
    }
}
