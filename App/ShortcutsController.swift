import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let togglePlay = Self("togglePlay", default: .init(.space, modifiers: [.control, .option]))
    static let toggleKeyboardASMR = Self("toggleKeyboardASMR")
    static let toggleCafeASMR = Self("toggleCafeASMR")
}

@MainActor
final class ShortcutsController {
    static let shared = ShortcutsController()

    private weak var engine: RadioEngine?

    func attach(to engine: RadioEngine) {
        self.engine = engine
        KeyboardShortcuts.onKeyUp(for: .togglePlay) { [weak self] in
            Task { @MainActor in self?.engine?.toggle() }
        }
        KeyboardShortcuts.onKeyUp(for: .toggleKeyboardASMR) { [weak self] in
            Task { @MainActor in self?.engine?.keyboardOn.toggle() }
        }
        KeyboardShortcuts.onKeyUp(for: .toggleCafeASMR) { [weak self] in
            Task { @MainActor in self?.engine?.cafeOn.toggle() }
        }
    }
}
