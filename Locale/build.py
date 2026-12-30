# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""由 Locale/语言.tsv 生成语言包。每行是“中文原文 制表符 译文”，{}、%lld、%@ 是会被替换的内容，必须保留。
  python3 Locale/build.py            生成 Chrome/_locales 和 Chrome/i18n.js
  python3 Locale/build.py 目录       在应用的 Resources 目录生成 .lproj
增加语言：复制 en.tsv 翻译右侧，再在下面的表里加一行。"""
import json,re,shutil,sys
from pathlib import Path
L=Path(__file__).resolve().parent;G=L.parent
# 文件名（也⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠是 macOS 的语言代号）对应的 Chrome 语言代号；Chrome 没有乌尔都语
CHROME={'pt':['pt_BR','pt_PT'],'zh-Hant':['zh_TW'],'nb':['no'],'ur':[]}
def read(f):return dict(l.split('\t') for l in f.read_text().splitlines())
langs={f.stem:read(f) for f in sorted(L.glob('*.tsv'))};en=langs['en']
def q(s):return '"'+s.replace('\\','\\\\').replace('"','\\"')+'"'
def used(k,text):return all(p in text for p in k.split('{}'))
if len(sys.argv)>1:
    R=Path(sys.argv[1])
    for lang,t in {**langs,'zh-Hans':{k:k for k in en}}.items():
        d=R/(lang+'.lproj');d.mkdir(exist_ok=True);rows={k:v for k,v in t.items() if k[0]!='@'}
        (d/'Localizable.strings').write_text(''.join(f'{q(k)} = {q(v)};\n' for k,v in rows.items() if '{}' not in k))
        # 其他应用“⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠服务”菜单里的名称
        (d/'ServicesMenu.strings').write_text(f'"Download with Download Manager" = {q(t.get("@menuLink") or "用 Download Manager 下载")};\n')
        k='用来和同一网络里的设备互传文件，以及从这些设备下载。';(d/'InfoPlist.strings').write_text(f'NSLocalNetworkUsageDescription = {q(t.get(k) or k)};\n')
        if lang!='zh-Hans':(d/'Phrases.tsv').write_text(''.join(f'{k}\t{v}\n' for k,v in rows.items()))
else:
    C=G/'Chrome';text='\n'.join((C/f).read_text() for f in('capture.js','popup.js','quality.js','video.js','popup.html'))
    for c in '\u200b\u200c\u2060':text=text.replace(c,'')
    keys=[k for k in en if k[0]!='@' and re.search('[\u4e00-\u9fff]',k) and used(k,text)]
    (C/'i18n.js').write_text((L/'i18n.head.js').read_text()+'const fluxKeys='+json.dumps(keys,ensure_ascii=False)+'\n'+(L/'i18n.tail.js').read_text())
    if (C/'_locales').exists():shutil.rmtree(C/'_locales')
    zh=read(L/'zh-Hans.txt')
    for lang,t in {**langs,'zh-Hans':zh}.items():
        for code in ['zh_CN'] if lang=='zh-Hans' else CHROME.get(lang,[lang]):
            m={'lang':code,**{k[1:]:v for k,v in t.items() if k[0]=='@'}}
            if lang!='zh-Hans':m.update({f's{i}':t[k] for i,k in enumerate(keys)})
            d=C/'_locales'/code;d.mkdir(parents=True);(d/'messages.json').write_text(json.dumps({k:{'message':v} for k,v in m.items()},ensure_ascii=False,indent=0)+'\n')
