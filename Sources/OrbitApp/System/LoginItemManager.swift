import Foundation
import OrbitCore
import ServiceManagement

@MainActor
enum LoginItemManager {
    enum StatusInfo: Equatable {
        case enabled
        case requiresApproval
        case disabled

        var label: String {
            label(in: .zhHans)
        }

        func label(in lang: AppLanguage) -> String {
            let s = OrbitStrings(lang)
            switch self {
            case .enabled: return s.loginEnabled
            case .requiresApproval: return s.loginPending
            case .disabled: return s.loginOff
            }
        }

        var isOn: Bool {
            self == .enabled || self == .requiresApproval
        }
    }

    static var status: StatusInfo {
        switch SMAppService.mainApp.status {
        case .enabled:
            return .enabled
        case .requiresApproval:
            return .requiresApproval
        default:
            return .disabled
        }
    }

    static func setEnabled(_ enabled: Bool) throws {
        if enabled {
            if SMAppService.mainApp.status != .enabled {
                try SMAppService.mainApp.register()
            }
        } else {
            if SMAppService.mainApp.status == .enabled || SMAppService.mainApp.status == .requiresApproval {
                try SMAppService.mainApp.unregister()
            }
        }
    }
}
