# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 无障碍：图标按钮、无标题的输入框和菜单都要有名称；可点击的行要能用旁白按下；说明文档里的按键要真的存在
import re
from pathlib import Path
R=Path(__file__).resolve().parents[1];bad=[]
clean=lambda s:re.sub('[\u200b-\u200f\u2060-\u2064]','',s)
src={f.stem:clean(f.read_text()) for f in (R/'Source').glob('*.swift') if f.stem!='icons'}
for f,s in src.items():
    for n,l in enumerate(s.split('\n'),1):
        l=re.sub(r'(^|\s)//.*','',l)
        # 只有图片的按钮和菜单
        for m in re.finditer(r'label:\{Image\([^\n]*?\}',l):
            if 'accessibilityLabel' not in l[m.start():m.end()+160]:bad.append(f'{f}.swift:{n} 图标没有名称')
        for m in re.finditer(r'(?:TextField|SecureField|Picker|DatePicker|Toggle)\("",',l):
            if 'accessibilityLabel' not in l[m.start():]:bad.append(f'{f}.swift:{n} 输入框没有名称')
        if 'Menu("")' in l:bad.append(f'{f}.swift:{n} 菜单没有名称')
        if re.search(r'Button\("[↑↓×+✕]"\)',l) and 'accessibilityLabel' not in l:bad.append(f'{f}.swift:{n} 符号按钮没有名称')
m=src['main'];a=src['access']
for k in('RowVoice(','ListKeys(','LanguageButton()','FriendPage(','TextSizePicker('):
    if k not in m+src['daily']+src['menus']:bad.append('没有用上 '+k)
for k in('.upArrow','.downArrow','.pageUp','.pageDown','.home','.end','.return','.space'):
    if k not in a:bad.append('缺少按键 '+k)
for k in 'nfa+-':
    if f'.keyboardShortcut("{k}")' not in m:bad.append('缺少快捷键 ⌘'+k)
if 'homepage.absoluteString' not in a:bad.append('告诉朋友缺少下载地址')
# 对比度：文字与底色在“增强对比度”下至少 7:1
def lum(c):
    v=[x/12.92 if x<=.03928 else ((x+.055)/1.055)**2.4 for x in c];return .2126*v[0]+.7152*v[1]+.0722*v[2]
p=re.search(r'static let picked=pair\((.*)\)\n',src['theme'])[1];c=[tuple(map(float,x)) for x in re.findall(r'red:([\d.]+),green:([\d.]+),blue:([\d.]+)',p)]
assert len(c)==4,p
for x,t in zip(c,((0,0,0),(1,1,1),(0,0,0),(1,1,1))):
    r=(max(lum(x),lum(t))+.05)/(min(lum(x),lum(t))+.05)
    if r<(7 if x in c[2:] and t==(0,0,0) else 4.5):bad.append(f'对比度不足 {x} {r:.1f}')
v=clean((R/'Chrome/video.js').read_text())
for k in("setAttribute('role','status')","live.textContent=","'aria-label'"):
    if k not in v:bad.append('扩展缺少 '+k)
assert not bad,'\n'.join(bad)
print('PASS 无障碍')
