# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""网页存成文字：标题、段落、列表、表格、代码、链接，去掉导航、广告和看不见的内容。在系统的网页视图里运行扩展用的同一段脚本。"""
import os,subprocess,tempfile
from pathlib import Path
G=Path(__file__).resolve().parents[1]
MAIN=r'''import WebKit
let a=CommandLine.arguments,js=try! String(contentsOfFile:a[1],encoding:.utf8)
final class N:NSObject,WKNavigationDelegate{func webView(_ w:WKWebView,didFinish n:WKNavigation!){w.evaluateJavaScript(js+"\n;pageText(document,'https://site.example/a/b.html?x=1')"){v,e in print(v as? String ?? "ERR \(String(describing:e))");exit(0)}}}
_=NSApplication.shared;let n=N(),c=WKWebViewConfiguration();c.defaultWebpagePreferences.allowsContentJavaScript=false
let w=WKWebView(frame:NSRect(x:0,y:0,width:900,height:900),configuration:c);w.navigationDelegate=n;w.loadHTMLString(try! String(contentsOfFile:a[2],encoding:.utf8),baseURL:URL(string:"https://site.example/a/b.html"))
DispatchQueue.main.asyncAfter(deadline:.now()+40){exit(2)};RunLoop.main.run()
'''
LONG='这是一段足够长的正文，用来判断哪里才是文章的主体部分，不是导航也不是评论。'*3
PAGE=f'''<!doctype html><meta charset=utf-8><title>题目 * 一 - 网站名</title><meta name=author content="某人"><meta property="article:published_time" content="2026-01-02T03:04:05Z">
<nav><ul><li><a href=/1>{LONG}</a></ul></nav><div class=sidebar><p>侧栏{LONG}</p></div>
<main><article><header><h1>题目 * 一</h1></header><p>{LONG}<b>粗 </b>和<i>斜</i>，<a href="../c d(1).html">链接</a><a href="javascript:alert(1)">坏链接</a><script>x()</script></p>
<div class="ad-slot"><p>广告词广告词</p></div><p style="display:none">看不见的字{LONG}</p>
<h2>小节 <a href="#x">一</a></h2><p># 不是标题<br>1. 不是列表 a_b [c] `d` &lt;tag&gt;</p><ul><li>甲<ul><li>甲一</li></ul></li><li><p>乙</p><p>乙二</p></li></ul><ol start=3><li>三</li><li>四</li></ol>
<blockquote><p>引用</p><p>第二段</p></blockquote><pre class="language-py"><code>def f():
    return "```"</code></pre><p>行内 <code>a`b</code> 代码</p>
<table><tr><th>名<th>值</tr><tr><td>a|b<td>2</tr></table><figure><img src="/p.png" alt="图 [1]" width=300 height=200><figcaption>说明</figcaption></figure><img src="data:image/png;base64,AAAA"><p>{LONG}</p></article>
<div id=comments><p>评论{LONG}</p></div></main><footer><p>版权{LONG}</p></footer>'''
WANT=f'''# 题目 \\* 一

<https://site.example/a/b.html?x=1> · 某人 · 2026-01-02

{LONG}**粗** 和*斜*，[链接](https://site.example/c%20d%281%29.html)坏链接

## 小节 一

\\# 不是标题  
1\\. 不是列表 a\\_b \\[c\\] \\`d\\` \\<tag\\>

- 甲
  - 甲一
- 乙

  乙二

3. 三
4. 四

> 引用
>
> 第二段

````py
def f():
    return "```"
````

行内 ``a`b`` 代码

| 名 | 值 |
| --- | --- |
| a\\|b | 2 |

![图 \\[1\\]](https://site.example/p.png)

说明

{LONG}
'''
with tempfile.TemporaryDirectory(prefix='flux-text-') as t:
    W=Path(t);(W/'main.swift').write_text(MAIN);env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools')
    subprocess.run(['swiftc','-module-cache-path',G/'build/cache',W/'main.swift','-o',W/'t'],env=env,check=True)
    def text(h):(W/'p.html').write_text(h);r=subprocess.run([W/'t',G/'Chrome/readable.js',W/'p.html'],capture_output=True,text=True,timeout=60);assert r.returncode==0,r;return r.stdout[:-1]
    import difflib
    x=text(PAGE);assert x==WANT,'\n'.join(difflib.unified_diff(WANT.split('\n'),x.split('\n'),lineterm=''))
    # 不用 article 的旧网页，正文按段落找；没有内容的网页返回空
    x=text(f'<!doctype html><title>旧</title><div class=menu><a href=/a>{LONG}</a></div><div><div class=text><p>{LONG}甲</p><p>{LONG}乙</p></div><div class="related-posts"><p>推荐{LONG}</p></div></div>');assert '甲\n\n' in x and '乙' in x and '推荐' not in x and x.startswith('# 旧\n'),x
    assert text('<!doctype html><title>空</title><body><img src=data:,x>')==''
print('PASS 网页存成文字')
