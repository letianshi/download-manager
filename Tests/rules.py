# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""自动命名、订阅、重试、统计、字幕分行，以及读取订阅和带密码的压缩包。编译 Source/rules.swift 单独运行，只用本机服务器。"""
import http.server,json,os,subprocess,tempfile,threading
from pathlib import Path
G=Path(__file__).resolve().parents[1];R=G/'MacDownloadManager.app/Contents/Resources';PY=R/'python/bin/python3'
MAIN='''import Foundation
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
var utc=DateComponents();utc.year=2026;utc.month=3;utc.day=9;utc.hour=12;let day=Calendar.current.date(from:utc)!
var n=NameRule();let base=URL(fileURLWithPath:"/d/")
check(n.name("a.mp4",site:"s",type:"t",day)=="a.mp4" && n.folder(base,name:"a",site:"s",type:"t",day)==base,"关闭时不改")
n.on=true;n.file="{date} {site} {name}";n.sub="{type}/{year}-{month}/../{site}"
check(n.name("a.mp4",site:"x.org",type:"t",day)=="2026-03-09 x.org a.mp4","文件名")
check(n.folder(base,name:"a.mp4",site:"x.org",type:"视频",day).path=="/d/视频/2026-03/x.org","子文件夹不能跳出")
n.file="{name}{nope}";check(n.name("{date}.zip",site:"",type:"",day)=="{date}{nope}.zip","不重复替换")
n.file="../{name}/x:y\\u{202e}";let odd=n.name("a.mp4",site:"",type:"",day);check(!odd.contains("/") && !odd.hasPrefix(".") && !odd.contains(":"),odd)
n.file="";check(n.name("a.mp4",site:"",type:"",day)=="a.mp4","空规则");n.file="{name}";check(n.name(String(repeating:"长",count:200)+".mp4",site:"",type:"",day).utf8.count<=190,"长度")
var f=Feed(url:URL(string:"https://a.example/")!,title:"t",words:"Swift -beta")
func e(_ i:Int,_ t:String)->Feed.Entry{Feed.Entry(id:"\\(i)",url:"https://a.example/\\(i)",title:t,video:false)}
check(f.take([e(3,"swift 3"),e(2,"Swift beta"),e(1,"swift 1")],first:1).map(\\.id)==["3"],"第一次");check(f.take([e(3,"swift 3"),e(1,"swift 1")],first:nil).isEmpty,"不重复")
check(f.take([e(5,"rust"),e(4,"New SWIFT"),e(3,"swift 3")],first:nil).map(\\.id)==["4"],"只要新的");check(f.take((10..<100).map{e($0,"swift")},first:nil).count==20,"一次最多 20 个")
check((try? JSONDecoder().decode(Feed.self,from:JSONEncoder().encode(f)))==f,"保存")
var r=Retry();let t0=Date();var gaps=[Double]();while r.next(t0,0,online:true){gaps.append(r.at.timeIntervalSince(t0))}
check(gaps==Retry.waits,"间隔");check(r.next(t0,5,online:true) && r.tries==1,"有进展重新计数");check(r.next(t0,5,online:false) && r.at > t0.addingTimeInterval(1e6),"断网时一直等")
check(Retry.worth("传输中断，已保留分段，请重试",online:true) && Retry.worth("下载失败 curl: (56) x",online:true) && !Retry.worth("curl: (23) x",online:true) && !Retry.worth("磁盘空间不足",online:false),"哪些错误重试")
var s=Totals();s.add("a",10,day);s.add("a",5,day);s.add("b",20,day.addingTimeInterval(-86400));s.add("c",1,day.addingTimeInterval(-500*86400))
check(s.recent(2,day).map(\\.bytes)==[20,15],"每天");check(s.sites.map(\\.site)==["b","a"] || s.sites.map(\\.site)==["b","a","c"],"网站");s.add("a",0,day);check(s.days.count==2,"旧数据清掉")
let c=Cue.split([Cue(from:0,to:1,text:"Hello "),Cue(from:1,to:2,text:"world."),Cue(from:2,to:3,text:"Next"),Cue(from:9,to:10,text:"later")])
check(c.map(\\.text)==["Hello world.","Next","later"],"\\(c)");check(Cue.srt([Cue(from:3661.5,to:3662,text:"x")])=="1\\n01:01:01,500 --> 01:01:02,000\\nx\\n","时间格式");print("ok")
'''
RSS=b'''<?xml version="1.0"?><rss version="2.0"><channel><title>Pod &amp; cast</title>
<item><title>Two</title><guid>g2</guid><enclosure url="/two.mp3?a=1&amp;b=2" type="audio/mpeg"/></item><item><title>One</title><guid>g1</guid><enclosure url="/one.mp3" type="audio/mpeg"/></item>
<item><title>No file</title><link>/page</link></item><item><title>Bad</title><enclosure url="file:///etc/passwd"/></item></channel></rss>'''
BOMB=b'<?xml version="1.0"?><!DOCTYPE x [<!ENTITY a "aaaaaaaaaa"><!ENTITY b "&a;&a;&a;&a;&a;&a;&a;&a;&a;&a;">]><rss><channel><title>&b;</title></channel></rss>'
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        b={'/feed':RSS,'/bomb':BOMB,'/page':b'<html><body>hi</body></html>'}.get(s.path)
        s.send_response(200 if b else 404);s.send_header('Content-Length',str(len(b or b'')));s.end_headers();s.wfile.write(b or b'')
    def log_message(*a):pass
def ask(name,text):return json.loads(subprocess.run([PY,'-I','-B',R/name],input=text.encode(),capture_output=True,timeout=60).stdout)
with tempfile.TemporaryDirectory(prefix='flux-rules-') as d:
    d=Path(os.path.realpath(d));(d/'main.swift').write_text(MAIN);env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools')
    build=subprocess.Popen(['swiftc','-module-cache-path',d/'cache',G/'Source/rules.swift',d/'main.swift','-o',d/'t'],env=env)
    srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}'
    x=ask('feeds.py',U+'/feed');assert x['title']=='Pod & cast' and [(e['title'],e['url']) for e in x['entries']]==[('Two',U+'/two.mp3?a=1&b=2'),('One',U+'/one.mp3')],x
    assert ask('feeds.py',U+'/page').get('page') and ask('feeds.py',U+'/none').get('error') and 'aaaaaaaaaaaaaaaaaaaa' not in json.dumps(ask('feeds.py',U+'/bomb'))
    src=d/'src';src.mkdir();(src/'文件.txt').write_text('secret'*1000);word='口 令 p"w'
    subprocess.run(['/usr/bin/tar','-c','-f',d/'aes.zip','--format','zip','--options','zip:encryption=aes256','--passphrase',word,'-C',src,'.'],check=True)
    subprocess.run(['/usr/bin/zip','-q','-r','-P',word,d/'old.zip','.'],cwd=src,check=True);subprocess.run(['/usr/bin/zip','-q','-r',d/'plain.zip','.'],cwd=src,check=True)
    for n,(pw,want) in enumerate([(['no',word],1),([word],0)]):
        for z in('aes','old'):
            to=d/f'{z}{n}';o=ask('unlock.py',json.dumps(dict(file=str(d/f'{z}.zip'),to=str(to),passwords=pw)));assert o=={'ok':want} and (to/'文件.txt').read_text()=='secret'*1000,(z,o)
    o=ask('unlock.py',json.dumps(dict(file=str(d/'plain.zip'),to=str(d/'plain'),passwords=[])));assert 'ok' in o and (d/'plain/文件.txt').exists(),o
    for z in('aes','old'):
        for pw in([],['bad','worse']):o=ask('unlock.py',json.dumps(dict(file=str(d/f'{z}.zip'),to=str(d/'no'),passwords=pw)));assert o=={'error':'password'} and not (d/'no').exists(),(z,pw,o)
    (d/'junk.zip').write_bytes(os.urandom(5000));o=ask('unlock.py',json.dumps(dict(file=str(d/'junk.zip'),to=str(d/'no'),passwords=['x'])));assert o.get('error') and not (d/'no').exists(),o
    assert build.wait()==0;r=subprocess.run([d/'t'],capture_output=True,text=True);assert r.stdout=='ok\n',r.stdout+r.stderr
print('PASS 自动命名、订阅、重试、统计、字幕分行和带密码的压缩包')
