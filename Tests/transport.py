# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import subprocess,os,sys,tempfile,threading,json,time
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
code=Path(__file__).resolve().parents[1]/'Source'
payload=bytes(range(251))*96000
routes={'/robots.txt':'User-agent: *\nDisallow: /blocked/','/':'<a href="/sub/">next</a><a href="/a.pdf">pdf</a><a href="/blocked/1.pdf">x</a><a href="https://example.org/file.zip">z</a>','/sub/':'<a href="/">root</a><img src="../b.jpg"><a href="/a.pdf">dup</a>'}
class Handler(BaseHTTPRequestHandler):
 protocol_version='HTTP/1.1'
 def log_message(self,*a):pass
 def do_GET(self):
  if self.path in routes:
   data=routes[self.path].encode()
   self.send_response(200);self.send_header('Content-Type','text/html');self.send_header('Content-Length',str(len(data)));self.end_headers();self.wfile.write(data);return
  if self.path in ("/429","/503","/disconnect") and not seen:
   seen.append(time.monotonic())
   if self.path=="/disconnect":self.close_connection=True;return
   self.send_response(int(self.path[1:]));self.send_header("Retry-After","1");self.send_header("Content-Length","0");self.end_headers();return
  if self.path=="/403":self.send_error(403);return
  a,b=map(int,self.headers['Range'][6:].split('-'))
  if self.path=="/invalid":a+=1
  self.send_response(206);self.send_header('ETag','"test"');self.send_header('Content-Length',str(b-a+1));self.send_header('Content-Range',f'bytes {a}-{b}/{len(payload)}');self.end_headers()
  try:
   for i in range(a,b+1,32768):
    self.wfile.write(payload[i:min(i+32768,b+1)]);time.sleep(.009 if a==0 else .001)
  except OSError:self.close_connection=True
server=ThreadingHTTPServer(('127.0.0.1',0),Handler)
threading.Thread(target=server.serve_forever,daemon=True).start()
url='http://127.0.0.1:%d/'%server.server_port
cfg=dict(url=url+'file',size=len(payload),count=4,tag='"test"',validator='ETag',timeout=6,retries=2)
def execute(name,cfg,pause=False):
 p=subprocess.Popen([sys.executable,code/(name+'.py')],stdin=subprocess.PIPE,stdout=subprocess.PIPE)
 p.stdin.write(json.dumps(cfg).encode());p.stdin.close()
 if pause:time.sleep(.26);p.terminate()
 result=p.stdout.read()
 assert p.wait()==0 or pause
 return result
with tempfile.TemporaryDirectory() as d:
 os.chdir(d)
 execute('transfer',cfg,True)
 first=json.loads(Path('ranges.json').read_text())
 print('pause',sum(b-a for a,b,c in first['ranges']))
 execute('transfer',cfg)
 assert Path('payload').read_bytes()==payload
 print('resume ok')
 Path('ranges.json').unlink();execute('transfer',cfg)
 state=json.loads(Path('ranges.json').read_text())
 print('split count',state['splits'])
 assert state['splits']>3 and Path('payload').read_bytes()==payload
 result=json.loads(execute('grabber',dict(start=url,types='pdf jpg zip',depth=2,pages=10,exclude='')))
 assert result['links']==[url+'a.pdf',url+'b.jpg','https://example.org/file.zip'] and result['pages']==2,result
 print('site ok',result)
 def run(route,expected=0,**opts):
  global seen
  seen=[]
  Path("ranges.json").unlink(missing_ok=True)
  now=time.monotonic()
  rc=subprocess.run([sys.executable,code/'transfer.py'],input=json.dumps(dict(cfg,url=url+route,count=1,**opts)).encode(),timeout=30).returncode
  duration=time.monotonic()-now
  assert rc==expected,(route,rc)
  if not rc:assert Path('payload').read_bytes()==payload
  print(route,rc,round(duration,2),'s')
  return duration
 for name in ('429','503','disconnect'):
  assert run(name)>=1 and json.loads(Path('ranges.json').read_text())['retries']==1
 run('403',11)
 run('invalid',12)
 cfg['rate']=8
 start=time.monotonic()
 execute('transfer',cfg)
 elapsed=time.monotonic()-start
 assert elapsed>=len(payload)/8388608 and Path('payload').read_bytes()==payload
 print('shared limit',len(payload),elapsed)
 state=json.loads(Path('ranges.json').read_text())
 state['ranges']=[[0,1,1],[0,len(payload),len(payload)]]
 Path('ranges.json').write_text(json.dumps(state))
 Path('payload').write_bytes(bytes(len(payload)))
 cfg['rate']=0
 execute('transfer',cfg)
 assert Path('payload').read_bytes()==payload
 print('invalid checkpoint recovered')
