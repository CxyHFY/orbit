import Carbon
import Foundation
import OrbitCore

@MainActor
final class GlobalHotKeyManager {
    nonisolated(unsafe) private var eventHandlerRef: EventHandlerRef?
    nonisolated(unsafe) private var toggleHotKeyRef: EventHotKeyRef?
    nonisolated(unsafe) private var quickCaptureHotKeyRef: EventHotKeyRef?

    var onToggleHUD: (() -> Void)?
    var onQuickCaptureClipboard: (() -> Void)?

    private static let signature: OSType = 0x4F524254 // 'ORBT'
    private static let toggleID: UInt32 = 1
    private static let quickCaptureID: UInt32 = 2

    init() {
        installHandler()
    }

    deinit {
        if let ref = toggleHotKeyRef { UnregisterEventHotKey(ref) }
        if let ref = quickCaptureHotKeyRef { UnregisterEventHotKey(ref) }
        if let handler = eventHandlerRef { RemoveEventHandler(handler) }
    }

    @discardableResult
    func register(preset: HotkeyPreset) -> Bool {
        unregisterHotKeys()

        let toggleSpec = EventHotKeyID(signature: Self.signature, id: Self.toggleID)
        let toggleStatus = RegisterEventHotKey(
            preset.keyCode,
            preset.modifiers,
            toggleSpec,
            GetApplicationEventTarget(),
            0,
            &toggleHotKeyRef
        )

        // Secondary global hotkey: ⌥⇧ Space (quick clipboard capture without opening HUD)
        let captureSpec = EventHotKeyID(signature: Self.signature, id: Self.quickCaptureID)
        RegisterEventHotKey(
            UInt32(kVK_Space),
            UInt32(optionKey | shiftKey),
            captureSpec,
            GetApplicationEventTarget(),
            0,
            &quickCaptureHotKeyRef
        )

        return toggleStatus == noErr
    }

    private func unregisterHotKeys() {
        if let ref = toggleHotKeyRef {
            UnregisterEventHotKey(ref)
            toggleHotKeyRef = nil
        }
        if let ref = quickCaptureHotKeyRef {
            UnregisterEventHotKey(ref)
            quickCaptureHotKeyRef = nil
        }
    }

    private func installHandler() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let userData = Unmanaged.passUnretained(self).toOpaque()
        let callback: EventHandlerUPP = { _, event, userData -> OSStatus in
            guard let event, let userData else { return OSStatus(eventNotHandledErr) }
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            guard status == noErr, hotKeyID.signature == GlobalHotKeyManager.signature else {
                return OSStatus(eventNotHandledErr)
            }

            let manager = Unmanaged<GlobalHotKeyManager>.fromOpaque(userData).takeUnretainedValue()
            let pressedID = hotKeyID.id
            Task { @MainActor in
                switch pressedID {
                case GlobalHotKeyManager.toggleID:
                    manager.onToggleHUD?()
                case GlobalHotKeyManager.quickCaptureID:
                    manager.onQuickCaptureClipboard?()
                default:
                    break
                }
            }
            return noErr
        }

        InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            &eventType,
            userData,
            &eventHandlerRef
        )
    }
}
