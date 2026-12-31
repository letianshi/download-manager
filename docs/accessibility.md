# Accessibility

Download Manager can be used with VoiceOver, from the keyboard alone, and with larger text or higher contrast. Everything here works in all 32 interface languages.

[简体中文](accessibility.zh-CN.md) · [Back to the README](../README.md)

## VoiceOver

- Each download is read as one item: file name, status or percentage, size, speed, time left and queue.
- Press **VO-Space** on a download to open its progress or properties.
- Open the Actions menu (**VO-Command-Space**) on a download to resume, stop, open, show in Finder, delete, or move it up and down in the queue.
- Toolbar buttons, categories, column headers, menus and text fields all have names. Column headers also say which way the list is sorted, and their Actions menu can change the column width.
- While VoiceOver is on, finished and failed downloads are announced, whether or not the app is in front. The setting “Notify when a download finishes or fails” doesn’t affect this.
- In Chrome, the video panel and each quality in its menu can be reached with Tab and pressed with Return or Space. Esc closes the menu. Results are read out.

## Keyboard

| Keys | Action |
| --- | --- |
| ↑ ↓ | Select the previous or next download |
| Shift-↑ Shift-↓ | Extend the selection |
| Page Up, Page Down, Home, End | Move ten rows, or to either end |
| Return | Open progress or properties |
| Space | Preview a finished file; stop or resume an unfinished one |
| Delete | Remove the selected downloads |
| ⌘A | Select all |
| ⌘N | Add a URL |
| ⌘V | Download the copied link |
| ⌘F | Search file names |
| ⌘+ ⌘− | Make text bigger or smaller |
| Option-← Option-→ | Make the selected column narrower or wider |

To move between buttons and menus with Tab, turn on **System Settings > Keyboard > Keyboard navigation**.

## Text size

Choose Standard, Large or Extra large in **Options > General > Text size**, or press ⌘+ and ⌘−. The main window, its toolbar, progress windows and dialogs all follow this setting. Long labels can still be shortened in a narrow window; point at a toolbar button to see its full name.

## Color, contrast and motion

- Light and dark appearance follow the system, or can be set in Options.
- With **Increase contrast** turned on in System Settings, selected categories, progress tracks and backgrounds use stronger colors.
- Status is always written out in words or as a percentage. It is never shown by color alone.
- The app’s own windows have no moving effects, so there is nothing extra to turn off for **Reduce motion**.

## Known limits

- The small window for running downloads stays above other windows. Its buttons are read with the name of the file.
- The floating drop target takes links by dragging only. Use ⌘V or ⌘N instead.

If something can’t be reached or is read incorrectly, please [open an issue](https://github.com/letianshi/download-manager/issues) and say which macOS version and assistive technology you use.
