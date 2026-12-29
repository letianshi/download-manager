# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""文件处理：校验值、解压（含越界条目、损坏文件、安全标记）、取声音、播放列表和字幕。编译 Source/tools.swift 单独运行。"""
import hashlib,http.server,io,json,os,re,shutil,subprocess,sys,tarfile,tempfile,threading,zipfile
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'MacDownloadManager.app/Contents'
FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要 ffmpeg：brew install ffmpeg')
MAIN='''import Foundation
let a=CommandLine.arguments,u=URL(fileURLWithPath:a[2])
let e=FileTools.Engine(python:URL(fileURLWithPath:a[a.count-1]+"/Resources/python/bin/python3"),script:URL(fileURLWithPath:a[a.count-1]+"/Resources/engine.py"),modules:URL(fileURLWithPath:a[a.count-1]+"/Resources/modules"))
FileTools.python=e.python;FileTools.unlocker=URL(fileURLWithPath:a[a.count-1]+"/Resources/unlock.py")
do{switch a[1]{
case "sum":print(FileTools.checksum(a[3]) ?? "nil",try FileTools.digest(u,Int(a[4])!))
case "unpack":print(try FileTools.unpack(u).path)
case "audio":print(try FileTools.audio(u,URL(fileURLWithPath:a[3])).path)
case "keep":print(try FileTools.keep(u,a[4].split(separator:",").map{let p=$0.split(separator:"-",omittingEmptySubsequences:false);return (Double(p[0])!,Double(p[1]))},URL(fileURLWithPath:a[3])).path)
case "cover":FileTools.cover(u,URL(fileURLWithPath:a[3]),URL(fileURLWithPath:a[4]));print("done")
case "pure":print(FileTools.rest([(10,20),(0,3),(15,25),(40,41)]).map{"\\($0.0)-\\($0.1 ?? -1)"},["https://www.youtube.com/watch?v=aqz-KE-bpKQ&t=1","https://youtu.be/aqz-KE-bpKQ","https://m.youtube.com/shorts/aqz-KE-bpKQ","https://notyoutube.com/watch?v=aqz-KE-bpKQ","https://youtube.com/watch?v=../x"].map{FileTools.youtube(URL(string:$0)!) ?? "-"},["1:30","1:02:03","90","","x","1::2"].map{VideoOptions.seconds($0) ?? -1},[("",""),("5","3"),("1:00",""),("","2:00")].map{VideoOptions.range($0.0,$0.1).map{"\\($0.0)/\\($0.1 ?? -1)"} ?? "bad"},VideoOptions(from:"",to:"",lang:"en;x").valid)
case "mp3":print(try FileTools.mp3(u,URL(fileURLWithPath:a[3])).path)
case "subs":print(try FileTools.subtitles(URL(string:a[3])!,nil,u,e).map(\\.lastPathComponent).joined(separator:"|"))
default:for x in FileTools.playlist(URL(string:a[3])!,e){print(x.url,x.title)}
}}catch{print("ERR",error.localizedDescription)}
'''
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        b={'/list.rss':b'<?xml version="1.0"?><rss version="2.0"><channel><title>T</title>'+b''.join(b'<item><title>Part %d: a/b</title><link>http://127.0.0.1:%d/v%d.mp4</link></item>'%(i,s.server.server_port,i) for i in(1,2))+b'</channel></rss>',
           '/m.m3u8':b'#EXTM3U\n#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="s",NAME="English",LANGUAGE="en",URI="s.m3u8"\n#EXT-X-STREAM-INF:BANDWIDTH=1000,SUBTITLES="s"\nv.m3u8\n',
           '/v.m3u8':b'#EXTM3U\n#EXT-X-TARGETDURATION:4\n#EXTINF:4,\nv.ts\n#EXT-X-ENDLIST\n','/s.m3u8':b'#EXTM3U\n#EXT-X-TARGETDURATION:4\n#EXTINF:4,\ns.vtt\n#EXT-X-ENDLIST\n',
           '/s.vtt':b'WEBVTT\n\n00:00.000 --> 00:02.000\nhello\n'}.get(s.path)
        s.send_response(200 if b else 404);s.send_header('Content-Type','application/rss+xml' if s.path.endswith('rss') else 'application/vnd.apple.mpegurl' if s.path.endswith('m3u8') else 'text/vtt');s.send_header('Content-Length',str(len(b or b'')));s.end_headers();s.wfile.write(b or b'')
    do_HEAD=do_GET
    def log_message(s,*a):pass
with tempfile.TemporaryDirectory() as d:
    d=Path(d).resolve();(d/'main.swift').write_text(MAIN);X=d/'tool'
    subprocess.run(['swiftc','-module-cache-path',d/'cache',G/'Source/tools.swift',G/'Source/clips.swift',d/'main.swift','-o',X],check=True)
    def go(*a):return subprocess.run([X,*map(str,a),A],capture_output=True,text=True,timeout=60).stdout.strip()
    f=d/'a.bin';f.write_bytes(os.urandom(9<<20)+b'x')
    for n in('md5','sha1','sha256','sha512'):
        h=hashlib.new(n,f.read_bytes()).hexdigest();assert go('sum',f,f' {n.upper()}: {h.upper()} ',len(h))==h+' '+h,n
    assert go('sum',f,'xyz',32).startswith('nil ') and go('sum',f,'a'*33,32).startswith('nil ')
    z=d/'pack.zip'
    with zipfile.ZipFile(z,'w') as q:q.writestr('in/中文.txt','ok');q.writestr('b.txt','2')
    mark='0083;0;Mac Download Manager;';subprocess.run(['xattr','-w','com.apple.quarantine',mark,z],check=True)
    for want in('pack','1-pack'):
        assert go('unpack',z)==str(d/want);assert (d/want/'in/中文.txt').read_text()=='ok'
        assert subprocess.run(['xattr','-p','com.apple.quarantine',d/want/'in/中文.txt'],capture_output=True,text=True).stdout.strip()==mark
    t=d/'evil.tar.gz'
    with tarfile.open(t,'w:gz') as q:
        i=tarfile.TarInfo('../out.txt');i.size=1;q.addfile(i,io.BytesIO(b'x'))
        i=tarfile.TarInfo('link');i.type=tarfile.SYMTYPE;i.linkname=str(d);q.addfile(i);i=tarfile.TarInfo('link/through.txt');i.size=1;q.addfile(i,io.BytesIO(b'x'))
    assert go('unpack',t).startswith('ERR');assert not any((p/n).exists() for p in(d,d.parent) for n in('out.txt','through.txt')) and not (d/'evil').exists()
    (d/'bad.zip').write_bytes(z.read_bytes()[:60]);assert go('unpack',d/'bad.zip').startswith('ERR') and not (d/'bad').exists()
    for n,c in(('v.mp4',['-c:a','aac']),('o.mkv',['-c:a','flac'])):
        subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=d=2:s=160x90','-f','lavfi','-i','sine=d=2','-shortest',*c,d/n],check=True)
        o=go('audio',d/n,A/'MacOS/ffmpeg');assert o==str((d/n).with_suffix('.m4a')),(n,o)
        r=subprocess.run([FF,'-hide_banner','-i',o],capture_output=True,text=True).stderr;assert 'Audio: aac' in r and 'Video:' not in r and '00:00:02' in r,r
    # MP3：转换后音高和时长不变，保留标题；本来就是 MP3 的不再压缩
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=d=3:s=160x90','-f','lavfi','-i','sine=f=1000:d=3','-metadata','title=标题','-c:a','aac','-b:a','192k',d/'m.mp4'],check=True)
    o=go('mp3',d/'m.mp4',A/'MacOS/ffmpeg');assert o==str(d/'m.mp3'),o;r=subprocess.run([FF,'-hide_banner','-i',o],capture_output=True,text=True).stderr;assert 'Audio: mp3' in r and 'Video:' not in r and '标题' in r and '00:00:03' in r,r
    w=subprocess.run([FF,'-v','error','-i',o,'-ac','1','-ar','8000','-f','s16le','-'],capture_output=True,check=True).stdout;import array;q=array.array('h',w)[8000:16000];assert max(q)>1000 and abs(sum((a<0)!=(b<0) for a,b in zip(q,q[1:]))-2000)<20
    subprocess.run([FF,'-v','error','-i',o,'-f','lavfi','-i','testsrc=d=3:s=160x90','-c:a','copy',d/'k.mkv'],check=True);two=go('mp3',d/'k.mkv',A/'MacOS/ffmpeg')
    raw=lambda p:subprocess.run([FF,'-v','error','-i',p,'-c','copy','-map','0:a','-f','data','-'],capture_output=True,check=True).stdout
    assert raw(two)[-20000:]==raw(o)[-20000:],'MP3 被重新压缩'
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=d=1:s=160x90',d/'mute.mp4'],check=True);assert go('mp3',d/'mute.mp4',A/'MacOS/ffmpeg').startswith('ERR') and not (d/'mute.mp3').exists();assert go('audio',d/'mute.mp4',A/'MacOS/ffmpeg').startswith('ERR') and not list(d.glob('.*.m4a'))
    o=go('pure',d);assert o=="[\"3.0-10.0\", \"25.0-40.0\", \"41.0--1.0\"] [\"aqz-KE-bpKQ\", \"aqz-KE-bpKQ\", \"aqz-KE-bpKQ\", \"-\", \"-\"] [90.0, 3723.0, 90.0, -1.0, -1.0, -1.0] [\"0.0/-1.0\", \"bad\", \"60.0/-1.0\", \"0.0/120.0\"] false",o
    # 截取片段、去掉中间一段、写封面。每秒一个关键帧，时长误差应在一秒内
    c=d/"clip 'x.mp4";subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=d=12:s=160x90:r=25','-f','lavfi','-i','sine=d=12','-c:v','libx264','-g','25','-c:a','aac',c],check=True);subprocess.run(['xattr','-w','com.apple.quarantine',mark,c],check=True);was=c.read_bytes()
    def length(p):
        subprocess.run([FF,'-v','error','-xerror','-i',p,'-f','null','-'],check=True);x=re.search(r'Duration: 00:00:([\d.]+)',subprocess.run([FF,'-i',p],capture_output=True,text=True).stderr);return float(x[1])
    for part,want in(('2-5',3),('0-3,8-',7)):
        o=Path(go('keep',c,A/'MacOS/ffmpeg',part));assert o.name.startswith("clip 'x-1") and abs(length(o)-want)<1.1,(o,length(o));assert subprocess.run(['xattr','-p','com.apple.quarantine',o],capture_output=True,text=True).stdout.strip()==mark;o.unlink()
    assert go('keep',c,A/'MacOS/ffmpeg','50-60').startswith('ERR') and c.read_bytes()==was and not [p for p in d.iterdir() if p.name.startswith('.')]
    subprocess.run([FF,'-v','error','-i',c,'-frames:v','1',d/'c.jpg'],check=True);go('cover',c,d/'c.jpg',A/'MacOS/ffmpeg');r=subprocess.run([FF,'-hide_banner','-i',c],capture_output=True,text=True).stderr;assert 'attached pic' in r and 'h264' in r and 'aac' in r,r
    s=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=s.serve_forever,daemon=True).start();b=f'http://127.0.0.1:{s.server_port}'
    assert go('list',d,b+'/list.rss').splitlines()==[f'{b}/v{i}.mp4 Part {i}_ a_b' for i in(1,2)],go('list',d,b+'/list.rss')
    assert go('subs',d/'v.mp4',b+'/m.m3u8')=='v.en.vtt' and 'hello' in (d/'v.en.vtt').read_text(),list(d.iterdir())
    assert go('subs',d/'v.mp4',b+'/none.m3u8').startswith('ERR')
print('PASS 文件处理')
