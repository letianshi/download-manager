# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""安装镜像里的说明网页和窗口布局。
  make.py page 目录       生成“Install Guide 安装说明.html”
  make.py layout 卷       给已挂载的镜像写入 .DS_Store（窗口大小、图标位置、背景）"""
import ctypes,html,json,plistlib,struct,sys
from pathlib import Path
R=Path(__file__).resolve().parent;PAGE='Install Guide 安装说明.html'
LOC=json.loads((R/'text.json').read_text())
NAME={'zh-Hans':'简体中文','zh-Hant':'繁體中文','en':'English','es':'Español','fr':'Français','de':'Deutsch','it':'Italiano','pt':'Português','nl':'Nederlands','sv':'Svenska','pl':'Polski','cs':'Čeština','hu':'Magyar','ro':'Română','el':'Ελληνικά','ru':'Русский','uk':'Українська','tr':'Türkçe','ar':'العربية','fa':'فارسی','he':'עברית','ur':'اردو','hi':'हिन्दी','bn':'বাংলা','ta':'தமிழ்','th':'ไทย','vi':'Tiếng Việt','id':'Bahasa Indonesia','ms':'Bahasa Melayu','fil':'Filipino','ja':'日本語','ko':'한국어'}
STEPS=('打开 Chrome，把地址 chrome://extensions 粘贴到地址栏并按回车。','打开页面右上角的“开发者模式”，之后请保持打开。','把访达里的 Mac Download Manager Extension 文件夹拖到这个页面上。')
def section(c):
    t=LOC[c];e=html.escape
    if c=='zh-Hans':words={k:k for k in STEPS}
    else:words=dict(l.split('\t') for l in (R.parent/f'Locale/{c}.tsv').read_text().splitlines())
    def line(k):
        s=e(t[k],False)
        for n,v in t['names'].items():s=s.replace('{%s}'%n,f'<b>{e(v,False)}</b>')
        return s
    sub=''.join(f'<li>{e(words[k],False)}</li>' for k in STEPS)
    d=' dir="rtl"' if c in('ar','fa','he','ur') else ''
    return f'<section lang="{c}"{d}><h1>{e(t["title"])}</h1><ol>'+''.join(f'<li>{line(k)}</li>' for k in('drag','open','allow','setup'))+f'<li>{line("chrome")}<ul>{sub}</ul></li></ol><p>{line("needs")}</p></section>'
def page(d):
    opts=''.join(f'<option value="{c}">{NAME[c]}</option>' for c in LOC)
    # 浏览器禁用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠脚本时显示全部语言
    (Path(d)/PAGE).write_text('''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Mac Download Manager</title><style>
:root{color-scheme:light dark}body{font:16px/1.6 -apple-system,system-ui,sans-serif;max-width:640px;margin:32px auto;padding:0 20px}
select{font:inherit;padding:4px 8px}h1{font-size:26px;margin:24px 0 12px}li{margin:10px 0}ul li{margin:4px 0}p{color:GrayText;font-size:14px}
</style><label>🌐 <select hidden>'''+opts+'</select></label>'+''.join(map(section,LOC))+'''<script>
const s=document.querySelector('select'),all=[...document.querySelectorAll('section')]
const has=c=>all.some(x=>x.lang===c)
// 按系统语言的先后顺序找第一种有译文的；中文分简繁
const match=l=>{const p=l.split('-');return p[0]==='zh'?(/Hant|TW|HK|MO/i.test(l)?'zh-Hant':'zh-Hans'):p[0]==='tl'?'fil':p[0]==='iw'?'he':p[0]==='in'?'id':p[0]}
const show=c=>{for(const x of all)x.hidden=x.lang!==c;s.value=c;document.documentElement.lang=c;document.title=all.find(x=>x.lang===c).querySelector('h1').textContent}
s.hidden=false;s.onchange=()=>show(s.value);show((navigator.languages||[navigator.language]).map(match).find(has)||'en')
</script></html>
''')
def alias(p):
    "由系统生成指向背景图的替身记录，访达靠它找到图片"
    C=ctypes.CDLL('/System/Library/Frameworks/CoreServices.framework/CoreServices');ref=ctypes.create_string_buffer(80);h=ctypes.c_void_p()
    assert C.FSPathMakeRef(str(p).encode(),ref,None)==0
    assert C.FSNewAlias(None,ref,ctypes.byref(h))==0
    C.GetAliasSize.argtypes=[ctypes.c_void_p];C.GetAliasSize.restype=ctypes.c_long;n=C.GetAliasSize(h)
    return ctypes.string_at(ctypes.cast(h,ctypes.POINTER(ctypes.c_void_p))[0],n)
def layout(v):
    v=Path(v);blob=lambda b:b'blob'+struct.pack('>I',len(b))+b;pl=lambda d:blob(plistlib.dumps(d,fmt=plistlib.FMT_BINARY))
    rows=[('.','bwsp',pl(dict(ShowStatusBar=False,ShowToolbar=False,ShowTabView=False,ShowPathbar=False,ShowSidebar=False,ContainerShowSidebar=False,PreviewPaneVisibility=False,SidebarWidth=180,WindowBounds='{{240, 90}, {720, 688}}'))),
     ('.','icvp',pl(dict(viewOptionsVersion=1,backgroundType=2,backgroundImageAlias=alias(v/'.background/bg.tiff'),backgroundColorRed=1.0,backgroundColorGreen=1.0,backgroundColorBlue=1.0,gridOffsetX=0.0,gridOffsetY=0.0,gridSpacing=100.0,arrangeBy='none',showIconPreview=False,showItemInfo=False,labelOnBottom=True,textSize=12.0,iconSize=96.0,scrollPositionX=0.0,scrollPositionY=0.0))),
     ('.','vSrn',b'long'+struct.pack('>I',1))]
    for n,x,y in(('Mac Download Manager.app',190,130),('Applications',530,130),(PAGE,360,282)):rows.append((n,'Iloc',blob(struct.pack('>IIII',x,y,0xffffffff,0xffff0000))))
    rows.sort(key=lambda r:(r[0].lower(),r[1]))
    leaf=struct.pack('>II',0,len(rows))+b''.join(struct.pack('>I',len(n.encode('utf-16-be'))//2)+n.encode('utf-16-be')+k.encode()+d for n,k,d in rows);assert len(leaf)<=4096
    # 块 0 分⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠配表 0x800，块 1 目录 0x20，块 2 记录 0x1000；其余都登记为空闲
    book=struct.pack('>II',3,0)+struct.pack('>256I',0x800|11,0x20|5,0x1000|12,*[0]*253)+struct.pack('>I',1)+b'\x04DSDB'+struct.pack('>I',1)
    for i in range(32):
        free=[1<<i] if 6<=i<=10 or 13<=i<=30 else [];book+=struct.pack(f'>I{len(free)}I',len(free),*free)
    data=bytearray(0x2000);data[0:32]=b'Bud1'+struct.pack('>III',0x800,0x800,0x800)+bytes(16)
    data[0x20:0x34]=struct.pack('>IIIII',2,0,len(rows),1,0x1000);data[0x800:0x800+len(book)]=book;data[0x1000:0x1000+len(leaf)]=leaf
    (v/'.DS_Store').write_bytes(struct.pack('>I',1)+data)
if __name__=='__main__':dict(page=page,layout=layout)[sys.argv[1]](sys.argv[2])
