# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""由 Chrome 目录生成 Firefox 扩展，只改清单和文字里的浏览器名称，其余代码两边共用。
  python3 Firefox/make.py 目标文件夹"""
import json,re,shutil,sys
from pathlib import Path
G=Path(__file__).resolve().parents[1];D=Path(sys.argv[1])
if D.exists():shutil.rmtree(D)
shutil.copytree(G/'Chrome',D,ignore=shutil.ignore_patterns('.DS_Store'))
f=D/'manifest.json';m=json.loads(f.read_text())
# key 是⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ Chrome 固定编号用的；Firefox 的后台是普通脚本，快捷键没有全局选项
m.pop('key');m['background']={'scripts':['worker.js']}
for c in m['commands'].values():c.pop('global',None)
# 153 起⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠才能核对消息来自哪个文档，“边播边存”依赖它
m['browser_specific_settings']={'gecko':{'id':'download-manager@lts','strict_min_version':'153.0','data_collection_permissions':{'required':['none']}}}
f.write_text(json.dumps(m,ensure_ascii=False,indent=2)+'\n')
for f in (D/'_locales').glob('*/messages.json'):f.write_text(re.sub(r'\bChrom[^\W\d_]*','Firefox',f.read_text()))
