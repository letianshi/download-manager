# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Firefox 扩展：由 Chrome 目录生成，清单符合 Firefox 的要求，编号在三处一致，代码与 Chrome 版相同。"""
import json,re,subprocess,sys,tempfile
from pathlib import Path
G=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='flux-fox-') as t:
    D=Path(t)/'x';subprocess.run([sys.executable,'-I',G/'Firefox/make.py',D],check=True)
    m=json.loads((D/'manifest.json').read_text());c=json.loads((G/'Chrome/manifest.json').read_text());g=m['browser_specific_settings']['gecko'];id=g['id']
    assert m['background']=={'scripts':['worker.js']} and 'key' not in m and not any('global' in x for x in m['commands'].values())
    assert int(g['strict_min_version'].split('.')[0])>=153 and all(m[k]==c[k] for k in('version','permissions','host_permissions','content_scripts'))
    assert f"'{id}'" in (G/'Source/bridge.py').read_text() and f'"allowed_extensions":["{id}"]' in (G/'Source/connect.swift').read_text()
    for f in(G/'Chrome').rglob('*'):
        if f.is_file() and f.name not in('manifest.json','messages.json'):assert (D/f.relative_to(G/'Chrome')).read_bytes()==f.read_bytes(),f
    for f in(D/'_locales').glob('*/messages.json'):assert not re.search('Chrom',f.read_text()),f;json.loads(f.read_text())
    # Firefox 的内容脚本里这两种写法会出错
    for n in('capture.js','quality.js','video.js'):
        s=(D/n).read_text();assert not re.search(r'searchParams\.(keys|values|entries)\(|\.arrayBuffer\(',s),n
print('PASS Firefox 扩展')
