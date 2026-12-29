# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""安装镜像的说明：语言与界面一致，按钮名都填好，网页每种语言一节，窗口布局文件结构正确。"""
import importlib.util,json,re,struct,tempfile
from pathlib import Path
G=Path(__file__).resolve().parents[1];s=importlib.util.spec_from_file_location('make',G/'Installer/make.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
want={p.stem for p in (G/'Locale').glob('*.tsv')}|{'zh-Hans'}
assert set(m.LOC)==want==set(m.NAME),set(m.LOC)^want
assert set(re.findall(r'"([\w-]+)"',re.search(r'let first=\[(.*?)\]',(G/'Installer/draw.swift').read_text())[1]))==want
for c,t in m.LOC.items():
    assert '{a}' in t['drag'] and all(x in t['open'] for x in('{a}','{d}')) and all(x in t['allow'] for x in('{s}','{p}','{o}')),c
    assert set(t['names'])==set('aspod') and all(t['names'].values()),c
    if c not in('zh-Hans','zh-Hant','ja'):assert not re.search('[\u4e00-\u9fff]',json.dumps(t,ensure_ascii=False)),c
with tempfile.TemporaryDirectory() as d:
    d=Path(d);m.page(d);h=(d/m.PAGE).read_text();assert h.count('<section')==len(want) and not re.search(r'\{[a-z]\}',re.sub('<style>.*?</style>|<script>.*?</script>','',h,flags=re.S)) and 'http' not in h
    (d/'.background').mkdir();(d/'.background/bg.tiff').write_bytes(b'x');m.layout(d);b=(d/'.DS_Store').read_bytes()
    assert b[:8]==b'\0\0\0\1Bud1' and len(b)==8196;a=struct.unpack('>I',b[12+0:16])[0] and struct.unpack('>I',b[8:12])[0];n=struct.unpack('>I',b[4+0x1004:4+0x1008])[0];assert a==0x800 and n==6
    assert b.count(b'Ilocblob')==3 and b'bg.tiff' in b
print('PASS 安装说明',len(want),'种语言')
