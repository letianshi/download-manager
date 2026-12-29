# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""用户协议和隐私政策：每种界面语言都有译文，日期、标题和条目与英文正本一致，应用里带的是同一份。"""
import os,re
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=Path(os.environ.get('FLUX_TEST_APP') or G/'DownloadManager.app').resolve()/'Contents/Resources'
clean=lambda s:re.sub('[\u200b\u200c\u2060]','',s)
day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
langs={f.stem for f in (G/'Locale').glob('*.tsv')}-{'en'}|{'zh-Hans'}
def shape(s):
    s=re.sub(r'<!--nav-->.*?<!--/nav-->','',clean(s),flags=re.S)
    return [re.match(r'#+ |- |',l)[0]+'**'*l.count('**') for l in s.splitlines() if l.strip() and not l.startswith('<')]
assert len(langs)==31,sorted(langs)
for kind in('TERMS','PRIVACY'):
    top=G/f'{kind}.md';want=shape(top.read_text());assert len(want)>20 and 'Effective date: '+day in clean(top.read_text()),kind
    assert (A/top.name).read_bytes()==top.read_bytes(),f'应用里的 {top.name} 不是最新的，请重新构建'
    here={f.name:f for f in (G/'docs/legal').glob(kind+'.*.md')};app={f.name:f for f in (A/'Legal').glob(kind+'.*.md')}
    assert set(here)==set(app)=={f'{kind}.{l}.md' for l in langs},(kind,set(here)^set(app),{f'{kind}.{l}.md' for l in langs}^set(here))
    for n,f in here.items():
        s=f.read_text();assert day in clean(s),f'{n} 的日期不是 {day}'
        assert shape(s)==want,f'{n} 的标题、条目或加粗与英文不同'
        assert app[n].read_bytes()==f.read_bytes(),f'应用里的 {n} 不是最新的，请重新构建'
# 协议窗口的语言菜单列出应用里的每种语言，名称要和译文文件对得上
have={d.stem for d in A.glob('*.lproj')}-{'Base'};assert have==langs|{'en'},have^(langs|{'en'})
src=(G/'Source/legal.swift').read_text();assert 'for (c,n) in allLanguages{swap.addItem' in src and 'Legal/\\(kind).\\(code).md' in src
print(f'PASS 用户协议和隐私政策：32 种语言，日期 {day}')
