# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""续传时忽略文件修改时间：默认拒绝修改时间变化；空标识时按长度续传且结果一致。"""
import json,os,subprocess,sys,tempfile,threading,time
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
code=Path(__file__).resolve().parents[1]/'Source'/'transfer.py'
body=bytes((i*17+3)%251 for i in range(251))*24000
state={'lm':'Mon, 01 Dec 2026 00:00:00 GMT'}
class H(BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(self,*a):pass
    def do_GET(self):
        a,b=map(int,self.headers['Range'][6:].split('-'))
        ifr=self.headers.get('If-Range')
        if ifr is not None and ifr!=state['lm']:a,b,st=0,len(body)-1,200
        else:st=206
        self.send_response(st);self.send_header('Last-Modified',state['lm']);self.send_header('Content-Length',str(b-a+1))
        if st==206:self.send_header('Content-Range',f'bytes {a}-{b}/{len(body)}')
        self.end_headers()
        try:
            for i in range(a,b+1,65536):self.wfile.write(body[i:min(i+65536,b+1)]);time.sleep(.12)
        except OSError:self.close_connection=True
s=ThreadingHTTPServer(('127.0.0.1',0),H);s.handle_error=lambda *a:None
threading.Thread(target=s.serve_forever,daemon=True).start()
url=f'http://127.0.0.1:{s.server_port}/f.bin'
def run(tag,kill=None):
    cfg=dict(url=url,size=len(body),count=4,tag=tag,validator='Last-Modified',timeout=6,retries=1)
    p=subprocess.Popen([sys.executable,'-I',str(code)],stdin=subprocess.PIPE,stderr=subprocess.DEVNULL)
    p.stdin.write(json.dumps(cfg).encode());p.stdin.close()
    if kill:time.sleep(kill);p.kill();p.wait();return None
    return p.wait(timeout=60)
def done():return sum(b-a for a,b,c in json.loads(Path('ranges.json').read_text())['ranges'])
ok=True
with tempfile.TemporaryDirectory() as d:
    os.chdir(d)
    run(state['lm'],kill=1.4);kept=done()
    state['lm']='Tue, 02 Dec 2026 00:00:00 GMT'
    rc=run('Mon, 01 Dec 2026 00:00:00 GMT')
    r1=rc==12 and kept>0;ok&=r1;print('PASS' if r1 else 'FAIL','默认：修改时间变化后拒绝续传',f'中断前 {kept}，rc={rc}')
    for f in ('payload','ranges.json'):Path(f).unlink(missing_ok=True)
    run('',kill=1.4);kept=done()
    state['lm']='Wed, 03 Dec 2026 00:00:00 GMT'
    rc=run('')
    r2=rc==0 and kept>0 and Path('payload').read_bytes()==body;ok&=r2;print('PASS' if r2 else 'FAIL','忽略修改时间：按长度续传且逐字节一致',f'中断前 {kept}，rc={rc}')
s.shutdown();sys.exit(0 if ok else 1)
