// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 扩展内部⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一律使用中文原文，只在显示时翻译。译文在 _locales，由 Locale/build.py 生成；Chrome 只载入用户使用的那种语言
const fluxKeys=["下载", "下载完成", "任务", "停止", "关闭", "刷新", "地址", "复制链接", "大小", "完成", "打开", "文件", "暂停", "来源", "查看", "每", "状态", "登录", "确定", "继续", "继续下载", "已完成", "确认", "正在检查", "{} 连接", "约 {}", "未知", "视频", "连接", "显示", "不显示", "是", "否", "稍后", "无", "复制诊断信息", "自动接管常见文件", "在网页播放器上显示视频下载面板", "选中多个链接时显示下载按钮", "视频面板迷你模式", "重置位置", "浏览器会话只用一个连接", "自定义视频下载面板", "显示的格式", "留空显示全部", "空格分隔，例如 mp4 webm hls dash。流媒体也支持 m3u8 和 mpd。", "隐藏小于", "KB 的普通视频", "未知大小的文件仍显示。", "位置", "右上角", "左上角", "保存并应用", "正在连接…", "当前页面的视频", "请检查格式名称", "已保存", "本机桥接正常 · 按 Option 点击可绕过接管", "在此网站恢复视频面板", "已恢复，刷新页面后生效", "网页提供下载", "已发送至 Download Manager", "链接已变化或发送失败，请重新打开面板", "媒体受保护，无法独立下载。", "独立下载", "无需播放。请在 Download Manager 接收任务后关闭网页。", "请刷新视频页后重试。", "查询独立下载画质", "正在查询…", "{} 点击重试", "自动选择最高画质", "发送至 Download Manager", "已发送", "发送失败，请重试", "请刷新页面并播放视频，再打开此面板。", "向网站查询清晰度", "合并为 MP4", "已复制", "视频清晰度", "发送失败，点击重试", "浏览器", "由 Chrome 使用当前登录状态下载", "未保存", "请在原网站重新登录 {}，然后继续。断点已保留。", "已重新登录，继续下载", "正在验证文件版本…", "请重新打开面板再试", "清晰度未知", "站点要求登录或验证，Download Manager 未获取可下载的画质。", "视频页面发生跳转，链接可能失效或需要登录。", "站点拒绝访问视频。", "请求过于频繁，请稍后重试。", "下载引擎没有适配这个网页。", "此视频受版权保护，Download Manager 不会下载。", "画质查询超时，请稍后重试。", "未找到可合并的音视频格式。", "未获取完整视频画质，请检查链接及站点访问权限。", "播放器视频流", "{} 流", "仅画面，刷新网页可取完整视频", "时长 {}", "Download Manager：下载此视频", "下载此视频", "隐藏面板", "已发送到 Download Manager", "发送失败，请检查 Download Manager", "无法启动，请重试", "边播边存", "静音快进，存完自动停", "当前播放 {}", "正在检查播放器来源…", "无需保持播放", "正在检查可选画质…", "视频已切换，请重新选择", "完整视频", "可能只有画面或声音", "正在向网站查询清晰度…", "网页上的主视频和正在播放的不是同一段，可能在播广告。", "Download Manager 检测不到完整文件或可用画质清单。", "重新查询画质", "当前格式或大小设置已过滤所有来源。", "没有检测到可下载的视频地址。请先播放视频，或刷新页面后重试。", "查询更多清晰度", "向网站查询", "不含 Cookie 和链接", "复制失败", "已保存 {}", "还缺 {} 到 {}，稍后会自动回到这一段补上。", "正在快进取数据，请不要关闭或刷新页面。", "停止保存", "不保留已保存的部分", "边播边存 {}", "退出全屏", "全屏播放", "不可用时铺满网页", "恢复完整面板", "使用迷你面板", "所有网站", "隐藏此面板", "仅本页", "在此网站不再显示", "用 Download Manager 下载所选的 {} 个链接", "视频受版权保护，已停止且未保存", "视频超过 2 GB，已停止", "页面已切换到别的视频，已停止", "已停止", "保存失败，请重试", "正在发送到 Download Manager", "已发送，请在 Download Manager 确认保存", "分段取数据失败，改为单段重试", "找不到 Download Manager 应用，请重新安装", "没有连上 Download Manager，请先打开一次 Download Manager 应用", "没有连上 Download Manager，请先打开一次 Download Manager 应用。", "分段快取", "小播放器数量：{} 个", "点此更改", "在页面左下角分段取，存完在 Download Manager 确认。", "YouTube 要求登录，独立下载不可用。请用上面的「边播边存」。", "{} 个", "✓ {} 个", "默认", "网速够时，开得越多通常越快，但更占内存和网速。如果画质下降、反复重取，请调少。短视频会自动少开。", "等待广告结束", "Download Manager 连接已断开，请检查下载列表后重试", "已结束传输，请在 Download Manager 查看结果", "复制", "最高", "清晰度", "点击视频面板时", "每次选择清晰度", "直接下载最高清晰度", "自定义", "大", "下载列表", "收起", "正常", "接收", "拒绝", "发送", "自动", "更新", "封面", "保存", "直播", "恢复", "标签", "格式", "开始", "全部", "发布者不允许保存这个视频，Download Manager 不会下载。", "下载完成前，请不要关闭或刷新这个网页。", "存成 PDF", "保存这个网页", "正在保存网页…", "不能保存这个网页，请刷新后再试", "存成文字", "时长", "还有 {} 个", "标签页", "保存多个标签页", "保存选中的标签页", "保存这个窗口的全部标签页", "正在保存，已完成 {} 个", "已保存 {} 个标签页", "已保存 {} 个，没有保存 {} 个。请先打开或刷新这些标签页", "没有可以保存的标签页", "正在保存，请稍后再试", "正在从视频页取下载地址…", "发送到", "检查", "重试"]
// 诊断信息⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠由固定短词和数值拼成，供反馈问题时使用，中文以外一律显示英文
const fluxReport={'边播边存':'Save while playing','被设置过滤':'hidden by settings','页面视频':'page videos','（嵌入框架）':' (embedded frame)','播放器':'Player','清晰度':'quality','总清单':'master lists','未查询':'not checked','进行中':'running','未使用':'not used','不可用':'unavailable','诊断':'diagnostics','时间':'Time','网站':'Site','时长':'length','状态':'state','错误':'error','加密':'Protected','框架':'frames','清单':'Lists','来源':'source','候选':'Candidates','引擎':'Engine','是':'yes','否':'no','有':'yes','无':'none'}
let fluxPatterns
const fluxMessage=k=>{try{return chrome.i18n.getMessage(k)}catch{return ''}}
const fluxOriginal=()=>['','zh_CN'].includes(fluxMessage('lang')||'')
// 文字按 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠Chrome 写，装在同类浏览器里时换成那个浏览器的名字
const fluxBrand=(()=>{try{if(/\bFirefox\//.test(navigator.userAgent))return 'Firefox';const b=(navigator.userAgentData?.brands||[]).map(x=>x.brand);return b.includes('Microsoft Edge')?'Microsoft Edge':b.includes('Brave')?'Brave':b.includes('Opera')?'Opera':''}catch{return ''}})()
const fluxSay=s=>{const t=fluxPhrase(s);return fluxBrand&&typeof t==='string'?t.replace(/\bChrom\p{L}*/gu,fluxBrand):t}
function fluxPhrase(s){
 if(typeof s!=='string'||!/[\u3000-\uffef]/.test(s)||fluxOriginal())return s
 const at=fluxKeys.indexOf(s)
 if(at>=0)return fluxMessage('s'+at)||s
 if(s.includes(' · '))return s.split(' · ').map(fluxSay).join(' · ')
 fluxPatterns||=fluxKeys.flatMap((k,i)=>k.includes('{}')?[[new RegExp('^'+k.split('{}').map(x=>x.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')).join('(.+?)')+'$'),fluxMessage('s'+i)]]:[])
 for(const [r,out] of fluxPatterns){const m=out&&r.exec(s);if(m){let i=0;return out.replaceAll('{}',()=>fluxSay(m[++i]))}}
 return s
}
function fluxSayReport(s){
 if(fluxOriginal())return s
 return s.split('\n').map(l=>l.split(/( · | )/).map(w=>Object.hasOwn(fluxReport,w)?fluxReport[w]:w.replace('（嵌入框架）',fluxReport['（嵌入框架）'])).join('')).map(l=>l.split(' · ').map(fluxSay).join(' · ')).join('\n')
}
// 弹窗：现⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有和之后变化的文字都翻译
function fluxTranslate(root){
 if(fluxOriginal()&&!fluxBrand)return
 root.dir=fluxMessage('@@bidi_dir')||'ltr'
 const text=n=>{const t=n.data.trim(),x=fluxSay(t);if(x!==t)n.data=n.data.replace(t,()=>x)}
 const node=n=>{
  if(n.nodeType===3){if(!/^(STYLE|SCRIPT)$/.test(n.parentNode?.nodeName))text(n);return}
  if(n.nodeType!==1)return
  for(const a of ['title','placeholder','aria-label']){const v=n.getAttribute(a);if(v){const x=fluxSay(v);if(x!==v)n.setAttribute(a,x)}}
  n.childNodes.forEach(node)
 }
 node(root)
 new MutationObserver(list=>{for(const m of list){if(m.type==='childList')m.addedNodes.forEach(node);else node(m.target)}}).observe(root,{subtree:true,childList:true,characterData:true,attributes:true,attributeFilter:['title','placeholder','aria-label']})
}
