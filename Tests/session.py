# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Check ordered chunk delivery, corrupt frames and atomic publication."""
from pathlib import Path
from tempfile import TemporaryDirectory
import base64
source=(Path(__file__).resolve().parents[1]/'Source'/'bridge.py').read_text()
ns={}
exec(source[source.index('def relay('):source.index('def main(')],ns)
import os
ns['os']=os
import re
ns['re']=re
def part(pos,b):return {'pos':pos,'data':base64.b64encode(b).decode()}
def run(messages,size,expected,url='https://example.test/sample'):
 with TemporaryDirectory() as d:
  p=Path(d)/'fixture.json'
  events=[]
  ns.update(send=events.append,read_frame=iter(messages).__next__)
  ns['relay'](p,{'size':size,'url':url})
  assert events[0]=='read' and not p.with_suffix('.partial').exists()
  assert p.with_suffix('.error').exists()==(expected is None)
  if expected is not None:assert p.with_suffix('.ready').read_bytes()==expected
  else:assert not p.with_suffix('.ready').exists()
run([part(0,b'ab'),part(2,b'c'),dict(end=True,size=3)],3,b'abc')
run([part(0,b'ab'),part(1,b'c'),dict(end=True,size=3)],3,None)
run([part(0,b'a'),dict(end=True,size=1)],3,None)
run([dict(pos=0,data='!')],-1,None)
run([dict(end=True,size=0)],0,b'')
print('PASS native session content, overlap, short file, bad encoding, empty file')
import json
ns['json']=json
for previous,expected in [(b'abc',True),(b'abd',False)]:
 with TemporaryDirectory() as d:
  base=Path(d)
  (base/'Inbox').mkdir()
  p=base/'Inbox'/'test.json'
  directory=base/'test'
  directory.mkdir()
  (directory/'session.part').write_bytes(b'abc')
  (directory/'session.json').write_text('{}')
  frames=[{'boundary':base64.b64encode(previous).decode()},part(3,b'd'),dict(end=True,size=4)]
  ns.update(send=lambda *a,**kw:None,read_frame=iter(frames).__next__)
  ns['relay'](p,dict(profile='test',url='https://example.test/sample',size=4,_saved=dict(url='https://example.test/sample',offset=3,size=4,tag='Wed, 10 Jul 2024 11:00:00 GMT')))
  if expected:assert p.with_suffix('.ready').read_bytes()==b'abcd'
  else:
   assert p.with_suffix('.error').exists() and not p.with_suffix('.ready').exists()
   assert (directory/'session.part').read_bytes()==b'abc'
print('PASS resume seam check and reject mismatched prefix')
# Claude 第 18 轮：保活帧不写数据、可穿插在按序数据之间；未建立断点（非分段模式）时保活帧视为错误
import re
ns['re']=re
with TemporaryDirectory() as d:
 base=Path(d);(base/'Inbox').mkdir();p=base/'Inbox'/'test.json';(base/'test').mkdir()
 frames=[{'meta':{'size':4,'tag':'"v"'}},{'alive':True},part(0,b'ab'),{'alive':True},{'alive':True},part(2,b'cd'),dict(end=True,size=4)]
 sent=[];ns.update(send=lambda s,**kw:sent.append(s),read_frame=iter(frames).__next__)
 ns['relay'](p,dict(profile='test',url='https://example.test/sample',size=4))
 assert p.with_suffix('.ready').read_bytes()==b'abcd' and sent.count('next')==6,sent
run([{'alive':True},part(0,b'a'),dict(end=True,size=1)],1,None)
own='https://example.test/#flux-file-01234567-89ab-cdef-0123-456789abcdef'
run([{'alive':True},part(0,b'a'),{'alive':True},part(1,b'b'),dict(end=True,size=2)],2,b'ab',own)
run([{'alive':True},part(0,b'a'),dict(end=True,size=1)],2,None,own)
run([{'alive':True},part(0,b'a'),dict(end=True,size=1)],1,None,own+'/x')
print('PASS keepalive frames between ordered pieces')
