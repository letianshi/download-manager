# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""边下边看：播放器要哪里就先下哪里，反复跳转、中途停下再接着下以后，文件仍然一个字节不差。只用本机服务器。"""
import json,os,random,subprocess,sys,tempfile,threading,time
from concurrent.futures import ThreadPoolExecutor
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
code=Path(__file__).resolve().parents[1]/'Source/transfer.py'
random.seed(7);data=random.randbytes((48<<20)+777);SPEED=2<<20
class H(BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(*a):pass
    def do_GET(s):
        a,b=map(int,s.headers['Range'][6:].split('-'));s.send_response(206);s.send_header('ETag','"t"');s.send_header('Content-Length',str(b-a+1));s.send_header('Content-Range',f'bytes {a}-{b}/{len(data)}');s.end_headers()
        try:
            t=time.monotonic();n=0
            for i in range(a,b+1,65536):
                s.wfile.write(data[i:min(i+65536,b+1)]);n+=65536;w=n/s.server.speed-(time.monotonic()-t)
                if w>0:time.sleep(w)
        except OSError:s.close_connection=True
def serve(speed):
    v=ThreadingHTTPServer(('127.0.0.1',0),H);v.speed=speed;v.daemon_threads=True;threading.Thread(target=v.serve_forever,daemon=True).start();return v
def start(d,v,count=4):
    p=subprocess.Popen([sys.executable,'-B',code],stdin=subprocess.PIPE,cwd=d)
    p.stdin.write(json.dumps(dict(url=f'http://127.0.0.1:{v.server_port}/f',size=len(data),count=count,tag='"t"',validator='ETag',timeout=8,retries=2)).encode());p.stdin.close();return p
def ready(d,at):
    try:r=json.loads((d/'ranges.json').read_text())['ranges']
    except (OSError,ValueError):return 0
    p=at
    for a,b,c in sorted(r):
        if c<=p:continue
        if a>p or b<=p:break
        p=b
        if b<c:break
    return p-at
def wait(d,at,n,limit):
    t=time.monotonic()
    while time.monotonic()-t<limit:
        if ready(d,at)>=n:return time.monotonic()-t
        time.sleep(.05)
    return limit
def first(t):
    # 要的地方离哪个连接都远。不提前要的话，要等前面十几 MB 下完才轮到
    d=Path(t)/'a';d.mkdir();v=serve(SPEED);p=start(d,v);time.sleep(1.2);at=len(data)-87002
    (d/'want').write_text(str(at));k=wait(d,at,87002,9);assert k<3.5,('等得太久',k)
    at=22<<20;(d/'want').write_text(str(at));k2=wait(d,at,300000,9);assert k2<3.5,('第二次跳转等得太久',k2)
    # 接着往下看不能断：位置跟着播放走
    for i in range(6):(d/'want').write_text(str(at+i*(1<<20)));assert wait(d,at+i*(1<<20),1<<20,6)<4.5,i
    p.terminate();p.wait();(d/'want').unlink();v.speed=200<<20;assert start(d,v).wait(40)==0;assert (d/'payload').read_bytes()==data
    return f'跳转后 {k:.1f} 秒和 {k2:.1f} 秒可以播放'
def storm(t):
    d=Path(t)/'b';d.mkdir();v=serve(6<<20);r=random.Random(3);p=start(d,v,6)
    for i in range(14):
        time.sleep(.25);(d/'want').write_text(str(r.randrange(len(data))) if i%5 else r.choice(['','x','-3',str(len(data)+9)]))
        if i in(5,9):p.terminate();p.wait();s=json.loads((d/'ranges.json').read_text());p=start(d,v,6)
        s=None
        try:s=json.loads((d/'ranges.json').read_text())
        except (OSError,ValueError):pass
        if s:
            q=sorted(s['ranges']);assert q[0][0]==0 and q[-1][2]==len(data) and all(a<=b<=c for a,b,c in q) and all(x[2]==y[0] for x,y in zip(q,q[1:])),q
    v.speed=200<<20;assert p.wait(40)==0 and (d/'payload').read_bytes()==data;return '反复跳转、重启后内容一致'
with tempfile.TemporaryDirectory() as t,ThreadPoolExecutor() as x:
    for j in [x.submit(first,t),x.submit(storm,t)]:print(j.result())
print('PASS 边下边看')
