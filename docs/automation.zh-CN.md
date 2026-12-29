# 命令行、AI 助手和手机

[English](automation.md) | 简体中文 | [返回 README](../README.zh-CN.md)

在“下载 → 手机和命令行”里打开。它们可以查看、添加、暂停和继续下载，不能删除任务、读取文件或修改设置。

```bash
"/Applications/Mac Download Manager.app/Contents/Resources/mdm" add https://example.org/file.zip
```

把 `add` 换成 `help` 可以看到 `list`、`pause`、`resume` 和 `wait` 的用法。接入 Claude Code 或其他支持 MCP（stdio）的助手：

```bash
claude mcp add mdm -- "/Applications/Mac Download Manager.app/Contents/Resources/mdm" mcp
```

支持 aria2 的脚本和扩展可以连接 `http://127.0.0.1:6800/jsonrpc`，密钥显示在同一页。它们可以添加、查看、暂停和继续下载。Mac Download Manager 不采用它们发来的保存位置和 Cookie，也不允许删除任务或修改设置。

手机和 Mac 连同一个 Wi-Fi，扫描二维码即可。每个请求都用密钥签名，密钥不会经网络发送。但连接没有加密，同一网络里的人可能看到文件名和链接。
