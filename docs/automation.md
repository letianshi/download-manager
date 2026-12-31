# Command line, AI assistants and phone

English | [简体中文](automation.zh-CN.md) | [Back to README](../README.md)

Turn these on under Downloads → Phone and other devices → Phone and command line. They can view, add, pause and resume downloads. They can't delete anything, read your files or change settings.

```bash
"/Applications/Download Manager.app/Contents/Resources/dm" add https://example.org/file.zip
```

Run it with `help` to see `list`, `pause`, `resume` and `wait`. `first ID` downloads one file now while the others wait, and `slow 60` turns on slow mode for 60 minutes (`slow off` ends it). To connect Claude Code, or another assistant that supports MCP over stdio, use:

```bash
claude mcp add dm -- "/Applications/Download Manager.app/Contents/Resources/dm" mcp
```

Scripts and extensions made for aria2 can use `http://127.0.0.1:6800/jsonrpc` with the secret token shown on the same page. They can add, view, pause and resume downloads. Download Manager ignores the folder and cookies they send, and refuses to delete anything or change settings.

For a phone, scan the QR code while both devices are on the same Wi-Fi. Every request is signed with a key that is never sent over the network, but the connection isn't encrypted, so others on that network may see file names and links.

## Messages when a download ends

Under Options → When done, enter the address your service gives you and click Test. Download Manager sends one message each time a download finishes or fails.

| Service | Address |
| --- | --- |
| Discord, Slack | The webhook address |
| Telegram | `https://api.telegram.org/bot<token>/sendMessage?chat_id=<id>` |
| ntfy | `https://ntfy.sh/<topic>` |
| Others | Any address that accepts JSON |

Other services receive this. `event` is `finished`, `failed` or `test`, and `size` is in bytes:

```json
{"event":"finished","name":"file.zip","size":1048576,"site":"example.org","title":"file.zip","body":"Completed","text":"file.zip\nCompleted"}
```

The download address is never sent. Addresses that start with `http` work only for your Mac and your own network. The address may contain a secret, so it isn't included in settings backups.

## A NAS

See [Server for a NAS](server.md).
