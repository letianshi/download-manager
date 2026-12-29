# Mac Download Manager plug-ins / Mac Download Manager 插件

A plug-in turns a page address into a list of files. It is one `.js` file. Add it under Downloads → Plug-ins.

插件把一个网页地址变成文件列表。它是一个 `.js` 文件，在“下载 → 插件”里添加。

```js
// @name Example gallery
// @match gallery.example.org
// @host images.example.net

function resolve(url) {
  const page = mdm.get(url)
  if (!page) return { files: [] }
  const files = [...page.matchAll(/data-file="(https:[^"]+)"/g)].map((m, i) => ({
    path: `photos/${i + 1}.jpg`,
    url: m[1],
  }))
  return { title: 'Gallery', files }
}
```

| | English | 中文 |
| --- | --- | --- |
| `@name` | Name shown in Mac Download Manager | 在 Mac Download Manager 里显示的名称 |
| `@match` | Sites whose links open this plug-in, including subdomains | 哪些网站的链接使用这个插件，包括子域名 |
| `@host` | Other sites the plug-in may read | 插件还可以读取的其他网站 |
| `resolve(url)` | Returns `{title, files}` | 返回 `{title, files}` |
| `files` | `path` and `url` are required. `size` and `sum` (MD5, SHA-1 or SHA-256 in lower case) are optional | `path` 和 `url` 必填，`size` 和 `sum`（小写的 MD5、SHA-1 或 SHA-256）可选 |
| `mdm.get(url)` | Text of an https page on a declared site, or nothing if it fails | 读取已声明网站的 https 网页文字，失败时没有返回值 |

## Limits / 限制

- Plug-ins run in a separate process with no access to files, Mac Download Manager settings, cookies or your sign-ins. 插件在单独的进程里运行，不能访问文件、Mac Download Manager 设置、Cookie 和登录状态。
- Up to 40 requests, 8 MB each and 40 seconds in total. Redirects must stay on declared sites. 最多 40 次请求，每次 8 MB，总共 40 秒，重定向也只能到已声明的网站。
- There is no `fetch`, `XMLHttpRequest`, timers or asynchronous code. 没有 `fetch`、`XMLHttpRequest`、定时器和异步代码。
- The files a plug-in returns may be on any site, and you choose which ones to download. Add only plug-ins you trust, and don't write ones that get around DRM, payment or sign-in. 插件返回的文件可以在任何网站，由你勾选后才下载。只添加你信任的插件，不要编写绕过 DRM、付费或登录的插件。
