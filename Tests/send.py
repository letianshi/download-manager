# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""自动上传：WebDAV（文件、文件夹、同名、登录失败、没有文件夹、空间不足、传到一半断开）和 SFTP（本机临时 sshd）。"""
import base64,http.server,json,os,shutil,socket,subprocess,sys,tempfile,threading,time,urllib.parse as U
from pathlib import Path
sys.dont_write_bytecode=True
G=Path(__file__).resolve().parents[1];L=G/'DownloadManager.app/Contents/Resources/listing.py'
def send(url,f,root='/tmp',code=0,**k):
    r=subprocess.run([sys.executable,'-I','-B',L],input=json.dumps(dict(dict(send=True,url=url,user='用户',password='密码',file=str(f),root=str(root)),**k))+'\n',capture_output=True,text=True,timeout=90);assert r.returncode==code,(url,r);return [json.loads(x) for x in r.stdout.splitlines()]
class Dav(http.server.BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def end(s,c):s.send_response(c);s.send_header('Content-Length','0');s.end_headers()
    def at(s,p=None):return D/U.unquote(U.urlsplit(p or s.path).path).strip('/')
    def go(s):
        ok=s.headers.get('Authorization')=='Basic '+base64.b64encode('用户:密码'.encode()).decode();n=int(s.headers.get('Content-Length') or 0);p=s.at()
        if s.command!='PUT':s.rfile.read(n)
        if not ok:return s.end(401)
        if s.command=='PROPFIND':return s.end(207 if p.exists() else 404)
        if s.command=='MKCOL':
            if p.exists():return s.end(405)
            p.mkdir();return s.end(201)
        if s.command=='DELETE':shutil.rmtree(p) if p.is_dir() else p.unlink(missing_ok=True);return s.end(204)
        if s.command=='MOVE':
            to=s.at(s.headers['Destination']);assert s.headers['Overwrite']=='F'
            if to.exists():return s.end(412)
            p.rename(to);return s.end(201)
        seen.append(p.name)
        if 'full' in str(p):s.end(507);s.wfile.flush();s.rfile.read(n);s.close_connection=True;return
        with open(p,'wb') as f:
            while n>0:
                d=s.rfile.read(min(n,1<<16));n-=len(d);f.write(d)
                if 'cut' in str(p) and f.tell()>1<<20:s.connection.close();return
        s.end(201)
    do_PROPFIND=do_MKCOL=do_PUT=do_MOVE=do_DELETE=go
seen=[]
with tempfile.TemporaryDirectory(prefix='flux-send-') as t:
    t=Path(os.path.realpath(t));D=t/'dav';(D/'in box').mkdir(parents=True);srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),Dav);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/in%20box'
    big=os.urandom(12<<20);f=t/'视频 #1?.mp4';f.write_bytes(big)
    r=send(B,f);assert r[-1]=={'done':'视频 #1?.mp4'} and all(x['size']==len(big) for x in r[:-1]) and (D/'in box/视频 #1?.mp4').read_bytes()==big and seen[0].startswith('.'),r
    assert send(B+'/',f)[-1]=={'done':'1-视频 #1?.mp4'},'同名不覆盖'
    d=t/'图 集';(d/'子').mkdir(parents=True);(d/'1.jpg').write_bytes(b'1');(d/'子/2 [x].jpg').write_bytes(b'22');(d/'.DS_Store').write_bytes(b'x');(d/'out').symlink_to('/etc')
    assert send(B,d)[-1]=={'done':'图 集'} and sorted(x.relative_to(D/'in box/图 集').as_posix() for x in (D/'in box/图 集').rglob('*'))==['1.jpg','子','子/2 [x].jpg']
    assert send(B,f,code=3,password='x')[-1]=={'error':'login'} and send(B+'x',f,code=3)[-1]=={'error':'missing'} and send(B,t/'no',code=3)[-1]=={'error':'gone'}
    for n,e in(('full.bin','full'),('cut.bin','network')):
        g=t/n;g.write_bytes(big);assert send(B,g,code=3)[-1]=={'error':e},n
    assert send('http://127.0.0.1:9/',f,code=3)[-1]=={'error':'network'}
    assert sorted(x.name for x in (D/'in box').iterdir())==['1-视频 #1?.mp4','图 集','视频 #1?.mp4'],'失败的不留下残余文件'
    # SFTP
    root=t/'root dir';root.mkdir();S=t/'share it';S.mkdir()
    for k in('host','me'):subprocess.run(['ssh-keygen','-q','-t','ed25519','-N','','-f',t/k],check=True)
    (t/'auth').write_text((t/'me.pub').read_text());s=socket.socket();s.bind(('127.0.0.1',0));port=s.getsockname()[1];s.close()
    (t/'conf').write_text(f'Port {port}\nListenAddress 127.0.0.1\nHostKey "{t/"host"}"\nAuthorizedKeysFile "{t/"auth"}"\nStrictModes no\nUsePAM no\nPasswordAuthentication no\nPidFile none\nSubsystem sftp internal-sftp\n')
    (root/'ssh_config').write_text(f'Host *\n IdentityFile "{t/"me"}"\n IdentitiesOnly yes\n');p=subprocess.Popen(['/usr/sbin/sshd','-D','-e','-f',t/'conf'],stderr=subprocess.DEVNULL)
    try:
        for _ in range(50):
            try:socket.create_connection(('127.0.0.1',port),1).close();break
            except OSError:time.sleep(.1)
        X=f'sftp://127.0.0.1:{port}{U.quote(str(S))}';o=dict(user='',password='')
        g=t/'a "b" *.bin';g.write_bytes(big);r=send(X,g,root,**o);assert r[-1]=={'done':g.name} and (S/g.name).read_bytes()==big,r
        assert send(X+'/',g,root,**o)[-1]=={'done':'1-'+g.name}
        assert send(X,d,root,**o)[-1]=={'done':'图 集'} and (S/'图 集/子/2 [x].jpg').read_bytes()==b'22' and not (S/'图 集/out').exists() and not (S/'图 集/.DS_Store').exists()
        assert send(X+'/none',g,root,3,**o)[-1]=={'error':'missing'};S.chmod(0o555);assert send(X,g,root,3,**o)[-1]=={'error':'denied'};S.chmod(0o755);assert not [x for x in S.iterdir() if x.name.startswith('.')]
    finally:p.terminate();p.wait()
print('PASS 上传到 WebDAV 和 SFTP')
