# 在 NAS 上安装服务端

[English](server.md) | 简体中文 | [返回说明](../README.zh-CN.md)

这是一个小程序，装在 NAS 或一直开着的电脑上。Mac 或手机把链接发给它，它下载到自己的硬盘，Mac 关机也不影响。它能下载普通文件，以及 yt-dlp 支持的网站上的视频；不能下载 BT、录直播，也不能下载要用浏览器登录的文件。

Docker 文件还没有在真正的 NAS 上试过，欢迎反馈。

## 用 Docker 安装

1. 把源代码放到 NAS 上：`git clone https://github.com/letianshi/download-manager.git`，或者在 GitHub 下载 ZIP。
2. 打开 `Server/compose.yml`，把 `./downloads` 改成你要的文件夹。先建好这个文件夹和旁边的 `data` 文件夹，再把 `user` 改成 `id` 命令显示的数字。
3. 在项目文件夹里运行：

```bash
docker compose -f Server/compose.yml up -d --build
```

4. 查看网址：

```bash
docker compose -f Server/compose.yml logs
```

## 不用 Docker

需要 Python 3.10 或更高版本，还有 FFmpeg。在项目文件夹里运行：

```bash
python3 -m pip install --no-deps --require-hashes -r requirements.txt
```

```bash
DMS_DIR=/下载文件夹 DMS_DATA=/数据文件夹 python3 Server/server.py
```

想让它开机后自动运行，可以用 NAS 的计划任务或 systemd 启动。

## 连接

程序会显示一个网址，像 `http://NAS-ADDRESS:47822/#…`。把 `NAS-ADDRESS` 换成 NAS 的 IP 地址。

- **Mac：** 点“下载 → 手机和其他设备 → 用 NAS 下载…”，粘贴网址，点“确定”。已经在列表里的任务，可以右键选“交给 NAS 下载”。
- **手机：** 在浏览器里打开这个网址，页面会用浏览器的语言显示。

`#` 后面是密钥。拿到密钥的人可以查看、添加和移除下载。移除任务只会删掉没下完的部分，不会删除已经下完的文件。想换密钥，先停止程序，删除数据文件夹里的 `key`，再重新启动。

## 设置

| 变量 | 含义 | 默认 |
| --- | --- | --- |
| `DMS_DIR` | 存放下载文件的文件夹 | `downloads` |
| `DMS_DATA` | 存放密钥和列表的文件夹 | `data` |
| `DMS_PORT` | 端口 | `47822` |
| `DMS_LIMIT` | 同时下载几个，1 到 8 | `3` |

## 安全

每个请求都用密钥签名，每个签名只能用一次。连接没有加密，同一网络里的其他人可能看到文件名和链接。**不要把这个端口开放到互联网。** 想在外面连接 NAS，请用 VPN。

两台设备的时间相差不能超过五分钟。

有密钥的人可以让 NAS 访问你家里网络中的地址，和你在那里用浏览器访问一样。

## 更新

取得新的源代码，再运行同样的命令。列表和密钥都留在数据文件夹里。Docker 镜像里的 yt-dlp 要重新构建才会更新。
