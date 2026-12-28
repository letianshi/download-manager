# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Offline remux test using short ffmpeg-generated test patterns only."""
from pathlib import Path
import os,shutil,sys,tempfile,subprocess,re
base=Path(__file__).resolve().parents[1]
app=base/'Flux.app'
src=(base/'Source/bridge.py').read_text()
exec(src[src.index('def join_ump'):src.index('def relay(')])
ff=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
with tempfile.TemporaryDirectory() as tmp:
 d=Path(tmp)
 def run(*args):
  subprocess.run([ff,'-loglevel','error','-nostdin',*args],cwd=d,check=True)
 run('-f','lavfi','-i','testsrc2=s=320x180:d=1','-c:v','libx264','-movflags','frag_keyframe+empty_moov','v.mp4')
 run('-f','lavfi','-i','sine=frequency=440:duration=1','-c:a','libopus','a.webm')
 v=(d/'v.mp4').read_bytes()
 a=(d/'a.webm').read_bytes()
 p=d/'test.part';p.write_bytes(v+a)
 for wrong in [dict(split=len(v),height=720,ms=1000),dict(split=len(v),height=180,ms=60000)]:
  try:join_ump(p,wrong)
  except ValueError:pass
  else:raise AssertionError('incorrect media metadata accepted')
 assert p.read_bytes()==v+a
 join_ump(p,dict(split=len(v),height=180,ms=1000))
 run('-xerror','-i',str(p),'-map','0:v:0','-map','0:a:0','-f','null','-')
 print('PASS local A/V join, duration and height validation')
 # Exerc⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ise exactly the framed byte interface used by Chrome, not just the muxer.
 import base64,os
 env=dict(Path=Path,app=app,subprocess=subprocess,os=os,re=re)
 exec(src[src.index('def join_ump'):src.index('def media_failure(')],env)
 target=d/'test.json'
 def deliver(where):
  messages=iter([dict(pos=0,data=base64.b64encode(v).decode()),dict(pos=len(v),data=base64.b64encode(a).decode()),dict(end=True,size=len(v)+len(a))])
  events=[]
  env.update(send=events.append,read_frame=messages.__next__)
  env['relay'](where,dict(ump=dict(split=len(v),height=180,ms=1000),size=-1))
  assert events==['read','next','next']
  assert where.with_suffix('.ready').is_file() and not where.with_suffix('.error').exists()
 deliver(target)
 run('-xerror','-i',str(target.with_suffix('.ready')),'-map','0:v:0','-map','0:a:0','-f','null','-')
 print('PASS two-track native transfer and publication')
