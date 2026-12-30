# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""弹幕、多段截取、压到指定大小、歌词、歌曲信息、统一音量、NFO、简介和评论。编译需要的源文件单独运行，只用本机服务器。"""
import http.server,json,os,re,shutil,subprocess,sys,tempfile,threading,urllib.parse
import xml.etree.ElementTree as X
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents/MacOS/ffmpeg';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN=r'''import Foundation
let a=CommandLine.arguments
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
func parts(_ s:String)->[[Double]]?{Pieces.read(s)?.map{[$0.0,$0.1 ?? -1]}}
if a[1]=="pure"{
 check(parts("1:30-2:45\n 5 ~ 9，-3\n1:02:03 到 ")! == [[90,165],[5,9],[0,3],[3723,-1]],"多段");for s in ["","5","9-5","a-b","1-2-3"," - "]{check(parts(s)==nil,s)}
 func d(_ p:String,_ t:String)->String{"<d p=\"\(p)\">\(t)</d>"}
 let xml="<?xml version=\"1.0\"?><i>"+d("2.5,1,25,16777215,1,0,a,1,10","你好 &lt;b&gt; {x}\\N")+d("1,5,25,16711680,1,0,a,1,10","top")+d("1.5,4,18,255,1,0,a,1,10","low")+d("1.6,6,25,16777215,1","back")+d("3,7,25,16777215,1","[\"高级\"]")+d("x,1,25,1","bad")+d("4,1,25,16777215"," ")+"</i>"
 let l=Danmaku.read(Data(xml.utf8));check(l.map(\.kind)==[5,4,6,1] && l[3].text=="你好 <b> {x}\\N","\(l)")
 let s=Danmaku.ass(l);check(s.contains("Dialogue: 0,0:00:01.00,0:00:05.00,D,,0,0,0,,{\\an8\\pos(960,0)\\c&H0000FF&}top") && s.contains("{\\an8\\pos(960,1026)\\fs32\\c&HFF0000&}low"),s);check(s.contains("\\move(1920,54,-") && s.contains("你好 <b> ｛x｝＼N"),s)
 check(Danmaku.read(Data("<!DOCTYPE i [<!ENTITY a \"b\">]><i><d p=\"1,1,25,1\">&a;</d></i>".utf8)).isEmpty,"实体")
 // 同一行里，后一条不能碰到前一条
 let many=(0..<3000).map{Danmaku.Line(at:Double($0)*0.05,kind:1,size:25,color:0xFFFFFF,text:String(repeating:"字",count:1+$0*7%23))},out=Danmaku.ass(many).components(separatedBy:"\n").filter{$0.hasPrefix("Dialogue")}
 var rows=[String:[(Double,Double)]]();for x in out{let f=x.components(separatedBy:","),t=f[1].split(separator:":").map{Double($0)!},m=x.components(separatedBy:"move(")[1].components(separatedBy:")")[0].split(separator:",").map{Double($0)!};rows["\(m[1])",default:[]].append((t[1]*60+t[2],-m[2]))}
 check(rows.count==15 && out.count>200,"\(rows.count) \(out.count)")
 for r in rows.values{for (p,q) in zip(r,r.dropFirst()){for k in stride(from:q.0,to:p.0+10,by:0.1){let tail=1920-(1920+p.1)*(k-p.0)/10+p.1,head=1920-(1920+q.1)*(k-q.0)/10;check(head>=tail-1,"重叠 \(p) \(q)")}}}
 check(Song.guess([:],"周杰伦 - 晴天 (Official Music Video)")==Song(title:"晴天",artist:"周杰伦") && Song.guess(["title":"A - B [Lyrics]","artist":"A - Topic"],"x")==Song(title:"A - B",artist:"A") && Song.guess([:],"only")==Song(title:"only") && Song.clean("Song (feat. X)")=="Song (feat. X)","歌名")
 let p=FileTools.plan(8e6,600,(1920,1080,60),sound:true)!;check(p.high != nil && p.rate==30 && (p.video+p.audio)*600/8<8e6,"\(p)");check(FileTools.plan(1e6,3600,(1920,1080,30),sound:true)==nil,"太长")
 let o=Page(["title":"T <1> & \"q\"\u{8}","uploader":"U","description":"行1\n行2","upload_date":"20261230","extractor_key":"Youtube","id":"x&y","webpage_url":"https://a.example/","duration":61,"tags":["甲","b&c"],"comments":[["id":"1","parent":"root","author":"@a","text":"第一","like_count":3],["id":"2","parent":"1","author":"@b","text":"回复\n两行"],["id":3,"parent":"9","author":"@c","text":"孤立"]]]);print(o.nfo);print("=====");print(o.text(true));exit(0)
}
let ff=URL(fileURLWithPath:a[2]),f=URL(fileURLWithPath:a[3])
do{switch a[1]{
case "pieces":for u in try FileTools.pieces(f,Pieces.read(a[4])!,a[5]=="1",ff){print(u.path)}
case "fit":print(try FileTools.fit(f,Double(a[4])!,ff).path)
case "level":print(try FileTools.level(f,ff).path)
case "retag":try FileTools.retag(f,Song(title:a[4],artist:a[5],album:a[6]),a.count>7 ? URL(fileURLWithPath:a[7]):nil,ff);let t=FileTools.tags(f,ff);print([t["title"],t["artist"],t["album"]].map{$0 ?? "-"}.joined(separator:"|"))
default:FileTools.lyricSite=URL(string:a[5])!;print(try FileTools.lyrics(f,a[4],ff).path)
}}catch{print("ERR",error.localizedDescription)}
'''
asked=[]
class H(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def do_GET(s):
        q=dict(urllib.parse.parse_qsl(urllib.parse.urlsplit(s.path).query));asked.append((q,s.headers['User-Agent']))
        b=json.dumps([dict(duration=99,syncedLyrics='[00:01.00]wrong'),dict(duration=7.0,syncedLyrics=None,plainLyrics='plain'),dict(duration=6.5,syncedLyrics='[00:01.00]right')] if q['track_name']=='C++ & 歌' else []).encode()
        s.send_response(200);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
with tempfile.TemporaryDirectory(prefix='flux-media-') as d:
    d=Path(os.path.realpath(d));(d/'main.swift').write_text(MAIN)
    b=subprocess.Popen(['swiftc','-module-cache-path',d/'cache',*[G/'Source'/n for n in('tools.swift','clips.swift','rules.swift','convert.swift')],d/'main.swift','-o',d/'t'],env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools'))
    make=lambda *a:subprocess.run([FF,'-v','error',*map(str,a)],check=True)
    make('-f','lavfi','-i','testsrc2=s=1280x720:r=60:d=12','-f','lavfi','-i','sine=d=12','-c:v','libx264','-g','30','-crf','12','-preset','ultrafast','-c:a','aac',d/'片 a.mp4')
    make('-f','lavfi','-i','sine=d=7:frequency=300','-af','volume=0.05','-metadata','title=C++ & 歌','-metadata','artist=老歌手','-c:a','libmp3lame',d/'歌.mp3');make('-i',d/'歌.mp3','-c:a','aac',d/'歌.m4a');make('-i',d/'歌.mp3',d/'歌.flac');make('-i',d/'歌.mp3','-c:a','libopus',d/'歌.opus') if 'libopus' in subprocess.run([FF,'-hide_banner','-encoders'],capture_output=True,text=True).stdout else None
    make('-f','lavfi','-i','color=red:s=300x200','-frames:v','1',d/'封面.png');assert b.wait()==0
    def go(*x):r=subprocess.run([d/'t',*map(str,x)],capture_output=True,text=True,timeout=120);assert r.returncode==0,(x,r);return r.stdout.strip()
    look=lambda f:subprocess.run([FF,'-hide_banner','-i',f],capture_output=True,text=True).stderr
    long=lambda f:(lambda m:int(m[1])*60+float(m[2]))(re.search(r'Duration: 00:(\d+):([\d.]+)',look(f)))
    o,t=go('pure').split('=====\n');x=X.fromstring(o);assert x.tag=='movie' and x.find('title').text=='T <1> & "q"' and x.find('plot').text=='行1\n行2' and x.find('premiered').text=='2026-12-30' and x.find('runtime').text=='2' and [y.text for y in x.findall('tag')]==['甲','b&c'] and x.find('uniqueid').attrib['type']=='youtube',o
    assert '@a  ♥ 3\n第一\n\n    @b\n    回复\n    两行\n\n@c\n孤立' in t and t.startswith('T <1>'),t
    src=(d/'片 a.mp4').read_bytes()
    o=go('pieces',A,d/'片 a.mp4','1-3\n8-10','1').splitlines();assert len(o)==1 and 3.8<long(o[0])<4.6,(o,long(o[0]))
    o=go('pieces',A,d/'片 a.mp4','1-3\n8-','0').splitlines();assert len(o)==2 and 1.9<long(o[0])<2.6 and 3.9<long(o[1])<4.6,(o,[long(y) for y in o])
    for mb in(3,1):o=go('fit',A,d/'片 a.mp4',mb);n=Path(o).stat().st_size;r=look(o);assert mb*4e5<n<=mb*1e6 and 'h264' in r and 'Audio: aac' in r and abs(long(o)-12)<.3,(mb,n,o,r);print('压到',mb,'MB：',n)
    assert go('fit',A,d/'片 a.mp4',500)=='ERR 这个文件已经比这个大小还小' and (d/'片 a.mp4').read_bytes()==src
    before=set(d.iterdir());(d/'bad.mp4').write_bytes(b'x'*3000000)
    for k in(('fit','1'),('level',),('pieces','1-2','1'),('retag','a','b','c')):assert go(k[0],A,d/'bad.mp4',*k[1:]).startswith('ERR'),k
    assert (d/'bad.mp4').read_bytes()==b'x'*3000000 and set(d.iterdir())==before|{d/'bad.mp4'}
    sound=lambda f:subprocess.run([FF,'-v','error','-i',f,'-map','0:a','-c','copy','-f','md5','-'],capture_output=True,text=True).stdout
    loud=lambda f:float(re.findall(r'I:\s+(-?[\d.]+) LUFS',subprocess.run([FF,'-hide_banner','-i',f,'-map','0:a','-af','ebur128','-f','null','-'],capture_output=True,text=True).stderr)[-1])
    # 统一音量后封面还在，响度到位
    for e in('mp3','m4a','flac','opus'):
        f=d/f'歌.{e}'
        if not f.exists():continue
        h=sound(f);pic=[d/'封面.png'] if e!='opus' else [];r=go('retag',A,f,'新 "歌" =1','歌手; \\甲','专辑',*pic);assert r=='新 "歌" =1|歌手; \\甲|专辑' and sound(f)==h,(e,r)
        assert not pic or 'attached pic' in look(f),(e,look(f))
        o=go('level',A,f);assert abs(loud(o)+14)<1.2 and Path(o).suffix==('.m4a' if e=='opus' else '.'+e) and (not pic or 'attached pic' in look(o)),(e,loud(f),loud(o),look(o));print(e,loud(f),'→',loud(o))
    assert go('retag',A,d/'歌.opus','a','b','c',d/'封面.png')=='ERR 这种格式不能放封面'
    r=go('retag',A,d/'片 a.mp4','片名','作者','',d/'封面.png');assert r=='片名|作者|-' or r=='片名|作者|',r
    assert 'attached pic' in look(d/'片 a.mp4') and 'h264' in look(d/'片 a.mp4');o=go('level',A,d/'片 a.mp4');assert abs(loud(o)+14)<1.2 and 'h264' in look(o)
    v=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=v.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{v.server_port}/s'
    go('retag',A,d/'歌.mp3','C++ & 歌','老歌手','');o=go('lyrics',A,d/'歌.mp3','x',U);assert Path(o)==d/'歌.lrc' and Path(o).read_text()=='[00:01.00]right\n' and asked==[(dict(track_name='C++ & 歌',artist_name='老歌手'),'DownloadManager')],(o,asked)
    assert go('lyrics',A,d/'歌.flac','x',U)=='ERR 没有找到歌词' and not list(d.glob('.*'))
print('PASS 弹幕、多段截取、指定大小、歌词、歌曲信息、音量和 NFO')
