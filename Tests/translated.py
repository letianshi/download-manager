# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""每一处界面文字都要有译文，每种语言的条目和占位符都要与英文一致。"""
import json,re,sys
from pathlib import Path
R=Path(__file__).resolve().parents[1];cj=re.compile('[\u4e00-\u9fff]')
# 内部比较、文件或诊断用的词，不显示
INTERNAL={'写入失败','Mac Download Manager 诊断','从视频开头收集','请在 Mac Download Manager 确认保存'}
clean=lambda s:re.sub('[\u200b\u200c\u2060]','',s)
hole=lambda s:re.sub(r'%(?:\d\$)?(?:lld|@)','{}',s)
read=lambda f:[l.split('\t') for l in f.read_text().splitlines()]
bad=[];tables={f.stem:read(f) for f in (R/'Locale').glob('*.tsv')};en=tables['en'];order=[r[0] for r in en]
assert len(set(order))==len(order),'重复条目'
for lang,rows in tables.items():
    if [r[0] for r in rows]!=order:bad.append(f'{lang}：条目与 en.tsv 不同');continue
    for k,*v in rows:
        if len(v)!=1 or not v[0].strip() or hole(k).count('{}')!=hole(v[0]).count('{}') or sorted(re.findall('%lld|%@',k))!=sorted(re.findall('%lld|%@',re.sub(r'\d\$','',v[0]))):bad.append(f'{lang}：{k} → {v}')
        elif lang not in('ja','zh-Hant') and cj.search(v[0]):bad.append(f'{lang} 含中文：{v[0]}')
keys={hole(k) for k in order}
def swift(line):
    i=0
    while (i:=line.find('"',i))>=0:
        j=i+1;out=''
        while j<len(line) and line[j]!='"':
            if line.startswith('\\(',j):
                d=1;j+=2
                while d:d+={'(':1,')':-1}.get(line[j],0);j+=1
                out+='{}'
            elif line[j]=='\\':out+={'n':'\n'}.get(line[j+1],line[j+1]);j+=2
            else:out+=line[j];j+=1
        yield out;i=j+1
def known(s,extra=''):
    s=s.strip()
    if not cj.search(s) or s in keys or s in INTERNAL:return True
    if ' · ' in s and all(known(p,extra) for p in s.split(' · ')):return True
    return any(s.strip(' ·') in k for k in keys) or s.strip(' ·') in extra
for f in sorted(p.stem for p in (R/'Source').glob('*.swift') if p.stem not in('icons','language')):
    for n,l in enumerate(clean((R/f'Source/{f}.swift').read_text()).split('\n'),1):
        bad+=[f'{f}.swift:{n} {s}' for s in swift(re.sub(r'(^|\s)//.*','',l)) if not known(s)]
    # 按钮、标签和 tr() 里的文字按原样查表，必须完全一致
    for n,l in enumerate(clean((R/f'Source/{f}.swift').read_text()).split('\n'),1):
        for m in re.finditer(r'\b(?:Text|Button|Toggle|Picker|TextField|SecureField|Menu|Label|Stepper|tr|tell|Problem|Failure)\("',l):
            s=next(swift(l[m.end()-1:]),'')
            if cj.search(s) and hole(s) not in keys and s not in INTERNAL and ' · ' not in s:bad.append(f'{f}.swift:{n} 没有完全一致的条目：{s}')
report=(R/'Locale/i18n.tail.js').read_text()
for f in ('capture.js','popup.js','quality.js','video.js'):
    for n,l in enumerate(clean((R/'Chrome'/f).read_text()).split('\n'),1):
        if re.match(r'\s*//',l):continue
        for a,b in re.findall(r"'((?:[^'\\\n]|\\.)*)'|`([^`]*)`",re.sub(r'\s//.*','',l)):
            for s in re.split(r'\$\{.*?\}',a or b):
                s=re.sub(r'<[^>]*>','',s).strip()
                if not known(s,report):bad.append(f'{f}:{n} {s}')
for s in re.findall('>([^<]*)<|placeholder="([^"]*)"',re.sub('<style>.*?</style>','',clean((R/'Chrome/popup.html').read_text()),flags=re.S)):
    s=''.join(s).strip()
    if cj.search(s) and s not in keys:bad.append('popup.html '+s)
msgs={p.parent.name:json.loads(p.read_text()) for p in (R/'Chrome/_locales').glob('*/messages.json')}
want=msgs['en'].keys()
for l,m in msgs.items():
    if l!='zh_CN' and m.keys()!=want or l=='zh_CN' and not {k for k in want if not re.fullmatch(r's\d+',k)}<=m.keys():bad.append('_locales/'+l)
if cj.search(clean((R/'Chrome/manifest.json').read_text())):bad.append('manifest.json 有中文')
source=clean('\n'.join(p.read_text() for d in('Source','Chrome') for p in (R/d).glob('*') if p.suffix in('.swift','.js','.html') and p.name!='i18n.js'))
unused=[k for k in order if k[0]!='@' and not all(p in re.sub(r'\\\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)','{}',source) for p in hole(k).split('{}'))]
if '-u' in sys.argv:print('未使用：',*unused,sep='\n')
if bad:print('\n'.join(bad));sys.exit('翻译不完整')
print(f'PASS {len(tables)+1} 种语言，每种 {len(order)} 条')
