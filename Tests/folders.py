# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""整个文件夹：网页形式的文件目录和 FTP。核对目录结构、大小，以及不会跑到文件夹以外或别的网站。"""
import base64,http.server,json,socket,subprocess,sys,threading,urllib.parse as U
from pathlib import Path
G=Path(__file__).resolve().parents[1];L=G/'DownloadManager.app/Contents/Resources/listing.py'
def call(url,code=0,user='',password=''):
    r=subprocess.run([sys.executable,'-I','-B',L],input=json.dumps(dict(url=url,user=user,password=password,root='/tmp'))+'\n',capture_output=True,text=True,timeout=60);assert r.returncode==code,(url,r);return json.loads(r.stdout.splitlines()[-1])
APACHE='<html><head><title>Index of /pub</title></head><body><h1>Index of /pub</h1><table><tr><th><a href="?C=N;O=D">Name</a></th></tr><tr><td><a href="/">Parent Directory</a></td><td>-</td></tr><tr><td><a href="a%20b.iso">a b.iso</a></td><td align="right">2024-01-02 03:04  </td><td align="right">1.5M</td></tr><tr><td><a href="sub/">sub/</a></td><td>-</td></tr><tr><td><a href="http://evil.example/pub/x">x</a></td></tr><tr><td><a href="/other/y">y</a></td></tr><tr><td><a href="../../etc/passwd">p</a></td></tr><tr><td><a href="%2e%2e/%2e%2e/z">z</a></td></tr></table></body></html>'
NGINX='<html><head><title>Index of /pub/sub/</title></head><body><pre><a href="../">../</a>\n<a href="%E6%96%87.txt">文.txt</a>      02-Jan-2024 03:04      1234\n<a href="deep/">deep/</a>   02-Jan-2024 03:04    -\n<a href="./">loop</a></pre></body></html>'
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def do_GET(s):
        p={'/pub/':APACHE,'/pub/sub/':NGINX,'/pub/sub/deep/':'<title>Index of deep</title><a href="../">../</a><a href="1.bin">1.bin</a> 2024-01-02 03:04 7','/shop/':'<title>Shop</title><a href="/shop/item">buy</a>'}.get(s.path)
        if s.path=='/lock/' and s.headers.get('Authorization')!='Basic '+base64.b64encode(b'u:p').decode():s.send_response(401);s.send_header('Content-Length','0');s.end_headers();return
        if s.path=='/lock/':p='<title>Index of /lock</title><a href="k">k</a> 5'
        b=(p or '').encode();s.send_response(200 if p else 404);s.send_header('Content-Type','text/html');s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}'
want=[('a b.iso',int(1.5*1048576)),('sub/deep/1.bin',7),('sub/文.txt',1234)]
for u in(B+'/pub/',B+'/pub'):
    r=call(u);assert r['title']=='pub' and sorted((x['path'],x['size']) for x in r['files'])==want,r
    assert all(x['url'].startswith(B+'/pub/') for x in r['files']) and any(x['url']==B+'/pub/a%20b.iso' for x in r['files']),r
assert 'error' in call(B+'/shop/',3) and call(B+'/lock/',3)=={'error':'login'} and call(B+'/lock/',0,'u','p')['files'][0]['path']=='k'
# 只实现列目录需要的几个命令的 FTP 服务器
TREE={'':[('d','pub',0),('f','top.txt',3)],'pub':[('f','a b.bin',11),('d','in',0),('f','../evil',1)],'pub/in':[('f','文.txt',22)]}
def ftpd(mlsd,dos=False):
    l=socket.create_server(('127.0.0.1',0))
    def one(c):
        f=c.makefile('rw',encoding='utf8',newline='');at='';data=None;who=''
        def say(x):f.write(x+'\r\n');f.flush()
        say('220 hi')
        while line:=f.readline():
            k,_,v=line.strip().partition(' ');k=k.upper();path=lambda v:'/'.join(x for x in ((v if v.startswith('/') else at+'/'+v)).split('/') if x)
            if k=='USER':who=v;say('331 ok')
            elif k=='PASS':say('230 ok' if who=='anonymous' or (who,v)==('me','秘密') else '530 no')
            elif k=='PWD':say(f'257 "/{at}"')
            elif k=='CWD':
                if path(v) in TREE:at=path(v);say('250 ok')
                else:say('550 no')
            elif k=='TYPE':say('200 ok')
            elif k=='SIZE':say(next((f'213 {n}' for t,x,n in TREE.get(path(v).rpartition('/')[0],[]) if x==path(v).rpartition('/')[2]),'550 no'))
            elif k in('EPSV','PASV'):
                data=socket.create_server(('127.0.0.1',0));p=data.getsockname()[1];say(f'229 ok (|||{p}|)' if k=='EPSV' else f'227 ok (127,0,0,1,{p>>8},{p&255})')
            elif k in('MLSD','LIST'):
                if k=='MLSD' and not mlsd:say('500 what');continue
                rows=TREE[path(v)];say('150 go');d,_=data.accept()
                for t,n,s in rows:d.sendall(((f'type={"dir" if t=="d" else "file"};size={s}; {n}' if k=='MLSD' else f'01-02-24  03:04PM  {"<DIR>" if t=="d" else s:>12} {n}' if dos else f'{"d" if t=="d" else "-"}rw-r--r--   1 u  g  {s:>8} Jan  2  2024 {n}')+'\r\n').encode())
                d.close();data.close();say('226 done')
            elif k=='QUIT':say('221 bye');break
            else:say('500 what')
        c.close()
    def run():
        while True:
            c,_=l.accept();threading.Thread(target=one,args=(c,),daemon=True).start()
    threading.Thread(target=run,daemon=True).start();return l.getsockname()[1]
for port in(ftpd(True),ftpd(False),ftpd(False,True)):
    r=call(f'ftp://127.0.0.1:{port}/pub/');assert r['title']=='pub' and [(x['path'],x['size']) for x in r['files']]==[('a b.bin',11),('in/文.txt',22)],r
    assert r['files'][0]['url']==f'ftp://127.0.0.1:{port}/pub/a%20b.bin',r
    r=call(f'ftp://127.0.0.1:{port}/');assert [x['path'] for x in r['files']]==['top.txt','pub/a b.bin','pub/in/文.txt'],r
    r=call(f'ftp://127.0.0.1:{port}/pub/a%20b.bin');assert [(x['path'],x['size']) for x in r['files']]==[('a b.bin',11)],r
    assert call(f'ftp://127.0.0.1:{port}/none/',3)=={'error':'missing'} and call(f'ftp://127.0.0.1:{port}/',3,'me','x')=={'error':'login'} and call(f'ftp://127.0.0.1:{port}/',0,'me','秘密')['files']
s=socket.create_server(('127.0.0.1',0));p=s.getsockname()[1];s.close();assert call(f'ftp://127.0.0.1:{p}/',3)=={'error':'network'}
print('PASS 网页目录和 FTP 文件夹')
