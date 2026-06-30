import SwiftUI
import GameController
import ApplicationServices

@main
struct ControllerCommandMapperApp: App {
    @StateObject private var mapper = ControllerMapper()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(mapper)
                .frame(width: 520, height: 360)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var mapper: ControllerMapper

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("PlayStation Controller Mapper")
                .font(.title2.bold())

            Text(mapper.controllerStatus)
                .font(.headline)

            Divider()

            Group {
                mappingRow("✕ Cross", "Wispr Flow shortcut")
                mappingRow("○ Circle", "Accept changes / Return")
                mappingRow("□ Square", "Undo / ⌘Z")
                mappingRow("△ Triangle", "Escape / Cancel")
            }

            Divider()

            Text("Before using: System Settings → Privacy & Security → Accessibility → enable this app.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack {
                Button("Request Accessibility Permission") {
                    mapper.requestAccessibilityPermission()
                }
                Button("Refresh Controllers") {
                    mapper.scanControllers()
                }
            }
        }
        .padding(24)
        .onAppear {
            mapper.start()
        }
    }

    private func mappingRow(_ button: String, _ action: String) -> some View {
        HStack {
            Text(button).frame(width: 110, alignment: .leading)
            Text("→")
            Text(action).foregroundStyle(.secondary)
        }
    }
}

final class ControllerMapper: ObservableObject {
    @Published var controllerStatus = "No controller connected yet. Connect via USB or Bluetooth."

    private var lastButtonPress: [String: Date] = [:]
    private let debounceInterval: TimeInterval = 0.25

    func start() {
        requestAccessibilityPermission()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(controllerDidConnect),
            name: .GCControllerDidConnect,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(controllerDidDisconnect),
            name: .GCControllerDidDisconnect,
            object: nil
        )

        GCController.startWirelessControllerDiscovery {}
        scanControllers()
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    func scanControllers() {
        let controllers = GCController.controllers()
        if let controller = controllers.first {
            setup(controller)
        } else {
            DispatchQueue.main.async {
                self.controllerStatus = "No controller connected yet. Connect via USB or Bluetooth."
            }
        }
    }

    @objc private func controllerDidConnect(_ notification: Notification) {
        guard let controller = notification.object as? GCController else { return }
        setup(controller)
    }

    @objc private func controllerDidDisconnect(_ notification: Notification) {
        DispatchQueue.main.async {
            self.controllerStatus = "Controller disconnected."
        }
    }

    private func setup(_ controller: GCController) {
        DispatchQueue.main.async {
            self.controllerStatus = "Connected: \(controller.vendorName ?? "Game Controller")"
        }

        guard let gamepad = controller.extendedGamepad else {
            DispatchQueue.main.async {
                self.controllerStatus = "Controller connected, but extended gamepad profile was not available."
            }
            return
        }

        gamepad.buttonA.pressedChangedHandler = { [weak self] _, _, pressed in
            if pressed { self?.handleButton("cross") }
        }

        gamepad.buttonB.pressedChangedHandler = { [weak self] _, _, pressed in
            if pressed { self?.handleButton("circle") }
        }

        gamepad.buttonX.pressedChangedHandler = { [weak self] _, _, pressed in
            if pressed { self?.handleButton("square") }
        }

        gamepad.buttonY.pressedChangedHandler = { [weak self] _, _, pressed in
            if pressed { self?.handleButton("triangle") }
        }
    }

    private func handleButton(_ name: String) {
        guard shouldFire(name) else { return }

        switch name {
        case "cross":
            // TODO: Replace this with your actual Wispr Flow activation shortcut.
            // Current default: Control + Space.
            sendShortcut(keyCode: 49, modifiers: [.maskControl])
        case "circle":
            // Return / Enter.
            sendKey(keyCode: 36)
        case "square":
            // Command + Z.
            sendShortcut(keyCode: 6, modifiers: [.maskCommand])
        case "triangle":
            // Escape.
            sendKey(keyCode: 53)
        default:
            break
        }
    }

    private func shouldFire(_ button: String) -> Bool {
        let now = Date()
        if let last = lastButtonPress[button], now.timeIntervalSince(last) < debounceInterval {
            return false
        }
        lastButtonPress[button] = now
        return true
    }

    private func sendKey(keyCode: CGKeyCode) {
        let source = CGEventSource(stateID: .hidSystemState)
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }

    private func sendShortcut(keyCode: CGKeyCode, modifiers: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        keyDown?.flags = modifiers
        keyUp?.flags = modifiers
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}
