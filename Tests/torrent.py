# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""BT 下载：种子和磁力链接的解析（含损坏和恶意内容），用本地追踪服务器和做种端走完选文件、暂停、续传、收尾。不连接外部网络。"""
import base64,hashlib,http.server,json,os,plistlib,random,re,socket,subprocess,tempfile,threading,time,urllib.parse,uuid
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=Path(os.environ.get('FLUX_TEST_APP') or G/'DownloadManager.app').resolve()/'Contents';ARIA=A/'MacOS/aria2c'
def enc(x):
    if isinstance(x,int):return b'i%de'%x
    if isinstance(x,str):x=x.encode()
    if isinstance(x,bytes):return b'%d:'%len(x)+x
    if isinstance(x,list):return b'l'+b''.join(map(enc,x))+b'e'
    return b'd'+b''.join(enc(k)+enc(v) for k,v in sorted(x.items()))+b'e'
class Tracker(http.server.BaseHTTPRequestHandler):
    peers={}
    def do_GET(s):
        q=dict(p.split('=',1) for p in urllib.parse.urlsplit(s.path).query.split('&') if '=' in p);h=Tracker.peers.setdefault(q['info_hash'],set())
        b=enc({'interval':5,'min interval':2,'peers':b''.join(socket.inet_aton('127.0.0.1')+int(x).to_bytes(2,'big') for x in h if x!=q['port'])});h.add(q['port'])
        s.send_response(200);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
    def log_message(*a):pass
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),Tracker);threading.Thread(target=srv.serve_forever,daemon=True).start();TR=f'http://127.0.0.1:{srv.server_port}/announce'
def info(name,files,L=65536,**k):
    d=b''.join(b for _,b in files);return dict({'name':name,'piece length':L,'pieces':b''.join(hashlib.sha1(d[i:i+L]).digest() for i in range(0,len(d),L)),'files':[{'length':len(b),'path':n.split('/')} for n,b in files]},**k)
MAIN='''import Foundation
for l in String(decoding:FileHandle.standardInput.readDataToEndOfFile(),as:UTF8.self).split(separator:"\\n"){let p=l.split(separator:" ",maxSplits:1).map(String.init)+[""]
 switch p[0]{
 case "t":if let t=Torrent(Data(base64Encoded:p[1])!){print(t.hash,t.name,t.files.map{"\\($0.path)=\\($0.size)\\($0.pad ? "p":"")"}.joined(separator:","),t.secret,t.trackers.count,t.link)}else{print("nil")}
 case "m":print(Magnet(p[1]).map{$0.url.absoluteString+" "+($0.name ?? "-")} ?? "nil")
 case "r":print(Aria.ranges(p[1].split(separator:",").map{Int($0)!}))
 case "u":let n=Torrent.name(URL(string:p[1])!);print(n.utf8.count,n.suffix(8))
 case "s":print(Torrent.stem(p[1]))
 case "n":let n=Torrent.fit(Torrent.fileName(p[1]),230);print(n.utf8.count,n.suffix(5))
 default:print(Aria.progress(p[1]).map{"\\($0)"} ?? "nil")}}
'''
with tempfile.TemporaryDirectory(prefix='flux-bt-') as d:
    d=Path(os.path.realpath(d));(d/'main.swift').write_text(MAIN);env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools')
    build=subprocess.Popen(['swiftc','-module-cache-path',d/'cache',G/'Source/torrent.swift',d/'main.swift','-o',d/'parse'],env=env)
    files=[('a.bin',os.urandom(3<<20)),('子目录/b.bin',os.urandom(12<<20)),('c.txt',b'hello'*1000)];body=info('Pack 包',files,private=1);T=enc({'announce':TR,'info':body});HASH=hashlib.sha1(enc(body)).hexdigest()
    seed=d/'seed'/'Pack 包'
    for n,b in files:(seed/n).parent.mkdir(parents=True,exist_ok=True);(seed/n).write_bytes(b)
    (d/'p.torrent').write_bytes(T)
    s=subprocess.Popen([ARIA,'--no-conf','--enable-dht=false','-V','--seed-ratio=0','--listen-port=17101-17110','--max-overall-upload-limit=2M','--dir',d/'seed',d/'p.torrent'],stdout=subprocess.DEVNULL)
    h=d/'home';R=h/'Library/Application Support/FluxLocal';out=d/'out';out.mkdir();I=str(uuid.uuid4()).upper();(R/I).mkdir(parents=True);(R/I/'meta.torrent').write_bytes(T)
    day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1];(R/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day)));(R/'settings.json').write_text(json.dumps(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=True,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(out),extensions='zip',progressView='不显示',btSeed=1.0,btUpload=5000)))
    row=dict(id=I,url='magnet:?xt=urn:btih:'+HASH,name='x',count=1,done=0,total=len(files[1][1])+len(files[2][1]),speed=0,state='等待中',folder=out.as_uri()+'/',torrent=True,select=[2,3],queued=False)
    (R/'items.json').write_text(json.dumps([row]))
    def start():return subprocess.Popen([A/'MacOS/DownloadManager'],env=dict(HOME=str(h),CFFIXED_USER_HOME=str(h),PATH='/usr/bin:/bin'),stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    def got():
        try:return json.loads((R/'items.json').read_text())[0]
        except (ValueError,OSError):return {}
    def wait(f,why,n=250):
        for _ in range(n):
            if f():return
            time.sleep(.2)
        raise AssertionError((why,got(),[str(p.relative_to(d)) for p in R.rglob('*') if I in str(p)][:20]))
    held=lambda:sum(p.stat().st_blocks*512 for p in (R/I/'bt').rglob('*') if p.is_file())
    mine=lambda:subprocess.run(['pgrep','-f',str(R/I)],capture_output=True,text=True).stdout.split()
    p=start()
    try:
        wait(lambda:held()>3<<20,'没有开始下载')
        # 直接结束 Download Manager，aria2 应自己停下并留下断点
        p.kill();p.wait();wait(lambda:not mine(),'Download Manager 结束后 aria2 还在运行',100);assert list((R/I/'bt').glob('*.aria2')) and held()>3<<20
        x=got();x['state']='等待中';(R/'items.json').write_text(json.dumps([x]));p=start();wait(lambda:got().get('file'),'没有下载完成')
        # 完成后继续做种：原来的做种端退出，另一个下载端仍能取得完整文件；用户改动自己的文件不影响做种
        wait(lambda:got()['state']=='已完成 · 正在做种','没有做种');assert not got().get('active');s.terminate();s.wait();(out/'Pack 包/c.txt').write_bytes(b'mine')
        subprocess.run([ARIA,'--no-conf','--enable-dht=false','--seed-time=0','--select-file=2,3','--bt-stop-timeout=40','--listen-port=17121-17130','--dir',d/'peer',d/'p.torrent'],stdout=subprocess.DEVNULL,timeout=60)
        assert all((d/'peer/Pack 包'/n).read_bytes()==b for n,b in files[1:]),'做种端没有给出完整文件'
        (out/'Pack 包/c.txt').write_bytes(files[2][1]);wait(lambda:got()['state']=='已完成','达到分享率后没有停止',100);assert not list((R/'Seeds').glob('*')) and not subprocess.run(['pgrep','-f',str(R/'Seeds')],capture_output=True).stdout
    finally:
        if p.poll() is None:p.terminate();p.wait(10)
        s.terminate();s.wait()
    f=out/'Pack 包';assert urllib.parse.unquote(got()['file']).rstrip('/').endswith(str(f)) and got()['name']=='Pack 包' and got()['state']=='已完成'
    assert sorted(str(q.relative_to(f)) for q in f.rglob('*') if q.is_file())==sorted(['子目录/b.bin','c.txt']) and all((f/n).read_bytes()==b for n,b in files[1:])
    assert b'Download Manager' in subprocess.run(['xattr','-p','com.apple.quarantine',f/'c.txt'],capture_output=True).stdout and not (R/I).exists() and not (R/'dht.dat').exists()
    assert build.wait()==0
    ok=enc({'announce':TR,'announce-list':[[TR,'udp://t.example.org:80'],['file:///etc/x']],'info':info('n',[('a',b'1'*10),('.pad/6',b'0'*6)])})
    pad=info('n',[('a',b'1'*10),('.pad/6',b'0'*6)]);pad['files'][1]['attr']='p';one={'name':'../e\u202evil:1','length':5,'piece length':16384,'pieces':b'x'*20}
    bad=[b'',b'i1e',T[:-1],T+b'x',b'd4:infoi1ee',b'l'*5000,b'd4:infod4:name99999999999999:',enc({'info':dict(body,pieces=b'x'*20)}),enc({'info':info('n',[('../../x',b'1')])}),enc({'info':{'name':'n','length':-5,'piece length':1,'pieces':b'x'*20}}),enc({'info':{'name':'n','meta version':2,'piece length':16384,'file tree':{}}}),
     b'd4:infod4:name1:n4:name1:mee',enc({'info':dict(one,**{'length':1<<60})})]
    rnd=random.Random(1)
    for _ in range(300):
        q=bytearray(ok)
        for _ in range(3):q[rnd.randrange(len(q))]=rnd.randrange(256)
        bad.append(bytes(q))
    b32=base64.b32encode(bytes.fromhex(HASH)).decode()
    tests=[('t',base64.b64encode(x).decode()) for x in(T,ok,enc({'info':pad}),enc({'info':one}),*bad)]+[('m',x) for x in(f'magnet:?xt=urn:btih:{HASH.upper()}&dn=A%2FB+c&tr=udp%3A%2F%2Fa.example%3A1%2Fx&tr=file%3A%2F%2F%2Fetc&xs=http%3A%2F%2Fevil%2F',f'magnet:?xt=urn:btih:{b32}','magnet:?xt=urn:btih:123','magnet:?dn=x','http://x/')]+[('r','3,1,2,7,9,10'),('r','5'),('p','[#2089b0 400000B/34000000B(1%) CN:12 SD:1 DL:115700B]'),('p','[#2089b0 SEED(0.0) CN:0 SD:0]'),('p','x'),('n','长'*90+'.html'),('n','a.zip')]
    tests+=[('u','https://a.example/'+urllib.parse.quote('长'*100+'.tar.gz')),('u','https://a.example/w/File:a.b'),('u','https://a.example/'),('u','https://a.example/.env'),('s','第1.5集'),('s','S01.My.Show'),('s','片.MP4')]
    r=subprocess.run([d/'parse'],input='\n'.join(a+' '+b for a,b in tests),capture_output=True,text=True);assert r.returncode==0,r.stderr[-500:];o=r.stdout.split('\n')
    assert o[0]==f'{HASH} Pack 包 a.bin=3145728,子目录/b.bin=12582912,c.txt=5000 true 1 magnet:?xt=urn:btih:{HASH}&dn=Pack%20%E5%8C%85',o[0]
    assert ' false 2 ' in o[1] and 'tr=udp' in o[1] and '.pad/6=6p' in o[2] and ' .._evil_1 ' in o[3].replace('torrent','') and '\u202e' not in o[3],o[1:4]
    assert o[4:4+13]==['nil']*13,o[4:17]
    e=o[4+len(bad):]
    assert e[0]==f'magnet:?xt=urn:btih:{HASH}&dn=A_B%20c&tr=udp%3A%2F%2Fa.example%3A1%2Fx A_B c' and e[1].startswith(f'magnet:?xt=urn:btih:{HASH} ') and e[2:5]==['nil']*3,e[:5]
    assert e[5:7]==['1-3,7,9-10','5'] and e[7].startswith('(done: 400000, total: 34000000, peers: 12') and e[8:10]==['nil','nil'],e[5:]
    # 太长的名字截短，扩展名还在
    assert e[10]=='200 .html' and e[11]=='5 a.zip',e[10:]
    assert e[12:19]==['199 长.tar.gz','8 File_a.b','8 download','8 download','第1.5集','S01.My.Show','片'],e[12:]
print('PASS BT 下载：解析、选文件、断点续传和收尾')
