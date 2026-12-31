# 命令行、AI 助手和手机

[English](automation.md) | 简体中文 | [返回 README](../README.zh-CN.md)

在“下载 → 手机和其他设备 → 手机和命令行”里打开。它们可以查看、添加、暂停和继续下载，不能删除任务、读取文件或修改设置。

```bash
"/Applications/Download Manager.app/Contents/Resources/dm" add https://example.org/file.zip
```

把 `add` 换成 `help` 可以看到 `list`、`pause`、`resume` 和 `wait` 的用法。`first ID` 先下载这一个，其他的等着；`slow 60` 打开慢速模式 60 分钟，`slow off` 恢复。接入 Claude Code 或其他支持 MCP（stdio）的助手：

```bash
claude mcp add dm -- "/Applications/Download Manager.app/Contents/Resources/dm" mcp
```

支持 aria2 的脚本和扩展可以连接 `http://127.0.0.1:6800/jsonrpc`，密钥显示在同一页。它们可以添加、查看、暂停和继续下载。Download Manager 不采用它们发来的保存位置和 Cookie，也不允许删除任务或修改设置。

手机和 Mac 连同一个 Wi-Fi，扫描二维码即可。每个请求都用密钥签名，密钥不会经网络发送。但连接没有加密，同一网络里的人可能看到文件名和链接。

## 下载完成后发消息

在“选项 → 完成后”填入服务给你的网址，再点“试一下”。每当一个下载完成或失败，Download Manager 就发一条消息。

| 服务 | 网址 |
| --- | --- |
| Discord、Slack | Webhook 地址 |
| Telegram | `https://api.telegram.org/bot<令牌>/sendMessage?chat_id=<编号>` |
| ntfy | `https://ntfy.sh/<主题>` |
| 其他 | 能接收 JSON 的任何网址 |

其他服务会收到下面的内容。`event` 是 `finished`、`failed` 或 `test`，`size` 的单位是字节：

```json
{"event":"finished","name":"file.zip","size":1048576,"site":"example.org","title":"file.zip","body":"已完成","text":"file.zip\n已完成"}
```

消息里没有下载地址。`http` 开头的网址只能是这台 Mac 或你自己网络里的设备。网址里可能带有密钥，所以不会写进设置备份。

## NAS

见[在 NAS 上安装服务端](server.zh-CN.md)。
