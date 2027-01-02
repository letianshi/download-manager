# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""下载列表的备份和修复、磁盘判断、字幕换格式和印进画面、剪辑、直播聊天。编译需要的源文件单独运行，视频用应用自带的 FFmpeg 处理。"""
import json,os,re,shutil,subprocess,sys,tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents/MacOS/ffmpeg';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN=r'''import Foundation
struct Row:Codable,Equatable{var id:Int,name:String}
let a=CommandLine.arguments,fm=FileManager.default
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
if a[1]=="pure"{
 let dir=URL(fileURLWithPath:a[2]),db=dir.appendingPathComponent("items.json"),t0=Date(timeIntervalSince1970:1_800_000_000)
 func put(_ l:[Row]){try! JSONEncoder().encode(l).write(to:db)}
 check(ListStore.load(db,Row.self,t0).from == .none,"没有文件");put([]);ListStore.keep(db,t0);check(ListStore.all(db).isEmpty,"空列表不备份")
 put([Row(id:1,name:"a")]);ListStore.keep(db,t0);ListStore.keep(db,t0+60);check(ListStore.all(db).count==1,"一小时一份");ListStore.keep(db,t0+7200);check(ListStore.all(db).count==1,"没变化不再存")
 put([Row(id:1,name:"a"),Row(id:2,name:"b")]);ListStore.keep(db,t0+7300);check(ListStore.all(db).count==2 && ListStore.all(db)[0].date==t0+7300,"第二份")
 check((try! fm.attributesOfItem(atPath:ListStore.all(db)[0].file.path)[.posixPermissions] as! Int)==0o600,"权限")
 try! Data("[{\"id\":1,\"name\":\"a\"},{\"id\":\"坏\"},7,{\"id\":3,\"name\":\"c\"}]".utf8).write(to:db);var r=ListStore.load(db,Row.self,t0);check(r.from == .partial(2) && r.list.map(\.id)==[1,3],"坏几条")
 let cut=Data("[{\"id\":1,\"na".utf8);try! cut.write(to:db);r=ListStore.load(db,Row.self,t0+1);check(r.from == .backup(t0+7300) && r.list.count==2,"整个坏掉")
 let kept=try! fm.contentsOfDirectory(at:ListStore.folder(db),includingPropertiesForKeys:nil).filter{$0.lastPathComponent.hasPrefix("damaged")};check(kept.count==2 && kept.contains{(try? Data(contentsOf:$0))==cut},"原文件另存")
 for i in 0..<6{try! Data("x\(i)".utf8).write(to:db);_=ListStore.load(db,Row.self,t0+Double(10+i))};check(try! fm.contentsOfDirectory(atPath:ListStore.folder(db).path).filter{$0.hasPrefix("damaged")}.count==3,"坏文件最多三份")
 try! Data().write(to:db);check(ListStore.load(db,Row.self,t0).from == .backup(t0+7300),"变成空文件");try! fm.removeItem(at:db);check(ListStore.load(db,Row.self,t0).from == .backup(t0+7300),"文件没了")
 // 三十天每小时一份：最新六份，加七天里每天最后一份
 let days=(0..<720).map{t0+Double($0)*3600},gone=ListStore.extra(days,days.last!),left=days.filter{!gone.contains($0)};check((11...14).contains(left.count) && left.suffix(6)==days.suffix(6) && left.first!>=days.last!-7*86400,"留几份 \(left.count)")
 ListStore.clear(db);check(ListStore.load(db,Row.self,t0).from == .none,"删除备份");try! Data("bad".utf8).write(to:db);check(ListStore.load(db,Row.self,t0).from == .lost,"没有备份")
 check(Disk.missing(URL(fileURLWithPath:"/Volumes/不存在的盘 1/a/b"))=="不存在的盘 1" && Disk.missing(dir)==nil && Disk.missing(URL(fileURLWithPath:"/Volumes"))==nil,"硬盘");check(Disk.volume(dir.appendingPathComponent("no/such")) != nil && Disk.free("/")!>0,"剩余空间")
 let room=["a":Int64(1_000_000_000),"b":500_000_000];check(Disk.short(["a":900_000_000,"b":400_000_000],{room[$0]})==0 && Disk.short(["a":900_000_001],{room[$0]})==1 && Disk.short(["a":1,"b":600_000_000],{room[$0]})==200_000_000 && Disk.short([:],{room[$0]})==0 && Disk.short(["c":9],{room[$0]})==0 && Disk.short(["b":0],{_ in 0})==0,"差多少")
 // 字幕
 let srt="1\r\n00:00:01,000 --> 00:00:02,500 X1:0\r\n<i>你好</i>\r\nA & B\r\n\r\n2\r\n00:01:00,000 --> 00:01:01,000\r\n{x}\r\n",f=dir.appendingPathComponent("s.srt");try! srt.write(to:f,atomically:true,encoding:.utf8)
 let ass=Cue.convert(f,"ass",0.5)!;check(ass.contains("Dialogue: 0,0:00:01.50,0:00:03.00,Default,,0,0,0,,") && ass.contains("你好\\NA & B") && ass.contains("｛x｝"),ass);let g=dir.appendingPathComponent("s.ass");try! ass.write(to:g,atomically:true,encoding:.utf8)
 let back=Cue.load(g);check(back.count==2 && back[0].from==1.5 && back[0].text=="你好\nA & B","\(back)");let v=Cue.convert(g,"vtt",-0.5)!;check(v.hasPrefix("WEBVTT\n\n00:00:01.000 --> 00:00:02.500\n") && v.contains("A &amp; B"),v);let w=dir.appendingPathComponent("s.vtt");try! v.write(to:w,atomically:true,encoding:.utf8);check(Cue.load(w).count==2 && Cue.load(w)[0].text=="你好\nA & B","读回 VTT \(Cue.load(w))")
 let moved=Cue.convert(f,"srt",-1.5)!;check(moved.contains("00:00:00,000 --> 00:00:01,000 X1:0") && moved.contains("<i>你好</i>") && moved.contains("00:00:58,500 --> 00:00:59,500"),moved)
 let own=ass+"Dialogue: 0,0:00:09.00,0:00:10.00,Mine,,0,0,0,,{\\pos(1,2)}a, b\n";try! own.write(to:g,atomically:true,encoding:.utf8);check(Cue.convert(g,"ass",1)!.contains("Dialogue: 0,0:00:10.00,0:00:11.00,Mine,,0,0,0,,{\\pos(1,2)}a, b"),"保留样式");check(Cue.convert(g,"srt",0)!.contains("a, b"),"逗号")
 let odd=dir.appendingPathComponent("odd.srt");for t in ["99999999999999999999:00:00,000","nan:00:01","inf:00:01"]{try! ("1\n00:00:01,000 --> "+t+"\nx\n").write(to:odd,atomically:true,encoding:.utf8);for e in ["srt","vtt","ass"]{_=Cue.convert(odd,e,1)}}
check(Cue.convert(f,"vtt",-3600)==nil && Cue.convert(dir.appendingPathComponent("none.srt"),"ass",0)==nil,"没有可用的")
 let sc=Cue.scenes([Cue(from:1,to:4,text:"a"),Cue(from:2,to:3,text:"b"),Cue(from:4,to:5,text:"a")]);check(sc.map(\.text)==["","a","a\nb","a"] && sc.last!.to==5 && sc[2].from==2,"\(sc)")
 // 剪辑
 let log="[silencedetect @ 0x1] silence_start: -0.01\n[x] silence_end: 1.5 | silence_duration: 1.51\n[x] silence_start: 4\n[x] silence_end: 6 | silence_duration: 2\n[x] silence_start: 9\n";let q=Edit.silences(log,10);check(q.count==3 && q[0]==(0,1.5) && q[2]==(9,10),"\(q)")
 let k=Edit.keep(q,10,10,pad:0);check(k.count==2 && k[0]==(15,40) && k[1]==(60,90),"\(k)");check(Edit.keep([],3,10).count==1 && Edit.keep([(0,3)],3,10).isEmpty,"全留或全静")
 check(Edit(turn:90,flip:true,shape:"9:16").filters.count==3 && Edit().empty && !Edit(quiet:true).picture,"滤镜")
 // 聊天
 let y="{\"replayChatItemAction\":{\"videoOffsetTimeMsec\":\"5000\",\"actions\":[{\"addChatItemAction\":{\"item\":{\"liveChatTextMessageRenderer\":{\"authorName\":{\"simpleText\":\"甲\"},\"message\":{\"runs\":[{\"text\":\"hi \"},{\"emoji\":{\"shortcuts\":[\":ok:\"]}}]}}}}}]}}\nbad\n{\"replayChatItemAction\":{\"videoOffsetTimeMsec\":\"1000\",\"actions\":[{\"addChatItemAction\":{\"item\":{\"liveChatPaidMessageRenderer\":{\"purchaseAmountText\":{\"simpleText\":\"$5\"},\"authorName\":{\"simpleText\":\"乙\"}}}}}]}}"
 let c=Chat.read(Data(y.utf8));check(c==[Chat.Line(at:1,by:"乙",text:"[$5]"),Chat.Line(at:5,by:"甲",text:"hi :ok:")],"\(c)");check(Chat.plain(c)=="[0:00:01] 乙: [$5]\n[0:00:05] 甲: hi :ok:\n",Chat.plain(c))
 let tw=Chat.read(Data("[{\"contentOffsetSeconds\":3661,\"commenter\":{\"displayName\":\"丙\"},\"message\":{\"fragments\":[{\"text\":\"a\"},{\"text\":\"b\"}]}},{\"contentOffsetSeconds\":2,\"commenter\":null,\"message\":{\"fragments\":[{\"text\":\"c\"}]}}]".utf8));check(tw.map(\.text)==["c","ab"] && Chat.plain(tw).hasSuffix("[1:01:01] 丙: ab\n"),"\(tw)");check(Chat.read(Data("{}".utf8)).isEmpty && Chat.read(Data()).isEmpty,"空")
 print("ok")
}else{
 let ff=URL(fileURLWithPath:a[2]),f=URL(fileURLWithPath:a[3])
 do{if a[1]=="burn"{print(try FileTools.burn(f,Cue.load(URL(fileURLWithPath:a[4])),ff).path)}else{var e=Edit();for x in a[4...]{switch x{case "quiet":e.quiet=true;case "clean":e.clean=true;case "flip":e.flip=true;default:if let n=Int(x){e.turn=n}else{e.shape=x}}};print(try FileTools.edit(f,e,ff).path)}}catch{print("ERR",error.localizedDescription)}
}
'''
with tempfile.TemporaryDirectory(prefix='flux-keep-') as d:
    d=Path(os.path.realpath(d));(d/'main.swift').write_text(MAIN);(d/'db').mkdir()
    b=subprocess.Popen(['swiftc','-module-cache-path',d/'cache',*[G/'Source'/n for n in('tools.swift','clips.swift','rules.swift','convert.swift','keep.swift','cues.swift')],d/'main.swift','-o',d/'t'],env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools'))
    make=lambda *x:subprocess.run([FF,'-v','error',*map(str,x)],check=True)
    # 0–2 秒和 5–7 秒有声音，中间三秒安静。画面左上角亮度随时间变，用来核对声音和画面对得上
    make('-f','lavfi','-i','testsrc2=s=1280x720:r=30:d=8','-f','lavfi','-i',"aevalsrc='0.4*sin(2*PI*440*t)*(lt(t,2)+between(t,5,7))+0.0004*random(0)':d=8:s=44100",'-c:v','libx264','-preset','ultrafast','-c:a','aac',d/'talk.mp4')
    make('-f','lavfi','-i','color=c=gray:s=640x360:r=25:d=4','-f','lavfi','-i','sine=d=4','-c:v','libx264','-c:a','aac',d/'plain.mp4');make('-i',d/'talk.mp4','-vn','-c:a','libmp3lame',d/'talk.mp3');make('-f','lavfi','-i','testsrc=s=320x180:d=2','-c:v','libx264',d/'mute.mp4')
    (d/'a.srt').write_text('1\n00:00:01,000 --> 00:00:03,000\n中文 English العربية\n第二行\n');src=(d/'talk.mp4').read_bytes();assert b.wait()==0
    def go(*x):
        r=subprocess.run([d/'t',*map(str,x)],capture_output=True,text=True,timeout=200);return r.stdout.strip() or r.stderr
    look=lambda f:subprocess.run([FF,'-hide_banner','-i',f],capture_output=True,text=True).stderr
    def long(f):m=re.search(r'Duration: 0?(\d+):(\d+):([\d.]+)',look(f));return int(m[1])*3600+int(m[2])*60+float(m[3])
    # 指定时刻、指定区域里白点的多少
    def white(f,t,crop):
        r=subprocess.run([FF,'-v','error','-ss',str(t),'-i',f,'-frames:v','1','-vf','crop='+crop,'-f','rawvideo','-pix_fmt','gray','-'],capture_output=True).stdout;return sum(x>200 for x in r)/max(1,len(r))
    assert go('pure',d/'db')=='ok',go('pure',d/'db')
    with ThreadPoolExecutor(3) as P:
        j=dict(burn=P.submit(go,'burn',A,d/'plain.mp4',d/'a.srt'),quiet=P.submit(go,'edit',A,d/'talk.mp4','quiet'),audio=P.submit(go,'edit',A,d/'talk.mp3','quiet','clean'));j={k:v.result() for k,v in j.items()}
        o=j['burn'];low='iw:ih*0.35:0:ih*0.65';assert o==str(d/'1-plain.mp4') and white(o,2,low)>.01 and white(o,.5,low)==0 and white(o,3.5,low)==0 and white(o,2,'iw:ih*0.4:0:0')==0 and 'Audio: aac' in look(o) and abs(long(o)-4)<.15,(o,look(o))
        o=j['quiet'];r=look(o);assert 'h264' in r and '1280x720' in r and 4.2<long(o)<5.2,(o,r)
        # 留下的画面要连着声音走：剪掉后的总时长里，声音和画面相差不超过 60 毫秒
        n=[float(subprocess.run([FF,'-v','error','-i',o,'-map',m,'-c','copy','-progress','-','-f','null','-'],capture_output=True,text=True).stdout.rsplit('out_time_us=',1)[1].split()[0])/1e6 for m in('0:v','0:a')];assert abs(n[0]-n[1])<.06,n
        o=j['audio'];assert o.endswith('/1-talk.mp3') and 4.2<long(o)<5.2,(o,look(o))
        k=dict(shape=P.submit(go,'edit',A,d/'talk.mp4','9:16','90'),clean=P.submit(go,'edit',A,d/'talk.mp4','clean'),mute=P.submit(go,'edit',A,d/'mute.mp4','quiet'));k={x:v.result() for x,v in k.items()}
    # 先转向再裁：720x1280 裁成 9:16 正好不变
    assert re.search(r'720x1280',look(k['shape'])),look(k['shape']);assert '1280x720' in look(k['clean']) and abs(long(k['clean'])-8)<.1 and k['mute']=='ERR 没有可保存的声音',k
    o=go('edit',A,d/'mute.mp4','1:1','flip');assert '180x180' in look(o),look(o)
    (d/'bad.mp4').write_bytes(b'x'*9999);assert go('edit',A,d/'bad.mp4','90').startswith('ERR') and go('burn',A,d/'bad.mp4',d/'a.srt').startswith('ERR')
    make('-f','lavfi','-i','testsrc=s=320x180:d=1','-c:v','libx265','-color_trc','smpte2084','-color_primaries','bt2020','-colorspace','bt2020nc','-x265-params','log-level=none:transfer=smpte2084:colorprim=bt2020:colormatrix=bt2020nc','-pix_fmt','yuv420p10le',d/'hdr.mp4') if 'libx265' in subprocess.run([FF,'-hide_banner','-encoders'],capture_output=True,text=True).stdout else None
    if (d/'hdr.mp4').exists():assert go('edit',A,d/'hdr.mp4','90')=='ERR HDR 视频不能这样处理，颜色会变'
    assert (d/'talk.mp4').read_bytes()==src and not list(d.glob('.*'))
print('PASS 列表备份、磁盘、字幕、剪辑和聊天')
