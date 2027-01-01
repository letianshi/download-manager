# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""应用里的任务在等网络、电源、限额等的时候，浏览器那边也要一直等到下完；提前恢复的话会下载两份。"""
import json,re,struct,subprocess,sys,tempfile,threading,time
from pathlib import Path
S=Path(__file__).resolve().parents[1]/'Source';src=(S/'bridge.py').read_text()
notes=re.findall(r'(?:waitNote|quotaHead|meterNote|tunnelNote|powerNote|diskNote|driveNote|rushNote|liveNote)="([^"]+)"',''.join((S/(n+'.swift')).read_text() for n in('automation','gate','holds','live')));assert len(notes)==9,notes
end={}
def held(i,note,last):
    with tempfile.TemporaryDirectory() as d:
        root=Path(d);stub=root/'host.py';items=root/'items.json'
        t=src.replace("Path.home()/'Library/Application Support/FluxLocal'",f'Path({root.as_posix()!r})').replace("subprocess.run(['/usr/bin/open',str(app)],check=True,timeout=6)","pass");a=" tmp.rename(path)";assert t.count(a)==1
        stub.write_text(t.replace(a,a+f"\n path.unlink();(root/'items.json').write_text(json.dumps([dict(id=ident,state={note!r})]));(root/'id').write_text(ident)"))
        b=json.dumps(dict(url='https://files.ok.test/demo.zip',name='demo.zip')).encode();p=subprocess.Popen([sys.executable,str(stub)],stdin=subprocess.PIPE,stdout=subprocess.PIPE);p.stdin.write(struct.pack('<I',len(b))+b);p.stdin.flush()
        time.sleep(2.2);early=p.poll() is not None
        if not early:items.write_text(json.dumps([dict(id=(root/'id').read_text(),**last)]))
        out=p.stdout.read();p.stdin.close();p.wait(8);end[i]=(note,early,json.loads(out[4:])['status'])
T=[threading.Thread(target=held,args=(i,n,dict(state='已完成',file='x'))) for i,n in enumerate(notes)]+[threading.Thread(target=held,args=(99,notes[0],dict(state='服务器返回了网页而不是文件，链接可能已过期或需要登录')))]
[t.start() for t in T];[t.join() for t in T];last=end.pop(99)
assert all(e[1:]==(False,'complete') for e in end.values()),end
assert last[1:]==(False,'failed'),last
print('PASS 等待期间浏览器不会提前恢复；真的失败时交还给浏览器')
