# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""ZIP 里选文件、制作种子、搬运任务、章节、无损声音、字幕读取。编译小段源代码单独运行，不启动应用。"""
import hashlib,http.server,json,os,re,shutil,struct,subprocess,sys,tarfile,tempfile,threading,time,zipfile
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';L=G/'Source/listing.py';OUR=A/'MacOS/ffmpeg'
FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要 ffmpeg：brew install ffmpeg')
def call(job,code=0):
    r=subprocess.run([sys.executable,'-I','-B',L],input=json.dumps(job)+'\n',capture_output=True,text=True,timeout=40);assert r.returncode==code,(job,r);return json.loads(r.stdout.splitlines()[-1]) if r.stdout else {}
sent=[0];tag=['"a"'];plain=[False];cut=[0]
class H(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def do_GET(s):
        b=(D/'a.zip').read_bytes();m=re.fullmatch(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '')
        if plain[0] or not m:s.send_response(200);s.send_header('Content-Length',str(len(b)));s.end_headers();return
        a,e=int(m[1]),min(len(b),int(m[2])+1 if m[2] else len(b));s.send_response(206);s.send_header('ETag',tag[0]);s.send_header('Content-Range',f'bytes {a}-{e-1}/{len(b)}');s.send_header('Content-Length',str(e-a));s.end_headers()
        if cut[0] and e-a>cut[0]:e=a+cut[0];cut[0]=0
        sent[0]+=e-a
        try:s.wfile.write(b[a:e])
        except OSError:pass
MAIN='''
let a=CommandLine.arguments,u=URL(fileURLWithPath:a[2]),ff=URL(fileURLWithPath:a[3])
do{switch a[1]{
case "torrent":
 let d=try Maker.make(u,a[4].split(separator:" ").map(String.init),a[5]=="1"){_ in true};let t=Torrent(d)!;try d.write(to:ff);print(t.hash,t.files.map{"\\($0.path)=\\($0.size)"}.joined(separator:"|"),t.secret,t.trackers.count)
case "sound":print(try FileTools.sound(a[4],u,ff).path)
case "split":print(try FileTools.split(u,FileTools.chapters(u,ff),ff).path)
case "cues":print(Cue.srt(Cue.read(try String(contentsOf:u,encoding:.utf8))))
case "args":for c in ["","h264","hevc","av1"]{var v=VideoOptions();v.codec=c.isEmpty ? nil:c;v.cap=c=="hevc" ? 1080:nil;print(v.args(nil))}
case "pack":let l=try JSONDecoder().decode([Item].self,from:Data(contentsOf:ff));try Moving.pack(l.filter(Moving.movable),u)
default:for (x,d) in try Moving.open(u,[UUID(uuidString:a[4])!]){print(String(decoding:try JSONEncoder().encode(x),as:UTF8.self));print(((try? fm.subpathsOfDirectory(atPath:d.path)) ?? []).sorted().joined(separator:"|"))}
}}catch{print("ERR",error.localizedDescription)}
'''
def part(f,a,b):s=(G/'Source'/f).read_text();i=s.index(a);return s[i:s.index(b,i)]
with tempfile.TemporaryDirectory(prefix='flux-collect-') as t:
    D=Path(os.path.realpath(t));big=os.urandom(3<<20);text=('行 '*200000).encode()
    with zipfile.ZipFile(D/'a.zip','w') as z:
        z.writestr('夹/大.bin',big,zipfile.ZIP_STORED);z.writestr('夹/字.txt',text,zipfile.ZIP_DEFLATED);z.writestr('../../x',b'bad');z.writestr('dir/',b'')
        with z.open(zipfile.ZipInfo('z64.txt'),'w',force_zip64=True) as f:f.write(b'zip64')
        z.writestr('empty',b'');z.comment=b'c'*300
    v=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=v.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{v.server_port}/%E5%8C%85.zip'
    r=call(dict(url=U));f={x['path']:x for x in r['files']};assert r['title']=='包' and {k:x['size'] for k,x in f.items()}=={'夹/大.bin':len(big),'夹/字.txt':len(text),'x':3,'z64.txt':5,'empty':0},r
    assert sent[0]<200000,'列目录时不该下载整个文件'
    for k,b in(('夹/字.txt',text),('z64.txt',b'zip64'),('empty',b'')):call(dict(url=U,part=str(D/'p'),zip=f[k]['zip']));assert (D/'p').read_bytes()==b and not list(D.glob('p.z*'));(D/'p').unlink()
    # 断线后自动接着取，不重复下载
    sent[0]=0;cut[0]=1<<20;call(dict(url=U,part=str(D/'p'),zip=f['夹/大.bin']['zip']));assert (D/'p').read_bytes()==big and sent[0]<len(big)+1000
    # 停止后再继续；网站换了文件就重来，内容对不上时报错
    (D/'q.z').write_bytes(big[:2<<20]);n=(D/'a.zip').stat().st_size;(D/'q.z.tag').write_text(f'{n} {f["夹/大.bin"]["zip"][0]} "a"');sent[0]=0;call(dict(url=U,part=str(D/'q'),zip=f['夹/大.bin']['zip']));assert (D/'q').read_bytes()==big and sent[0]<1.1*(1<<20)
    (D/'q.z').write_bytes(b'0'*100);(D/'q.z.tag').write_text('old');call(dict(url=U,part=str(D/'q'),zip=f['夹/大.bin']['zip']));assert (D/'q').read_bytes()==big
    bad=list(f['夹/大.bin']['zip']);bad[3]^=1;assert call(dict(url=U,part=str(D/'w'),zip=bad),3)=={'error':'other'} and not (D/'w').exists()
    plain[0]=True;assert call(dict(url=U),3)=={'error':'range'}
    # 编译
    stub='''import Foundation
let fm=FileManager.default,root=URL(fileURLWithPath:ProcessInfo.processInfo.environment["R"]!),downloads=root
func size(_ u:URL)->Int64{((try? fm.attributesOfItem(atPath:u.path))?[.size] as? NSNumber)?.int64Value ?? 0}
func classify(_ s:String)->String{"常规"}
func bytes(_ n:Int64)->String{String(n)}
struct Tracks:Codable,Hashable{var video:[URL]=[]}
struct Cut:Codable,Hashable{var pattern:String,first:String?}
struct Row:Codable{var id:UUID}
enum Lost{static var gone=Set<UUID>(),note=""}
'''+part('main.swift','struct Item: Codable','\n}\n')+'\n}\n'
    (D/'main.swift').write_text(stub+part('collect.swift','enum Moving{','extension Model{')+MAIN);X=D/'tool'
    subprocess.run(['swiftc','-module-cache-path',G/'build/cache',*[G/'Source'/n for n in('tools.swift','clips.swift','rules.swift','torrent.swift','keep.swift','calc.swift')],D/'main.swift','-o',X],check=True)
    go=lambda *a:subprocess.run([X,*map(str,a)],capture_output=True,text=True,timeout=60,env=dict(os.environ,R=str(D/'root'))).stdout.strip();(D/'root').mkdir()
    # 种子：aria2 能读取，并确认内容完整
    w=D/'分享';(w/'子').mkdir(parents=True);(w/'子/b.bin').write_bytes(big);(w/'a.txt').write_text('hi');(w/'.DS_Store').write_text('x');(w/'l').symlink_to('/etc/hosts')
    o=go('torrent',w,D/'t.torrent','http://t.example/a udp://u.example:1/b','0');assert ' a.txt=2|子/b.bin=%d false 2'%len(big) in o,o
    r=subprocess.run([A/'MacOS/aria2c','--no-conf','--enable-dht=false','--dir',D,'--check-integrity=true','--seed-time=0','--bt-stop-timeout=3',D/'t.torrent'],capture_output=True,text=True,timeout=30,env=dict(PATH='/usr/bin:/bin',HOME=t));assert r.returncode==0,r.stdout[-600:]
    assert go('torrent',w/'a.txt',D/'s.torrent','http://t.example/a','1').endswith(' a.txt=2 true 1') and go('torrent',D/'none',D/'n','','0').startswith('ERR')
    # 声音和章节
    (D/'meta').write_text(';FFMETADATA1\n'+''.join(f'[CHAPTER]\nTIMEBASE=1/1\nSTART={i*2}\nEND={i*2+2}\ntitle={n}\n' for i,n in enumerate(('开头','a/b: c',''))))
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=d=6:r=10','-f','lavfi','-i','sine=d=6','-i',D/'meta','-map_metadata','2','-c:v','libx264','-g','5','-c:a','aac',D/'v.mp4'],check=True)
    look=lambda p:subprocess.run([OUR,'-hide_banner','-i',p],capture_output=True,text=True).stderr
    for k,c in(('flac','flac'),('opus','opus'),('m4a','aac'),('mp3','mp3')):p=go('sound',D/'v.mp4',OUR,k);assert p==str(D/f'v.{k}') and 'Audio: '+c in look(p) and '00:00:06' in look(p),(k,p,look(p)[-500:])
    p=go('sound',D/'v.opus',OUR,'opus');assert p.endswith('1-v.opus') and 'Audio: opus' in look(p)
    p=Path(go('split',D/'v.mp4',OUR));names=sorted(x.name for x in p.iterdir());assert names==['01 开头.mp4','02 a_b_ c.mp4','03.mp4'],names
    for n in names:e=look(p/n);assert re.search(r'Duration: 00:00:0[12]\.',e) and 'Video: h264' in e and 'Audio: aac' in e and 'Chapter' not in e,e
    assert go('split',p/'03.mp4',OUR).startswith('ERR')
    # 字幕
    (D/'c.vtt').write_text('WEBVTT\n\nNOTE x\n\n1\n00:01.500 --> 00:03.000 align:start\n<i>Hello</i> &amp;\nworld\n\n01:00:00.000 --> 01:00:01.000\nend\n',newline='\r\n');assert go('cues',D/'c.vtt',OUR)=='1\n00:00:01,500 --> 00:00:03,000\nHello &\nworld\n\n2\n01:00:00,000 --> 01:00:01,000\nend'
    assert go('args','x','x').splitlines()==['[]','["-S", "vcodec:h264"]','["-S", "vcodec:h265,res:1080"]','["-S", "vcodec:av01"]']
    # 搬运：不带登录信息，不收恶意内容
    I=lambda n,**k:dict(dict(id=str(n)*8+'-0000-4000-8000-000000000000',url='http://a.example/f.bin',name='f.bin',count=8,total=9,done=5,speed=1,state='下载中'),**k)
    d=D/'root'/I(1)['id'];d.mkdir();[(d/n).write_text(n) for n in('payload','ranges.json','head','session.json','cookies.txt')]
    (D/'l.json').write_text(json.dumps([I(1,tempRoot=str(D/'root'),scheduled=0),I(2,browser=True),I(3,file='file:///x')]));m=D/'m.dmtasks';assert go('pack',m,D/'l.json')=='';assert sorted(x for x in tarfile.open(m).getnames() if x.count('/')>1)==[f'./{I(1)["id"]}/payload',f'./{I(1)["id"]}/ranges.json']
    o=go('open',m,'x',I(9)['id']).splitlines();x=json.loads(o[0]);assert len(o)==2 and x['id']==I(1)['id'] and x['state']=='已暂停' and x['done']==5 and 'tempRoot' not in x and o[1]=='payload|ranges.json',o
    assert json.loads(go('open',m,'x',I(1)['id']).splitlines()[0])['id']!=I(1)['id']
    def evil(rows,more=()):
        with tarfile.open(m,'w') as z:
            (D/'tasks.json').write_text(json.dumps(rows));z.add(D/'tasks.json','tasks.json')
            for n,k in more:
                i=tarfile.TarInfo(n);
                if k:i.type=tarfile.SYMTYPE;i.linkname=k
                z.addfile(i)
        return go('open',m,'x',I(9)['id'])
    for bad in(dict(url='file:///etc/passwd'),dict(name='../x'),dict(name='.x'),dict(url='http://u:p@a.example/'),dict(sessionSource=True),dict(zip=[1])):assert evil([I(1,**bad)]).startswith('ERR'),bad
    assert evil([I(1)],[(I(1)['id']+'/payload','/etc/hosts')]).startswith('ERR') and evil([I(1,referer='http://a\nX: y',mirrors=['file:///x'])]).count('referer')==0
    o=evil([I(1)],[(I(1)['id']+'/session.json',None),(I(1)['id']+'/part0',None)]);assert o.splitlines()[1]=='part0',o
    assert not [p for p in(D/'root').glob('Move-*') if not (p/'tasks.json').exists()]
print('PASS ZIP 选文件、种子、声音、章节、字幕和搬运')
