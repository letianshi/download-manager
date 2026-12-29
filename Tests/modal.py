# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 弹出窗口不能在 DispatchQueue.main 的任务里等用户操作，否则触控板滚动和界面更新都会停住，见 Source/legal.swift 的 present
import re
from pathlib import Path
R=Path(__file__).resolve().parents[1]/'Source';bad=[]
for f in sorted(R.glob('*.swift')):
    s=f.read_text()
    for m in re.finditer(r'DispatchQueue\.main\.async(?:After\([^{]*\))?\s*\{|Task\s*\{\s*@MainActor|MainActor\.run\s*\{',s):
        i=s.index('{',m.start());n=0
        for j in range(i,len(s)):
            n+=(s[j]=='{')-(s[j]=='}')
            if n==0:break
        w=re.search(r'runModal\(|\btell\(|\bask\(|chooseDir\(|finishQueue\(|beginSheetModal',s[i:j])
        if w:bad.append(f'{f.name}:{s.count(chr(10),0,m.start())+1} {w[0]}')
assert not bad,bad
print('PASS 弹出窗口不占用主队列')
