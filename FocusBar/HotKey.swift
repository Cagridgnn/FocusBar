import Carbon.HIToolbox

/// ⌃⌥P: her uygulamadan başlat/duraklat. Carbon kısayolu Erişilebilirlik izni istemez.
@MainActor private var hotKeyAction: (() -> Void)?
@MainActor private var hotKeyRef: EventHotKeyRef?

@MainActor
func registerToggleHotKey(_ action: @escaping () -> Void) {
    hotKeyAction = action
    var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
        MainActor.assumeIsolated { hotKeyAction?() }
        return noErr
    }, 1, &spec, nil, nil)
    let id = EventHotKeyID(signature: OSType(0x4642_4152), id: 1)  // "FBAR"
    RegisterEventHotKey(UInt32(kVK_ANSI_P), UInt32(controlKey | optionKey), id, GetApplicationEventTarget(), 0, &hotKeyRef)
}
