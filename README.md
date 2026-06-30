# ControllerCommandMapper

A tiny macOS SwiftUI app that maps a PlayStation controller to keyboard commands.

Default mappings:

- Cross / X → Control + Space, intended as the Wispr Flow activation shortcut
- Circle → Return / Enter, intended to accept changes
- Square → Command + Z, undo
- Triangle → Escape, cancel

## Requirements

- macOS 13+
- Xcode installed
- PlayStation DualSense or DualShock controller connected by USB or Bluetooth

## Run from Terminal

```bash
cd ControllerCommandMapper
swift run
```

## Build in Xcode

```bash
open Package.swift
```

Then press Run.

## Required macOS permission

Go to:

System Settings → Privacy & Security → Accessibility

Enable this app, or Terminal/Xcode if running from there.

## Customize Wispr Flow shortcut

In `ControllerCommandMapper/main.swift`, edit this section:

```swift
case "cross":
    sendShortcut(keyCode: 49, modifiers: [.maskControl])
```

Common key codes:

- Space: `49`
- Return: `36`
- Escape: `53`
- Z: `6`

Common modifiers:

- Command: `.maskCommand`
- Control: `.maskControl`
- Option: `.maskAlternate`
- Shift: `.maskShift`

Example: Command + Shift + Space

```swift
sendShortcut(keyCode: 49, modifiers: [.maskCommand, .maskShift])
```
