# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""从链接列出文件：WebDAV（登录、子文件夹、恶意路径）、SFTP（本机临时 sshd，列目录、续传、换密钥）、插件（只能访问声明的网站）。"""
import base64,http.server,json,os,shutil,socket,subprocess,sys,tempfile,threading,time,urllib.parse as U
from pathlib import Path
sys.dont_write_bytecode=True
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';L=A/'Resources/listing.py'
def call(job,code=0):
    r=subprocess.run([sys.executable,'-I','-B',L],input=json.dumps(job)+'\n',capture_output=True,text=True,timeout=60);assert r.returncode==code,(job,r);return [json.loads(x) for x in r.stdout.splitlines()]
class Dav(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def do_PROPFIND(s):
        s.rfile.read(int(s.headers.get('Content-Length') or 0));p=U.urlsplit(s.path).path
        if s.headers.get('Authorization')!='Basic '+base64.b64encode('用户:密码'.encode()).decode():s.send_response(401);s.send_header('Content-Length','0');s.end_headers();return
        rows={'/f/':[('/f/',1,0),('/f/a%20b.txt',0,5),('/f/sub/',1,0),('/f/../../etc/passwd',0,1),('http://evil.example/f/x',0,1),('/other/y',0,1)],'/f/sub/':[('/f/sub/',1,0),('/f/sub/c.bin',0,9)]}.get(p)
        b=('<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">'+''.join(f'<d:response><d:href>{h}</d:href><d:propstat><d:prop><d:resourcetype>{"<d:collection/>" if k else ""}</d:resourcetype><d:getcontentlength>{n}</d:getcontentlength></d:prop></d:propstat></d:response>' for h,k,n in rows)+'</d:multistatus>').encode()
        s.send_response(207);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),Dav);threading.Thread(target=srv.serve_forever,daemon=True).start();D=f'http://127.0.0.1:{srv.server_port}/f'
r=call(dict(url=D,user='用户',password='密码',root='/tmp'))[0];assert [(x['path'],x['size']) for x in r['files']]==[('a b.txt',5),('sub/c.bin',9)],r
assert call(dict(url=D,user='x',password='y',root='/tmp'),3)==[{'error':'login'}]
with tempfile.TemporaryDirectory(prefix='flux-ls-') as t:
    t=Path(os.path.realpath(t));root=t/'root dir';root.mkdir();share=t/'share';(share/'in ner').mkdir(parents=True);big=os.urandom(20<<20);(share/'in ner'/'大 [1]"*.bin').write_bytes(big);(share/'a.txt').write_text('hi');(share/'link').symlink_to('/etc')
    for k in('host','host2','me'):subprocess.run(['ssh-keygen','-q','-t','ed25519','-N','','-f',t/k],check=True)
    (t/'auth').write_text((t/'me.pub').read_text());s=socket.socket();s.bind(('127.0.0.1',0));port=s.getsockname()[1];s.close()
    def sshd(key):
        (t/'conf').write_text(f'Port {port}\nListenAddress 127.0.0.1\nHostKey "{t/key}"\nAuthorizedKeysFile "{t/"auth"}"\nStrictModes no\nUsePAM no\nPasswordAuthentication no\nPidFile none\nSubsystem sftp internal-sftp\n')
        p=subprocess.Popen(['/usr/sbin/sshd','-D','-e','-f',t/'conf'],stderr=subprocess.DEVNULL)
        for _ in range(50):
            try:socket.create_connection(('127.0.0.1',port),1).close();return p
            except OSError:time.sleep(.1)
        raise AssertionError('sshd 没有启动')
    (root/'ssh_config').write_text(f'Host *\n IdentityFile "{t/"me"}"\n IdentitiesOnly yes\n');url=f'sftp://127.0.0.1:{port}{U.quote(str(share))}/';job=dict(url=url,user='',password='',root=str(root));p=sshd('host')
    try:
        r=call(job)[0]
        if sorted((x['path'],x['size']) for x in r['files'])!=[('a.txt',2),('in ner/大 [1]"*.bin',len(big))]:raise AssertionError(r)
        f=next(x for x in r['files'] if x['size']>9);part=t/'part'
        # 下到一半结束，再从断点继续
        c=subprocess.Popen([sys.executable,'-I','-B',L],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True);c.stdin.write(json.dumps(dict(job,url=f['url'],part=str(part),rate=8))+'\n');c.stdin.close()
        for _ in range(200):
            if part.exists() and part.stat().st_size>3<<20:break
            time.sleep(.05)
        c.terminate();c.wait(10);time.sleep(.3);half=part.stat().st_size;assert 3<<20<half<len(big),half;assert not subprocess.run(['pgrep','-f',str(part)],capture_output=True).stdout
        assert call(dict(job,url=f['url'],part=str(part)))==[{'size':len(big)}] and part.read_bytes()==big
        # 远端文件变了就重新下载
        part.write_bytes(b'x'*100);(share/'in ner'/'大 [1]"*.bin').write_bytes(big[::-1]+b'1');call(dict(job,url=f['url'],part=str(part)));assert part.read_bytes()==big[::-1]+b'1'
        assert call(dict(job,url=url+'none.txt',part=str(t/'q')),3)==[{'error':'missing'}]
        p.terminate();p.wait();p=sshd('host2');assert call(job,3)==[{'error':'changed'}],'换了密钥没有说明原因'
    finally:p.terminate();p.wait()
    # 插件
    def plugin(body,head='// @name 示例\n// @match example.org\n'):
        f=t/'p.js';f.write_text(head+body);r=subprocess.run([A/'MacOS/DownloadManager','--resolve',f],input='https://example.org/a\n',capture_output=True,text=True,timeout=60,env=dict(HOME=str(t),CFFIXED_USER_HOME=str(t),PATH='/usr/bin:/bin'));return r.returncode,r.stdout
    c,o=plugin("function resolve(u){return{title:'T',files:[{path:'x.bin',url:u+'/x.bin',size:3}]}}");assert c==0 and json.loads(o)['files'][0]['url']=='https://example.org/a/x.bin',o
    c,o=plugin(f"function resolve(u){{return{{files:[],a:[dm.get('{D}'),mdm.get('{D}'),dm.get('https://other.example/'),dm.get('file:///etc/hosts')].map(x=>x===null||x===undefined),b:typeof require,c:typeof ObjC,d:typeof XMLHttpRequest}}}}");o=json.loads(o);assert o['a']==[True]*4 and {o[k] for k in'bcd'}=={'undefined'},o
    assert plugin("function resolve(u){throw 1}")[0]==3 and plugin("x",'// @name a\n')[0]==3
    assert not (t/'Library').exists() or not list((t/'Library').rglob('items.json'))
print('PASS WebDAV、SFTP 和插件')
