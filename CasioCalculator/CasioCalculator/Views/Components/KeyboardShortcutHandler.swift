import SwiftUI
import AppKit

/// Captures Mac keyboard shortcuts without interfering with active TextFields
struct KeyboardShortcutHandler: NSViewRepresentable {
    let onCharacter: (String) -> Void
    let onReturn: () -> Void
    let onDelete: () -> Void
    let onEscape: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        context.coordinator.installMonitor()
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        context.coordinator.parent = self
    }

    static func dismantleNSView(_ nsView: NSView, coordinator: Coordinator) {
        coordinator.removeMonitor()
    }

    class Coordinator {
        var parent: KeyboardShortcutHandler
        private var monitor: Any?

        init(parent: KeyboardShortcutHandler) {
            self.parent = parent
        }

        func installMonitor() {
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self = self else { return event }
                // Do not intercept keys when user is typing in any TextField/TextEditor
                if let responder = NSApp.keyWindow?.firstResponder {
                    if responder is NSTextView || responder is NSTextField {
                        return event
                    }
                    let className = String(describing: type(of: responder))
                    if className.contains("Text") || className.contains("FieldEditor") {
                        return event
                    }
                }
                if event.modifierFlags.contains(.command) || event.modifierFlags.contains(.control) {
                    return event
                }

                switch event.keyCode {
                case 36, 76: // Return / Numpad Enter
                    self.parent.onReturn()
                    return nil
                case 51: // Delete / Backspace
                    self.parent.onDelete()
                    return nil
                case 53: // Escape
                    self.parent.onEscape()
                    return nil
                default:
                    if let chars = event.charactersIgnoringModifiers, !chars.isEmpty {
                        if let mapped = self.mapCharacter(chars) {
                            self.parent.onCharacter(mapped)
                            return nil
                        }
                    }
                    return event
                }
            }
        }

        func removeMonitor() {
            if let monitor = monitor {
                NSEvent.removeMonitor(monitor)
                self.monitor = nil
            }
        }

        private func mapCharacter(_ chars: String) -> String? {
            switch chars {
            case "0"..."9", ".", "(", ")", "^", "%", "!", ",":
                return chars
            case "+": return "+"
            case "-": return "−"
            case "*": return "×"
            case "/": return "÷"
            case "=":
                parent.onReturn()
                return nil
            case "p", "P": return "π"
            case "i": return "i"
            case "x", "X": return "X"
            default: return nil
            }
        }
    }
}
