# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""边播边存的本机合并：同画质不重新编码、中途换画质、乱序与重复写入、WebM、残缺分段、加密拒绝。"""
import os,re,shutil,subprocess,sys,tempfile,types
from pathlib import Path
R=Path(__file__).resolve().parent.parent;FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
sys.dont_write_bytecode=True
src=(R/'Source/bridge.py').read_text();assert src.endswith('main()\n')
B=types.ModuleType('bridge');B.__file__=str(R/'Source/bridge.py');exec(src[:-len('main()\n')],B.__dict__);B.app=R/'Flux.app'
def ff(*a,cwd):subprocess.run([FF,'-v','error','-nostdin',*map(str,a)],cwd=cwd,check=True)
def parts(path):
    with path.open('rb') as f:
        walk=B.webm_parts if path.suffix=='.webm' else B.mp4_parts
        return [(k,(f.seek(p),f.read(n))[1],t) for k,p,n,t in walk(f,0,path.stat().st_size)]
def join(d,ms,tracks):
    p=d/'x.partial';p.write_bytes(b''.join(b for _,b,_ in tracks))
    B.join_capture(p,dict(ms=ms,tracks=[dict(mime=m,size=len(b),marks=k) for m,b,k in tracks]));return p
def info(p):
    t=subprocess.run([FF,'-hide_banner','-i',p],capture_output=True,text=True).stderr
    e=subprocess.run([FF,'-v','error','-i',p,'-f','null','-'],capture_output=True,text=True).stderr
    n=subprocess.run([FF,'-hide_banner','-i',p,'-map','0:v','-f','null','-'],capture_output=True,text=True).stderr
    assert not e.strip(),e[:400]
    d=re.search(r'Duration: \d+:(\d+):([\d.]+)',t);return re.search(r'Video: (\w+).*?\b(\d{2,5}x\d{2,5})\b',t).groups(),float(d[1])*60+float(d[2]),int(re.findall(r'frame=\s*(\d+)',n)[-1])
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp);frag=['-movflags','frag_keyframe+empty_moov+default_base_moof']
    for name,size in (('lo','320x180'),('hi','640x360')):ff('-f','lavfi','-i',f'testsrc=size={size}:rate=25:duration=12','-c:v','libx264','-g','50','-keyint_min','50','-sc_threshold','0',*frag,name+'.mp4',cwd=d)
    ff('-f','lavfi','-i','sine=duration=12','-c:a','aac',*frag,'-frag_duration','2000000','a.mp4',cwd=d)
    lo,hi,a=(parts(d/x) for x in('lo.mp4','hi.mp4','a.mp4'))
    raw=lambda x:b''.join(b for _,b,_ in x);V='video/mp4; codecs="avc1.4d401f"';A='audio/mp4; codecs="mp4a.40.2"'
    media=lambda x:[y for y in x if y[0]=='media'];one=lambda x:[y for y in x if y[0]=='init'][:1]
    assert len(media(hi))==6,len(media(hi))
    z=[dict(at=0,offset=0)]
    r=info(join(d,12000,[(V,raw(hi),z),(A,raw(a),z)]));assert r[0]==('h264','640x360') and abs(r[1]-12)<.2 and r[2]==300,r
    m=media(hi);seq=one(hi)+m[3:]+m[:3]+m[2:4];r=info(join(d,12000,[(V,raw(seq),z),(A,raw(a),z)]));assert r[2]==300,('乱序',r)
    seq=one(lo)+media(lo)[:3]+one(hi)+m[2:];r=info(join(d,12000,[(V,raw(seq),z),(A,raw(a),z)]));assert r[0] in (('hevc','640x360'),('h264','640x360')) and abs(r[2]-300)<=2 and abs(r[1]-12)<.3,('换画质',r)
    cut=raw(one(hi)+m[:2])+m[2][1][:900];b=cut+raw(m[2:]);r=info(join(d,12000,[(V,b,z+[dict(at=len(cut),offset=0)]),(A,raw(a),z)]));assert r[2]==300,('残缺',r)
    # 只有音频换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠档：画面必须原样保存，不重新编码
    ff('-f','lavfi','-i','sine=duration=12','-ac','2','-c:a','aac',*frag,'-frag_duration','2000000','b.mp4',cwd=d);e=parts(d/'b.mp4');k=len(media(a))//2
    p=join(d,12000,[(V,raw(hi),z),(A,raw(one(a)+media(a)[:k]+one(e)+media(e)[k:]),z)]);r=info(p);assert r[2]==300 and abs(r[1]-12)<.3
    crc=lambda f:[l.rsplit(',',1)[1] for l in subprocess.run([FF,'-v','error','-i',f,'-map','0:v','-c','copy','-f','framecrc','-'],capture_output=True,text=True).stdout.splitlines() if l[0]!='#']
    assert crc(p)==crc(d/'hi.mp4'),'画面被重新编码'
    # 播放器用 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠timestampOffset 把各段平移到正确位置
    q=raw(one(hi)+m[:3]);r=info(join(d,12000,[(V,q+raw(one(hi)+m[:3]),z+[dict(at=len(q),offset=6)]),(A,raw(a),z)]));assert abs(r[1]-12)<.3 and abs(r[2]-300)<=2,('偏移',r)
    ff('-i','lo.mp4','-c:v','libvpx-vp9','-deadline','realtime','-cpu-used','8','-g','50','-cluster_time_limit','2000','v.webm',cwd=d);ff('-i','a.mp4','-c:a','libopus','-cluster_time_limit','2000','a.webm',cwd=d)
    w=parts(d/'v.webm');assert len(media(w))>=4
    seq=one(w)+media(w)[2:]+media(w)[:2];r=info(join(d,12000,[('video/webm; codecs="vp9"',raw(seq),z),('audio/webm; codecs="opus"',raw(parts(d/'a.webm')),z)]));assert r[0][0]=='vp9' and r[2]==300,('webm',r)
    # 合并进度与⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠暂停：暂停时编码冻结，继续后正常完成
    import time
    f=d/'held';f.write_bytes(raw(one(lo)+media(lo)[:3]+one(hi)+m[2:]));t0=time.time();seen=[]
    B.join_capture(f,dict(ms=12000,tracks=[dict(mime=V,size=f.stat().st_size,marks=z)]),held=lambda:time.time()-t0<3,progress=seen.append)
    assert time.time()-t0>2.9 and info(f)[2]>=298 and seen==sorted(seen),('暂停',time.time()-t0,seen)
    # 合并时取消⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：立即结束且不留下成品
    f=d/'stop';f.write_bytes(raw(one(lo)+media(lo)[:3]+one(hi)+m[2:]))
    try:B.join_capture(f,dict(ms=12000,tracks=[dict(mime=V,size=f.stat().st_size,marks=z)]),lambda:True)
    except InterruptedError:pass
    else:raise AssertionError('取消未生效')
    for bad,why in ((raw(hi).replace(b'avc1',b'encv',1),'加密'),(raw(one(hi)+m[:2]),'不完整')):
        try:join(d,12000,[(V,bad,z)])
        except ValueError:pass
        else:raise AssertionError(why+'应拒绝')
print('PASS 边播边存合并：原样封装、乱序、换画质、合并中取消、残缺、时间偏移、WebM；加密与不完整被拒绝')
