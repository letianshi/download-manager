# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Run the native host in a temporary profile with a simulated Download Manager recipient."""
from pathlib import Path
import subprocess,tempfile,struct,json,sys
src=(Path(__file__).resolve().parents[1]/'Source/bridge.py').read_text()
with tempfile.TemporaryDirectory() as d:
 root=Path(d)
 stub=root/'host.py'
 stub.write_text(src.replace("Path.home()/'Library/Application Support/FluxLocal'",repr(root.as_posix()).join(['Path(',')'])).replace("subprocess.run(['/usr/bin/open',str(app)],check=True,timeout=6)","pass").replace(" tmp.rename(path)"," tmp.rename(path)\n (root/'last').write_bytes(path.read_bytes());path.unlink();reply.write_text(obj['action'])"))
 def send(host='files.ok.test',ext='zip',action='cancel',**options):
  data=json.dumps(dict(url='https://'+host+'/demo.'+ext,name=options.pop('name','demo.'+ext),action=action,**options)).encode()
  out=subprocess.check_output([sys.executable,str(stub)],input=struct.pack('<I',len(data))+data,timeout=4)
  if options.get('video') and options.get('force'):
   first=4+struct.unpack('<I',out[:4])[0]
   assert json.loads(out[4:first])['status']=='accepted'
   out=out[first:]
  assert len(out)-4==struct.unpack('<I',out[:4])[0]
  assert not list((root/'Inbox').glob('*'))
  return json.loads(out[4:])['status']
 assert send(ext='mp4',force=True,video=True)=='complete'
 assert send()=='complete' and send(ext='abc')=='failed'
 (root/'settings.json').write_text(json.dumps(dict(skipped='*.skip.test',browserSites='login.test,auth.test',extensions='*.abc; zip')))
 for host in ['login.test','a.login.test','auth.test']:assert send(host)=='complete'
 assert send('s.skip.test')=='failed'
 assert send('notlogin.test','abc')=='complete'
 assert send(ext='mp4')=='failed'
 assert send(ext='mp4',force=True)=='complete'
 assert send(host='cdn.test',hosts=['a.login.test'],force=True)=='complete'
 assert send(host='cdn.test',hosts=['skip.test'])=='failed'
 assert send(host='cdn.test',hosts=['notskip.test'])=='complete'
 # 网页标题在表情符号中间被截断：半个符号要去掉，否则应用读不了
 assert send(name='标题\ud83d.zip')=='complete';d=(root/'last').read_bytes();assert b'\\ud83d' not in d and json.loads(d)['name']=='标题.zip',d
 for action in ('cancel','later','pause'):assert send(action=action)=='complete'
 assert send(action='browser')=='failed'
 print('PASS native defaults, custom extension, domain boundaries, cancel, later, pause, browser')

scope={'re':__import__('re')}
exec(src[src.index('def media_failure'):src.index('def media_levels')],scope)
for error,expected in [(b'Redirection detected; may require login','redirect'),(b'Sign in to confirm','login'),(b'HTTP Error 403','denied'),(b'HTTP Error 429','limited'),(b'timed out','timeout'),(b'other','unavailable')]:
 assert scope['media_failure'](error)==expected
print('PASS media failures mapped without revealing raw URLs')
