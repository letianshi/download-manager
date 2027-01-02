#!/usr/bin/env python3
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import fcntl,select,hashlib,re,urllib.parse,json,sys,struct,uuid,time,subprocess,os
from pathlib import Path
os.umask(0o077)
root=Path.home()/'Library/Application Support/FluxLocal'
revision='6c7473fb00aff6741f8c'
# 随应用一起⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠打包：DownloadManager.app/Contents/Resources/bridge.py
app=Path(__file__).resolve().parents[2]
pointer=Path(__file__).with_name('app-path')
if pointer.exists():app=Path(pointer.read_text())
def send(status,**extra):
 b=json.dumps(dict(status=status,**extra)).encode()
 sys.stdout.buffer.write(struct.pack('<I',len(b))+b)
 sys.stdout.buffer.flush()
def read_frame():
 import select
 if not select.select([sys.stdin.buffer],[],[],60)[0]:raise TimeoutError()
 length=struct.unpack('<I',sys.stdin.buffer.read(4))[0]
 if length>600000:raise ValueError()
 return json.loads(sys.stdin.buffer.read(length))
def saved_jobs(profile):
 if not re.fullmatch(r'[a-f0-9-]{36}',profile):return
 # 刚安装、还⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有任何任务时没有这个文件
 if not (root/'items.json').exists():return
 for row in json.loads((root/'items.json').read_text()):
  ident=row.get('id','')
  if not re.fullmatch('[A-F0-9-]{36}',ident) or row.get('file') or not row.get('browser') or row.get('state')=='等待中 · 确认':continue
  d=root/ident
  try:
   cp=json.loads((d/'session.json').read_text())
   if cp['profile']!=profile or cp['url']!=row['url'] or not 0<cp['offset']<=cp['size']:continue
   if (d/'session.part').stat().st_size<cp['offset']:continue
  except (KeyError,ValueError,OSError,TypeError):continue
  yield ident,cp,row
def claim(ident):
 lock=(root/'Inbox'/(ident+'.lock')).open('a')
 fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
 return lock
def join_ump(path,info):
 import tempfile,shutil
 split,ms,height=(info[k] for k in ('split','ms','height'))
 if not all(type(x)==int and x>0 for x in (split,ms,height)) or not split<path.stat().st_size<=768*1024**2:raise ValueError()
 with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
  d=Path(tmp)
  with path.open('rb') as src:
   for name,limit in [('video',split),('audio',path.stat().st_size-split)]:
    with (d/name).open('wb') as dst:
     while limit:
      chunk=src.read(min(1048576,limit))
      if not chunk:raise ValueError()
      dst.write(chunk);limit-=len(chunk)
  cmd=[str(app/'Contents/MacOS/ffmpeg'),'-nostdin','-hide_banner','-xerror']
  for name in ('video','audio'):
   with (d/name).open('rb') as f:head=f.read(65536)
   if head[4:8]!=b'ftyp' and head[:4]!=bytes.fromhex('1a45dfa3'):raise ValueError()
   if any(marker in head for marker in (b'pssh',b'encv',b'enca')):raise ValueError()
   cmd+=['-protocol_whitelist','file','-format_whitelist','mov,matroska,webm','-i',name]
  cmd+=['-map','0:v:0','-map','1:a:0','-map_metadata','-1','-c:v','copy','-c:a','aac','-movflags','+faststart','out.mp4']
  subprocess.run(cmd,cwd=d,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True,timeout=600)
  check=subprocess.run([cmd[0],'-hide_banner','-nostdin','-i','out.mp4'],cwd=d,capture_output=True,timeout=15)
  text=check.stderr.decode(errors='replace')
  length=re.search(r'Duration: (\d+):(\d+):([\d.]+)',text)
  if not length or not re.search(r'Video: .*?\b\d+x'+str(height)+r'\b',text) or 'Audio: aac' not in text:raise ValueError()
  h,m,s=map(float,length.groups())
  if abs((3600*h+60*m+s)*1000-ms)>350:raise ValueError()
  (d/'out.mp4').replace(path)

def mp4_boxes(f,start,end):
 while start+8<=end:
  f.seek(start);head=f.read(16)
  if len(head)<8:return
  size,kind=struct.unpack('>I4s',head[:8])
  if size==1:
   if len(head)<16:return
   size=struct.unpack('>Q',head[8:])[0]
  elif size==0:size=end-start
  if size<8 or start+size>end or not re.fullmatch(rb'[ -~]{4}',kind):return
  yield kind,start,size
  start+=size
def mp4_find(f,start,end,*names):
 for kind,pos,size in mp4_boxes(f,start,end):
  if kind==names[0]:
   if len(names)==1:yield pos,size
   else:yield from mp4_find(f,pos+8,pos+size,*names[1:])
def mp4_parts(f,start,end):
 """依次给出初始化段和媒体分段：('init',位置,长度,None) 或 ('media',位置,长度,秒)"""
 scale={};ftyp=None;moof=None;seconds=0
 for kind,pos,size in mp4_boxes(f,start,end):
  if kind==b'ftyp':ftyp=(pos,size)
  elif kind==b'moov':
   f.seek(pos);body=f.read(size)
   if any(x in body for x in (b'pssh',b'encv',b'enca')):raise ValueError('protected')
   scale={}
   for p,n in mp4_find(f,pos+8,pos+size,b'trak'):
    tk=next(mp4_find(f,p+8,p+n,b'tkhd'));md=next(mp4_find(f,p+8,p+n,b'mdia',b'mdhd'))
    f.seek(tk[0]+8);b=f.read(24);ident=struct.unpack('>I',b[20:24] if b[0] else b[12:16])[0]
    f.seek(md[0]+8);b=f.read(24);scale[ident]=struct.unpack('>I',b[20:24] if b[0] else b[12:16])[0]
   first=ftyp[0] if ftyp and ftyp[0]+ftyp[1]==pos else pos
   yield 'init',first,pos+size-first,None
   ftyp=None
  elif kind==b'moof':
   moof=pos;seconds=0
   for p,n in mp4_find(f,pos+8,pos+size,b'traf'):
    hd=next(mp4_find(f,p+8,p+n,b'tfhd'));dt=next(mp4_find(f,p+8,p+n,b'tfdt'),None)
    if not dt:raise ValueError('no time')
    f.seek(hd[0]+12);ident=struct.unpack('>I',f.read(4))[0]
    f.seek(dt[0]+8);b=f.read(12);seconds=(struct.unpack('>Q',b[4:12])[0] if b[0] else struct.unpack('>I',b[4:8])[0])/(scale.get(ident) or 1)
    break
  elif kind==b'mdat' and moof is not None:
   yield 'media',moof,pos+size-moof,seconds
   moof=None
def webm_parts(f,start,end):
 def vint(p,keep):
  f.seek(p);b=f.read(1)
  if not b or not b[0]:raise ValueError()
  n=9-b[0].bit_length();raw=b+f.read(n-1);v=int.from_bytes(raw,'big')
  if keep:return v,n
  v&=(1<<7*n)-1
  return (None if v==(1<<7*n)-1 else v),n
 scale=1000000;head=None;cluster=None
 p=start
 while p<end:
  try:ident,a=vint(p,True);size,b=vint(p+a,False)
  except (ValueError,IndexError):break
  body=p+a+b
  if ident in(0x1A45DFA3,0x1F43B675):
   if cluster:yield 'media',cluster[0],p-cluster[0],cluster[1]
   cluster=None
   if ident==0x1A45DFA3:head=p
   else:
    if head is not None:yield 'init',head,p-head,None;head=None
    cluster=[p,0]
    p=body;continue
  elif ident==0x18538067 or ident==0x1549A966:
   p=body;continue
  elif ident==0x2AD7B1 or ident==0xE7:
   f.seek(body);v=int.from_bytes(f.read(size),'big')
   if ident==0xE7 and cluster:cluster[1]=v*scale/1e9
   elif ident==0x2AD7B1:scale=v
  if size is None or body+size>end:
   if cluster:cluster=None
   break
  p=body+size
 if cluster and p<=end:yield 'media',cluster[0],p-cluster[0],cluster[1]
def capture_runs(f,start,track):
 """把一条轨道整理成按时间排列的若干连续段，每段内画质相同。重复写入的时间以后写入的为准。"""
 import hashlib
 mime=track['mime'].lower();size=track['size'];marks=[m for m in track['marks'] if type(m)==dict]
 if not re.match(r'(video|audio)/(mp4|webm)\b',mime):
  return [dict(t=(marks[0]['offset'] if marks else 0),offset=0,spans=[(start,size)],init=None)]
 walk=webm_parts if '/webm' in mime else mp4_parts
 cuts=sorted({0,size,*[m['at'] for m in marks if type(m.get('at'))==int and 0<=m['at']<=size]})
 rows=[];init=None;digest=None
 for a,b in zip(cuts,cuts[1:]):
  offset=0
  for m in marks:
   if m['at']<=a and isinstance(m.get('offset'),(int,float)):offset=m['offset']
  for kind,pos,n,t in walk(f,start+a,start+b):
   if kind=='init':
    f.seek(pos);init=(pos,n);digest=hashlib.sha256(f.read(n)).digest()
   elif init:rows.append(dict(t=t+offset,offset=offset,span=(pos,n),init=init,key=(digest,round(offset,3)),order=len(rows)))
 if not rows:raise ValueError('no media')
 rows.sort(key=lambda r:(r['t'],r['order']))
 kept=[]
 for r in rows:
  if kept and r['t']-kept[-1]['t']<0.02:
   if r['order']>kept[-1]['order']:kept[-1]=r
  else:kept.append(r)
 runs=[]
 for r in kept:
  if runs and runs[-1]['key']==r['key']:runs[-1]['spans'].append(r['span'])
  else:runs.append(dict(t=r['t'],offset=r['offset'],spans=[r['init'],r['span']],key=r['key']))
 return runs
def join_capture(path,info,stopped=lambda:False,held=lambda:False,progress=lambda n:None):
 import tempfile
 ms,tracks=info['ms'],info['tracks']
 if type(ms)!=int or ms<=0 or not 0<len(tracks)<=4 or any(type(t['size'])!=int or t['size']<=0 for t in tracks) or sum(t['size'] for t in tracks)!=path.stat().st_size or path.stat().st_size>2*1024**3:raise ValueError()
 ff=str(app/'Contents/MacOS/ffmpeg')
 def probe(name,cwd):
  text=subprocess.run([ff,'-hide_banner','-nostdin','-protocol_whitelist','file','-i',name],cwd=cwd,capture_output=True,timeout=60).stderr.decode(errors='replace')
  v=re.search(r'Video: .*?\b(\d{2,5})x(\d{2,5})\b',text);d=re.search(r'Duration: (\d+):(\d+):([\d.]+)',text)
  return (int(v[1]),int(v[2])) if v else None,'Audio: ' in text,(int(d[1])*3600+int(d[2])*60+float(d[3])) if d else 0
 with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
  d=Path(tmp);start=0;files=[]
  with path.open('rb') as f:
   for i,t in enumerate(tracks):
    group=[]
    for j,run in enumerate(capture_runs(f,start,t)):
     length=sum(n for _,n in run['spans'])
     name=f'{i}-{j}'
     with (d/name).open('wb') as out:
      for pos,n in run['spans']:
       f.seek(pos)
       while n:
        chunk=f.read(min(1048576,n))
        if not chunk:raise ValueError()
        out.write(chunk);n-=len(chunk)
     size,audio,_=probe(name,d)
     group.append(dict(name=name,t=run['t'],offset=run['offset'],size=size,audio=audio,length=length))
    files.append(group);start+=t['size']
  path.unlink()  # 已拆成各段，先释放空间；失败时由调用方清理
  video=next((g for g in files if g[0]['size']),None)
  audio=next((g for g in files if g is not video and g[0]['audio']),None) or (video if video and video[0]['audio'] else None)
  if not video or any(not x['size'] for x in video):raise ValueError('no video')
  cmd=[ff,'-nostdin','-hide_banner','-loglevel','error','-copyts']
  used=[]
  def feed(group):
   for x in group:
    if x not in used:
     used.append(x)
     cmd.extend(['-protocol_whitelist','file','-format_whitelist','mov,matroska,webm,mp3,aac','-itsoffset',repr(float(x['offset'])),'-i',x['name']])
   return [used.index(x) for x in group]
  vi=feed(video);ai=feed(audio) if audio else []
  graph=[]
  def chain(ids,group,kind):
   labels=[]
   w,h=max((x['size'] for x in group if x['size']),key=lambda s:s[0]*s[1],default=(0,0))
   for n,i in enumerate(ids):
    a=group[n]['t'];b=group[n+1]['t'] if n+1<len(ids) else ms/1000+60
    if kind=='v':graph.append(f'[{i}:v:0]trim=start={a}:end={b},setpts=PTS-{a}/TB,scale={w}:{h}:force_original_aspect_ratio=decrease,pad={w}:{h}:(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p[v{n}]')
    else:graph.append(f'[{i}:a:0]atrim=start={a}:end={b},asetpts=PTS-{a}/TB,aresample=48000,aformat=channel_layouts=stereo[a{n}]')
    labels.append(f'[{kind}{n}]')
   graph.append(''.join(labels)+f'concat=n={len(ids)}:v={int(kind=="v")}:a={int(kind=="a")}[{kind}]')
  # 画质一致时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不重新编码；中途换过画质才统一到最高画质
  # 只有音频换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠过档时，画面仍原样保存
  if len(ai)>1:chain(ai,audio,'a')
  sound_map=['-map','[a]' if len(ai)>1 else f'{ai[0]}:a:0'] if ai else []
  if len(vi)>1:
   chain(vi,video,'v')
   # 用芯片的硬⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件编码，避免长时间占满 CPU；码率按各段中最高的一段计，避免文件膨胀
   ends=[x['t'] for x in video[1:]]+[ms/1000]
   rate=max(200000,int(1.1*max(x['length']*8/max(1,e-x['t']) for x,e in zip(video,ends))))
   cmd+=['-filter_complex',';'.join(graph),'-map','[v]',*sound_map,'-c:v','hevc_videotoolbox','-b:v',str(rate),'-tag:v','hvc1']
  else:
   if graph:cmd+=['-filter_complex',';'.join(graph)]
   cmd+=['-map',f'{vi[0]}:v:0',*sound_map,'-c:v','copy']
  cmd+=['-c:a','aac','-map_metadata','-1','-avoid_negative_ts','make_zero','-movflags','+faststart','-f','mp4','out.mp4']
  # 合并期间报⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠告进度；在 Download Manager 里暂停时冻结编码，移除任务时立即结束
  def encode(cmd):
   import signal
   log=d/'progress';log.unlink(missing_ok=True);frozen=False
   p=subprocess.Popen([cmd[0],'-progress','progress',*cmd[1:]],cwd=d,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
   try:
    while True:
     if stopped():raise InterruptedError()
     if held()!=frozen:
      frozen=not frozen;p.send_signal(signal.SIGSTOP if frozen else signal.SIGCONT)
     try:
      with log.open('rb') as f:f.seek(max(0,log.stat().st_size-2000));at=re.findall(rb'out_time_us=(\d+)',f.read())
      if at:progress(min(99,int(at[-1])//(ms*10)))
     except OSError:pass
     try:return p.wait(.3)
     except subprocess.TimeoutExpired:pass
   finally:
    if p.poll() is None:p.kill();p.wait()
  if len(vi)>1:
   # 先用硬件解⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠码和编码；不支持时退回软件编码
   fast=[y for x in cmd for y in (('-hwaccel','videotoolbox',x) if x=='-protocol_whitelist' else (x,))]
   if encode(fast):
    n=cmd.index('hevc_videotoolbox');m=cmd.index('hvc1')
    cmd[n:m+1]=['h264_videotoolbox','-allow_sw','1','-b:v',str(rate)]
    if encode(cmd):raise ValueError('encode failed')
  elif encode(cmd):raise ValueError('encode failed')
  size,sound,seconds=probe('out.mp4',d)
  if not size or bool(ai)!=sound or abs(seconds*1000-ms)>max(1500,ms*0.01):raise ValueError('bad length')
  (d/'out.mp4').replace(path)

def relay(path,obj):
 import base64,time
 d=path.parent.parent/path.stem
 persistent=bool(obj.get('profile')) and not obj.get('single') and d.is_dir()
 partial=d/'session.part' if persistent else path.with_suffix('.partial')
 record=d/'session.json'
 checkpoint=None
 end=path.with_suffix('.ready')
 try:
  cp=obj.get('_saved')
  pos=cp['offset'] if cp else 0
  started=time.monotonic()
  initial=pos
  peak=0
  def stats(done=False):
   if not persistent:return
   try:
    info=dict(start=initial,offset=pos,peak=peak,seconds=round(time.monotonic()-started,3),finished=done,validator=('etag' if checkpoint['tag'].startswith('"') else 'date') if checkpoint else 'none')
    tmp=d/'metrics.tmp'
    tmp.write_text(json.dumps(info));tmp.replace(d/'metrics.json')
   except OSError:pass
  anon=cp.get('anon') is not False if cp else bool(obj.get('anon'))
  page=(cp or obj).get('page')
  if not isinstance(page,str) or not re.fullmatch(r'https?://[^/\s?#@]{1,280}/',page):page=None
  if cp:checkpoint=dict(size=cp['size'],tag=cp['tag'])
  else:send('read')
  def commit(f):
   if not persistent or not checkpoint:return
   f.flush();os.fsync(f.fileno())
   tmp=record.with_suffix('.next')
   tmp.write_text(json.dumps(dict(**checkpoint,anon=anon,offset=pos,profile=obj['profile'],url=obj['url'],**(dict(page=page) if page else {}))))
   tmp.replace(record)
  hold=path.with_suffix('.hold')
  def wait_resume():
   while hold.exists():
    if path.with_suffix('.reply').exists() or not path.with_suffix('.watch').exists():raise InterruptedError()
    if subprocess.run(['/usr/bin/pgrep','-x','DownloadManager'],stdout=subprocess.DEVNULL).returncode:raise InterruptedError()
    if select.select([sys.stdin.buffer],[],[],.3)[0]:raise EOFError()
  with partial.open('r+b' if cp else 'x+b') as f:
   if cp:
    f.truncate(pos);f.seek(pos)
    path.with_suffix('.total').write_text(str(cp['size']))
    wait_resume()
    send('reopen',anon=anon,url=cp['url'],offset=pos,**(dict(page=page) if page else {}),**checkpoint)
   compare=bool(cp and pos and not cp['tag'].startswith('"'))
   while True:
    msg=read_frame()
    if msg.get('error'):
     if persistent and record.exists() and msg.get('auth') and not anon:
      (d/'session.auth').touch()
     if persistent:
      (d/'response.status').write_text(str(int(msg.get('status',0))))
     raise ValueError('session request failed')
    if compare:
     old=base64.b64decode(msg['boundary'],validate=True)
     n=min(pos,65536)
     f.seek(pos-n)
     if len(old)!=n or old!=f.read(n):raise ValueError('changed boundary')
     f.seek(pos);compare=False
     send('next');continue
    if 'meta' in msg:
     meta=msg['meta']
     if pos or checkpoint or type(meta.get('size'))!=int or meta['size']<=0 or not re.fullmatch(r'(?:"[^"\r\n]*"|[A-Za-z]{3}, [0-9]{2} [A-Za-z]{3} [0-9]{4} [0-9]{2}:[0-9]{2}:[0-9]{2} GMT)',meta.get('tag','')):raise ValueError()
     checkpoint=dict(size=meta['size'],tag=meta['tag'])
     path.with_suffix('.total').write_text(str(meta['size']))
     send('next');continue
    if msg.get('end') is True:
     if checkpoint and pos!=checkpoint['size']:raise ValueError()
     if pos!=msg['size'] or (obj.get('size',-1)>0 and obj['size']!=pos):raise ValueError()
     f.flush();os.fsync(f.fileno());stats(True);break
    if msg.get('alive') is True and (checkpoint or re.fullmatch(r'https?://[^/?#]+/#flux-file-[0-9a-f-]{36}',obj.get('url',''))):
     pass  # 扩展仍在等待按序的下一段：不写数据，照常检查暂停和停止
    else:
     data=base64.b64decode(msg['data'],validate=True)
     if not data or msg['pos']!=pos:raise ValueError()
     f.write(data);pos+=len(data)
     peak=max(peak,int(msg.get('peak',1)))
     if pos==initial+len(data) or pos%1048576==0:stats()
     if checkpoint and (pos==len(data) or pos%1048576==0):commit(f)
    if path.with_suffix('.reply').exists():raise InterruptedError()
    if hold.exists():
     commit(f)
     wait_resume()
     if checkpoint:
      compare=bool(pos and not checkpoint['tag'].startswith(chr(34)))
      send('restart',offset=pos,**checkpoint);continue
    send('next')
  if obj.get('ump'):join_ump(partial,obj['ump'])
  if obj.get('capture'):
   merge=path.with_suffix('.merge')
   def progress(n):
    tmp=merge.with_suffix('.mergenext');tmp.write_text(f'{n} {pos}');tmp.replace(merge)
   progress(0)
   join_capture(partial,obj['capture'],lambda:path.with_suffix('.reply').exists() or not path.with_suffix('.watch').exists(),hold.exists,progress)
   merge.unlink(missing_ok=True)
  partial.replace(end)
  if persistent:record.unlink(missing_ok=True)
 except Exception:
  if not persistent or not record.exists():partial.unlink(missing_ok=True)
  path.with_suffix('.error').touch()
def media_failure(stderr):
 for pattern,status in [(rb'unsupported url|no suitable extractor','unsupported'),(rb'drm','protected'),(rb'tls fingerprint|ip address is blocked|unusual traffic|captcha','denied'),(rb'fresh cookies|authentication is required|cookies-from-browser|private|members only','login'),(rb'redirection detected','redirect'),(rb'sign in|login required|require login|confirm your age','login'),(rb'http error 403|forbidden','denied'),(rb'http error 429|too many requests','limited'),(rb'timed out','timeout')]:
  if re.search(pattern,stderr,re.I):return status
 return 'unavailable'
def media_levels(url):
 known=re.fullmatch(r'https://www\.(?:youtube\.com/watch\?v=[\w-]{11}|pornhub\.com/view_video\.php\?viewkey=[a-zA-Z0-9_-]{4,80})',url,re.ASCII)
 if not known:
  # 其他网站：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只接受公网 https 网页，且只用引擎里专门适配过的解析器
  u=urllib.parse.urlsplit(url);h=u.hostname or ''
  if u.scheme!='https' or u.username or u.password or u.port or len(url)>2000 or not re.fullmatch(r'(?:[a-z0-9-]+\.)+[a-z][a-z0-9-]*[a-z0-9]',h) or h.endswith(('.local','.localhost','.internal','.lan','.home.arpa')):return send('unsupported')
 modules=app/'Contents/Resources/modules'
 try:
  # 单独更新过的视频引擎
  extra=(root/'Engine/current').read_text()
  own=next(modules.glob('yt_dlp-*.dist-info')).name[7:-10]
  if re.fullmatch(r'20\d\d(\.\d{1,6}){2,3}',extra) and [int(x) for x in extra.split('.')]>[int(x) for x in own.split('.')] and (root/'Engine'/extra/'yt_dlp').is_dir():modules=root/'Engine'/extra
 except (OSError,StopIteration,ValueError):pass
 env=dict(PYTHONPATH=str(modules),PYTHONDONTWRITEBYTECODE='1',PATH='/usr/bin:/bin',HOME='/var/empty',PYTHONNOUSERSITE='1')
 try:
  p=subprocess.run([sys.executable,'-P','-m','yt_dlp','--ignore-config','--no-plugin-dirs','--no-cache-dir','--no-playlist','--socket-timeout','6','--retries','1','--extractor-retries','1',*([] if known else ['--use-extractors','default,-generic','--flat-playlist','--playlist-end','1']),'-J','--',url],capture_output=True,env=env,timeout=18)
  if p.returncode:
   return send(media_failure(p.stderr))
  data=json.loads(p.stdout)
  if data.get('_type') in ('playlist','multi_video') or data.get('is_live'):return send('unsupported')
  rows={}
  formats=[f for f in data.get('formats',[]) if not f.get('has_drm') and f.get('url')]
  audio=any(f.get('vcodec')=='none' and f.get('acodec')!='none' for f in formats)
  for f in formats:
   w,h=f.get('width'),f.get('height')
   if f.get('vcodec')=='none' or (not audio and f.get('acodec')=='none'):continue
   if type(h)!=int or not 0<h<=16384:continue
   rows[h]=dict(height=h,label=str(min(h,w) if type(w)==int and w>0 else h)+'p'+(f' · {w}×{h}' if type(w)==int and w>0 else ''))
  extra={}
  if not known:
   if not formats:return send('protected' if data.get('formats') else 'unavailable')
   seconds=data.get('duration')
   if isinstance(seconds,(int,float)) and seconds>0:extra['seconds']=seconds
   extra.update(title=str(data.get('title') or '')[:120],site=str(data.get('extractor_key') or '')[:40])
  return send('ready',levels=[rows[h] for h in sorted(rows,reverse=True)[:32]],**extra)
 except subprocess.TimeoutExpired:return send('timeout')
 except (OSError,ValueError):return send('unavailable')

def browser():
 # 启动本程序⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的浏览器，返回它的应用标识；只认识下面这些，其余当作 Chrome
 try:
  p=subprocess.run(['/bin/ps','-o','comm=','-p',str(os.getppid())],capture_output=True,text=True,timeout=3).stdout.strip()
  import plistlib
  name=plistlib.loads((Path(p[:p.index('.app/')+4])/'Contents/Info.plist').read_bytes()).get('CFBundleIdentifier')
 except (OSError,ValueError,subprocess.SubprocessError,AttributeError):return ''
 return name if name in ('org.mozilla.firefox','org.mozilla.firefoxdeveloperedition','com.microsoft.edgemac','com.brave.Browser','com.vivaldi.Vivaldi','com.operasoftware.Opera','company.thebrowser.Browser','org.chromium.Chromium') else ''
def connected(obj):
 # 应用据此显⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠示扩展是否连上
 v=obj.get('installed')
 if not isinstance(v,str) or not re.fullmatch(r'[0-9.]{1,20}',v) or not ({'chrome-extension://knpplbgcnagfcnhepjaefcgjaeicjcai/','download-manager@lts'}&set(sys.argv[1:3])):return
 b=browser();file=root/(f'connected-{b}.json' if b else 'chrome-connected.json');tmp=root/f'connected.{os.getpid()}'
 try:tmp.write_text(json.dumps(dict(version=v,time=time.time())));tmp.replace(file)
 except OSError:pass
def latest_extension():
 # 应用放在固⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠定文件夹里的扩展版本；扩展发现更新后自己重新载入
 try:return str(json.loads((root/'Download Manager Extension/manifest.json').read_text())['version'])
 except (OSError,ValueError,KeyError,TypeError):return ''
def glance():
 # 扩展的小窗⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠口开着时，把应用写好的进度转给它；窗口关掉就结束。应用没开时不去打开它
 import select,time
 look=root/'look';now=root/'now.json';inbox=root/'Inbox';last=None;began=time.time();root.mkdir(parents=True,exist_ok=True)
 while True:
  look.touch();os.utime(look)
  try:
   data=json.loads(now.read_text()) if now.stat().st_mtime>began-5 else None
  except (OSError,ValueError):data=None
  if data is not None:
   if data!=last or time.time()-began>20:send('now',**data);last=data;began=time.time()
  elif last is not None or time.time()-began>2:
   if last!=():send('idle')
   last=();began=time.time()
  if not select.select([sys.stdin.buffer],[],[],0.6)[0]:continue
  try:cmd=read_frame()
  except (struct.error,ValueError,TimeoutError):return
  if cmd.get('act') in('pause','resume') and re.fullmatch('[A-F0-9-]{36}',str(cmd.get('id'))):
   inbox.mkdir(parents=True,exist_ok=True);f=inbox/(cmd['id']+'.act');t=f.with_suffix('.new');t.write_text(cmd['act']);t.rename(f)
def main():
 n=struct.unpack('<I',sys.stdin.buffer.read(4))[0]
 if n>65536:return send('failed')
 obj=json.loads(sys.stdin.buffer.read(n))
 obj.pop('_saved',None)
 if obj.get('pending') or obj.get('reconnect'):
  connected(obj)
  jobs=list(saved_jobs(obj.get('profile','')))
  if obj.get('pending'):
   ids=[];auth=[]
   for i,cp,_ in jobs:
    if (root/i/'session.auth').exists():auth.append(dict(id=i,origin=urllib.parse.urlsplit(cp['url']).hostname))
    else:ids.append(i)
   return send('pending',ids=ids,auth=auth,latest=latest_extension())
  job=next((j for j in jobs if j[0]==obj['reconnect']),None)
  if not job:return send('handled')
  ident,cp,row=job
  try:lock=claim(ident)
  except BlockingIOError:return send('handled')
  blocked=root/ident/'session.auth'
  if blocked.exists():
   if obj.get('reauthorize') is not True:return send('handled')
   blocked.unlink(missing_ok=True)
  path=root/'Inbox'/(ident+'.json')
  for suffix in ['.error','.reply','.need','.hold']:path.with_suffix(suffix).unlink(missing_ok=True)
  path.with_suffix('.watch').touch()
  path.with_suffix('.rejoin').touch()
  return wait_task(path,dict(profile=cp['profile'],url=cp['url'],size=cp['size'],_saved=cp))
 if obj.get('watch'):return glance()
 if obj.get('ping'):
  connected(obj)
  return send('ready' if app.is_dir() else 'failed')
 if not obj['url'].startswith(('http://','https://')):return send('failed')
 defaults='zip 7z rar tar gz xz iso pdf mp3 mp4 mov webm mkv wav flac m4a m4v avi bin csv jpg jpeg png'
 prefs={}
 try:
  prefs=json.loads((root/'settings.json').read_text())
 except FileNotFoundError:pass
 except (ValueError,OSError):return send('failed')
 if isinstance(prefs,dict):
  domain=(urllib.parse.urlsplit(obj['url']).hostname or '').lower()
  excluded=prefs.get('skipped','').lower()
  domains=[x.lstrip('*.').rstrip('.') for x in re.split(r'[,;\s]+',excluded) if x]
  hosts={domain,*[h.lower().rstrip('.') for h in obj.pop('hosts',[]) if isinstance(h,str)]}
  if any(h==x or h.endswith('.'+x) for x in domains for h in hosts):return send('failed')
  sites=[x.lstrip('*.').rstrip('.') for x in re.split(r'[,;\s]+',(prefs.get('browserSites') or '').lower()) if x]
  if any(h==x or h.endswith('.'+x) for x in sites for h in hosts):obj['session']=True
  if not obj.get('mediaLevels') and obj.get('force') is not True and obj['name'].lower().rsplit('.',1)[-1] not in re.split(r'[,;\s]+',prefs.get('extensions',defaults).lower().replace('*.','').replace('.','')):return send('failed')
 else:return send('failed')
 if obj.get('mediaLevels'):return media_levels(obj['url'])
 folder=root/'Inbox' 
 folder.mkdir(parents=True,exist_ok=True)
 ident=str(uuid.uuid4()).upper()
 path=folder/(ident+'.json')
 reply=path.with_suffix('.reply')
 tmp=path.with_suffix('.tmp')
 subprocess.run(['/usr/bin/open',str(app)],check=True,timeout=6)
 if obj.get('single'):
  u=urllib.parse.urlsplit(obj['url'])
  obj['url']=u.scheme+'://'+u.netloc+'/#flux-once-'+ident
  obj['session']=True
 tmp.write_bytes(json.dumps(obj,ensure_ascii=False).encode('utf-8','ignore'))
 watch=path.with_suffix('.watch');watch.touch()
 lock=claim(ident)
 tmp.rename(path)
 return wait_task(path,obj)
def wait_task(path,obj):
 # 先清理临时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠标记再发送最终状态：扩展收到最终状态就会断开，Chrome 随即结束本进程，
 # 若先发送，⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠.watch 等标记可能残留，Download Manager 会一直等待已经不存在的桥接进程
 try:status=outcome(path,obj)
 finally:
  for suffix in (".need",".partial",".ready",".error",".total",".hold",".rejoin",".merge",".mergenext"):path.with_suffix(suffix).unlink(missing_ok=True)
  path.unlink(missing_ok=True);path.with_suffix('.reply').unlink(missing_ok=True);path.with_suffix('.watch').unlink(missing_ok=True);path.with_suffix(".lock").unlink(missing_ok=True)
 send(status)
def outcome(path,obj):
 ident=path.stem
 reply=path.with_suffix('.reply')
 for _ in range(50):
  if not path.exists():break
  time.sleep(.2)
 if path.exists():return 'failed'
 if obj.get('video'):send('accepted')
 used=False
 for _ in range(432000):
  if os.getppid()==1 and not path.with_suffix('.ready').exists():return 'failed'
  if not used and path.with_suffix('.need').exists():
   used=True;relay(path,obj)
   if path.with_suffix('.error').exists():return 'handled'
  if reply.is_file():
   action=reply.read_text()
   return 'complete' if action in ('cancel','later','pause') else 'failed'
  if _%5:
   time.sleep(.2);continue
  try:
   items=json.loads((root/'items.json').read_text())
   task=next((x for x in items if x['id']==ident),None)
   if task and task.get('file'):return 'complete'
   if task and not obj.get('_saved') and not task['state'].startswith(('连接中','下载中','已暂停','等待','网络中断','正在使用','没有连接 VPN','已达到下载限额','磁盘空间不够','没有找到硬盘','先让急着用的')):return 'handled' if used else 'failed'
   if not task and _>15:return 'failed'
  except (OSError,ValueError):pass
  if _%25==20 and subprocess.run(['/usr/bin/pgrep','-x','DownloadManager'],stdout=subprocess.DEVNULL).returncode:return 'failed'
  time.sleep(.2)
 return 'failed'
main()
