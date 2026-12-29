# Command line, AI assistants and phone

English | [简体中文](automation.zh-CN.md) | [Back to README](../README.md)

Turn these on under Downloads → Phone and command line. They can view, add, pause and resume downloads. They can't delete anything, read your files or change settings.

```bash
"/Applications/Mac Download Manager.app/Contents/Resources/mdm" add https://example.org/file.zip
```

Run it with `help` to see `list`, `pause`, `resume` and `wait`. To connect Claude Code, or another assistant that supports MCP over stdio, use:

```bash
claude mcp add mdm -- "/Applications/Mac Download Manager.app/Contents/Resources/mdm" mcp
```

Scripts and extensions made for aria2 can use `http://127.0.0.1:6800/jsonrpc` with the secret token shown on the same page. They can add, view, pause and resume downloads. Mac Download Manager ignores the folder and cookies they send, and refuses to delete anything or change settings.

For a phone, scan the QR code while both devices are on the same Wi-Fi. Every request is signed with a key that is never sent over the network, but the connection isn't encrypted, so others on that network may see file names and links.
