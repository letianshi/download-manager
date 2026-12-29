# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""编号链接、Metalink、版本比较，以及压缩、GIF 和把字幕放进视频。编译需要的源文件单独运行，用应用自带的 FFmpeg。"""
import os,re,shutil,subprocess,sys,tempfile
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'MacDownloadManager.app/Contents/MacOS/ffmpeg';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN='''import Foundation
let a=CommandLine.arguments
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
if a[1]=="pure"{
 check(Series.expand("h/[08-11].jpg")==["h/08.jpg","h/09.jpg","h/10.jpg","h/11.jpg"] && Series.expand("[9-10]")==["9","10"],"编号");check(Series.expand("[a-c][1-2]")==["a1","a2","b1","b2","c1","c2"],"两组")
 for s in ["http://[::1]/a","x[5-2]","x[1-1001]","x[1-100][1-100]","x[a-Z]","x[]","x[1-99999999999999999999]"]{check(Series.expand(s)==[s],s)}
 check(Series.lines(" a[1-2] \\n\\nb\\r\\n")==["a1","a2","b"],"多行");check(Series.lines((0..<9).map{"\\($0)[1-900]"}.joined(separator:"\\n")).count==1000,"上限")
 let v4="""
 <?xml version="1.0"?><metalink xmlns="urn:ietf:params:xml:ns:metalink"><file name="../../etc/a.iso"><size>12</size><hash type="sha-1">\\(String(repeating:"1",count:40))</hash><hash type="sha-256">\\(String(repeating:"A",count:64))</hash><pieces length="4" type="sha-256"><hash>\\(String(repeating:"b",count:64))</hash></pieces><url priority="2">https://b.example/a.iso</url><url priority="1">https://a.example/a.iso?x=1&amp;y=2</url><url>file:///etc/passwd</url><url>https://u:p@c.example/a</url></file><file name="none"><url>ftp://x/y</url></file></metalink>
 """
 let f=Metalink.parse(Data(v4.utf8));check(f==[Metalink.File(name:"a.iso",size:12,sum:String(repeating:"a",count:64),urls:[URL(string:"https://a.example/a.iso?x=1&y=2")!,URL(string:"https://b.example/a.iso")!])],"\\(f)")
 let v3="<metalink version=\\"3.0\\"><files><file name=\\"b\\"><verification><hash type=\\"md5\\">\\(String(repeating:"2",count:32))</hash></verification><resources><url type=\\"http\\" preference=\\"10\\">http://low.example/b</url><url preference=\\"90\\">http://high.example/b</url></resources></file></files></metalink>"
 let g=Metalink.parse(Data(v3.utf8));check(g.count==1 && g[0].urls[0].host=="high.example" && g[0].sum?.count==32,"\\(g)")
 check(Metalink.parse(Data("<?xml version=\\"1.0\\"?><!DOCTYPE m [<!ENTITY a \\"http://x.example/a\\">]><metalink><file name=\\"a\\"><url>&a;</url></file></metalink>".utf8)).isEmpty && Metalink.parse(Data("<metalink><file".utf8)).isEmpty && Metalink.parse(Data()).isEmpty,"损坏或带实体")
 check(Release.newer("v0.26.0",than:"0.25.1") && Release.newer("1.0",than:"0.99.9") && Release.newer("0.25.10",than:"0.25.9") && !Release.newer("v0.25.1",than:"0.25.1") && !Release.newer("0.25",than:"0.25.1") && !Release.newer("beta",than:"0.1") && !Release.newer("9.9-x",than:"0.1") && !Release.newer("",than:"0.1"),"版本")
 print("ok")
}else{
 let ff=URL(fileURLWithPath:a[2]),f=URL(fileURLWithPath:a[3])
 do{switch a[1]{case "shrink":print(try FileTools.shrink(f,Int(a[4]),ff).path);case "gif":print(try FileTools.gif(f,Double(a[4])!,Double(a[5]),ff).path);default:print(try FileTools.embed(f,ff).path)}}catch{print("ERR",error.localizedDescription)}
}
'''
with tempfile.TemporaryDirectory(prefix='flux-convert-') as d:
    d=Path(os.path.realpath(d));(d/'main.swift').write_text(MAIN);p=(G/'Source/plus.swift').read_text();a=p.index('extension FileTools{');(d/'plus.swift').write_text('import Foundation\n'+p[a:p.index('\nextension Model{',a)])
    b=subprocess.Popen(['swiftc','-module-cache-path',d/'cache',G/'Source/tools.swift',G/'Source/rules.swift',d/'plus.swift',d/'main.swift','-o',d/'t'],env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools'))
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc2=s=1920x1080:r=30:d=4','-f','lavfi','-i','sine=d=4','-c:v','libx264','-crf','8','-preset','ultrafast','-c:a','aac',d/'片 a.mp4'],check=True);src=(d/'片 a.mp4').read_bytes();assert b.wait()==0
    go=lambda *x:subprocess.run([d/'t',*map(str,x)],capture_output=True,text=True,timeout=120).stdout.strip()
    look=lambda f:subprocess.run([FF,'-hide_banner','-i',f],capture_output=True,text=True).stderr
    assert go('pure')=='ok',go('pure')
    o=go('shrink',A,d/'片 a.mp4','-');r=look(o);assert o==str(d/'1-片 a.mp4') and 'hevc' in r and 'hvc1' in r and '1920x1080' in r and 'Audio: aac' in r and '00:00:04' in r and Path(o).stat().st_size<len(src),(o,r)
    o=go('shrink',A,d/'片 a.mp4',720);r=look(o);assert '1280x720' in r and 'hevc' in r,(o,r)
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc2=s=1280x720:d=2','-c:v','libx264','-crf','45',d/'tiny.mp4'],check=True);before=set(d.iterdir())
    o=go('shrink',A,d/'tiny.mp4','-');assert o=='ERR 压缩后没有变小，原文件已保留' and set(d.iterdir())==before,o
    (d/'bad.mp4').write_bytes(b'x'*9999);assert go('shrink',A,d/'bad.mp4','-').startswith('ERR') and go('gif',A,d/'bad.mp4',0,'-').startswith('ERR') and not list(d.glob('.*'))
    o=go('gif',A,d/'片 a.mp4',1,2.5);r=look(o);assert o.endswith('.gif') and '480x270' in r and re.search(r'Duration: 00:00:01\.[456]',r),(o,r)
    assert go('embed',A,d/'片 a.mp4')=='ERR 没有找到字幕'
    cue='1\n00:00:00,500 --> 00:00:02,000\n';(d/'片 a.zh-CN.srt').write_bytes((cue+'你好，这是一段用来识别编码的中文字幕\n').encode('gb18030'));(d/'片 a.en.vtt').write_text('WEBVTT\n\n00:00.500 --> 00:02.000\nHello\n');(d/'片 abc.srt').write_text(cue+'other\n')
    o=go('embed',A,d/'片 a.mp4');r=look(o);assert r.count('Subtitle: mov_text')==2 and '(eng)' in r and '(zho)' in r and 'h264' in r,(o,r)
    t=[subprocess.run([FF,'-v','error','-i',o,'-map',f'0:s:{i}','-f','srt','-'],capture_output=True,text=True).stdout for i in(0,1)];assert 'Hello' in t[0] and '你好，这是一段用来识别编码的中文字幕' in t[1],t
    assert (d/'片 a.mp4').read_bytes()==src and not list(d.glob('.*'))
print('PASS 编号链接、Metalink、版本比较、压缩、GIF 和字幕')
