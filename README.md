# Active App Grouper

A KDE Plasma 6 panel widget that shows all windows of the currently focused application as a tab-like strip.

When you have 3 VS Code windows open and one is focused, only those 3 appear. Switch to Firefox and the strip swaps to show your Firefox windows.

## Features

- **Active app filtering** — dynamically shows only windows matching the focused application
- **Tab-like display** — icon + window title for each window, similar to the stock Task Manager
- **Rename tabs** — right-click any tab to assign a custom alias (session lifetime)
- **Click to activate** — left-click switches to that window
- **Middle-click to close** — close a window directly from the strip
- **Configurable appearance** — custom font family, font size, alternating row colors, max tab width
- **Sticky delay** — optional delay before switching to a new app (prevents flicker during fast alt-tabbing)
- **Tooltip on hover** — shows tab name and application name

## Requirements

- KDE Plasma 6.0 or later
- Standard KDE Frameworks 6 (no extra dependencies)
- Works on both Wayland and X11

## Installation

### From source

```bash
kpackagetool6 -t Plasma/Applet -i .
```

Then right-click your panel, select **Add Widgets**, and search for **Active App Grouper**.

### Update

```bash
kpackagetool6 -t Plasma/Applet -u .
```

Restart plasmashell to pick up changes:

```bash
kquitapp6 plasmashell && kstart plasmashell
```

### Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r org.mcard.activeappgrouper
```

## Configuration

Right-click the widget and select **Configure** to access settings:

- **Font family** — dropdown of all system fonts, or leave blank for default
- **Font size** — common sizes from 7pt to 48pt, or default
- **Alternating row colors** — toggle with custom even/odd colors
- **Max task width** — maximum pixel width per tab entry
- **Show tooltip on hover** — text tooltip with tab name and app name
- **Sticky delay** — milliseconds to wait before switching to a new app (0 = instant)

## License

GPL-2.0-or-later
