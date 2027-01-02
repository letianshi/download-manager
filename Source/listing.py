# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""把一个链接展开成文件列表。标准输入读 JSON {url,user,password,hosts}，标准输出写 {title,files:[{path,url,size,sum}]} 或 {error}。
支持 GitHub 项目和发布页、Hugging Face、Internet Archive、WebDAV 和 SFTP 文件夹，以及 Dropbox、Google Drive、pixeldrain 的公开链接。"""
import base64,ftplib,html.parser,http.client,json,os,re,signal,struct,subprocess,sys,time,zlib,urllib.error,urllib.parse as U,urllib.request as R
import xml.etree.ElementTree as X
from pathlib import Path
LIMIT=5000
# 只在连接 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠VPN 时下载：把连接绑在 VPN 的接口上，断开后就连不出去；本机地址不受影响
def bound(name):
    import ipaddress,socket
    for how in('connect','connect_ex'):
        def make(plain):
            def connect(s,address):
                if s.family in(socket.AF_INET,socket.AF_INET6):
                    try:local=ipaddress.ip_address(address[0].split('%')[0]).is_loopback
                    except ValueError:local=address[0]=='localhost'
                    if not local:
                        six=s.family==socket.AF_INET6
                        s.setsockopt(socket.IPPROTO_IPV6 if six else socket.IPPROTO_IP,125 if six else 25,socket.if_nametoindex(name))
                return plain(s,address)
            return connect
        setattr(socket.socket,how,make(getattr(socket.socket,how)))
TUNNEL=os.environ.get('FLUX_IF')
if TUNNEL:bound(TUNNEL)
class Stop(Exception):pass
class Same(R.HTTPRedirectHandler):
    "登录信息只发给原来的主机"
    def redirect_request(s,q,f,c,m,h,new):
        a,b=U.urlsplit(q.full_url),U.urlsplit(new)
        if q.has_header('Authorization') and (a.scheme,a.netloc)!=(b.scheme,b.netloc):raise Stop('login')
        return super().redirect_request(q,f,c,m,h,new)
def get(url,method='GET',headers={},cap=24<<20):
    try:
        with R.build_opener(Same).open(R.Request(url,method=method,headers={'User-Agent':'DownloadManager',**headers}),timeout=25) as r:
            d=r.read(cap+1)
            if len(d)>cap:raise Stop('big')
            n=r.headers.get('Content-Length') or ''
            if method!='HEAD' and n.isdigit() and len(d)<int(n):raise OSError
            return d,r.headers
    except urllib.error.HTTPError as e:raise Stop({401:'login',403:'login',404:'missing',429:'busy'}.get(e.code,'network')) from None
    except (OSError,ValueError,http.client.HTTPException):raise Stop('network') from None
def data(url):
    try:return json.loads(get(url)[0])
    except ValueError:raise Stop('network') from None
def fit(n,most=200):
    "太长的名字从后面截短，扩展名留着。系统按字节算，一个汉字占三个"
    if len(n.encode())<=most:return n
    e=re.search(r'(\.tar)?\.[A-Za-z0-9]{1,8}$',n,re.I);e=e[0] if e else '';return n[:len(n)-len(e)].encode()[:most-len(e)].decode('utf-8','ignore').rstrip()+e
def clean(path):
    "去掉绝对路径、.. 和系统不接受的字符"
    out=[fit(re.sub(r'[\x00-\x1f:]','_',p)) for p in str(path).encode('utf-8','ignore').decode().replace('\\','/').split('/') if p not in('','.','..')]
    return '/'.join(out)
def row(path,url,size=0,sum=None):
    r=dict(path=clean(path),url=url,size=int(size or 0))
    if sum and re.fullmatch('[0-9a-f]{32}|[0-9a-f]{40}|[0-9a-f]{64}',sum):r['sum']=sum
    return r
Q=lambda s:U.quote(s,safe='/')
def github(u,p):
    o,r=p[0],re.sub(r'\.git$','',p[1]);api=f'https://api.github.com/repos/{Q(o)}/{Q(r)}'
    if p[2:3]==['releases']:
        d=data(api+('/releases/tags/'+Q('/'.join(p[4:])) if p[3:4]==['tag'] else '/releases/latest'))
        return r+' '+str(d.get('tag_name','')),[row(a['name'],a['browser_download_url'],a['size'],(a.get('digest') or '').removeprefix('sha256:')) for a in d.get('assets',[])]
    ref,under=(p[3],'/'.join(p[4:])) if p[2:3]==['tree'] and len(p)>3 else ('HEAD','')
    # 只问这个文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件夹。整个大项目的列表会被服务器截断，也慢得多
    tree=lambda:data(f'{api}/git/trees/{U.quote(ref,safe="")}'+(':'+Q(under) if under else '')+'?recursive=1')
    try:d=tree()
    except Stop as e:
        if str(e)!='missing' or not under:raise
        # 分支名里可⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠以有斜杠，网址里看不出到哪里为止，找出能对上的最长的那个
        at='/'.join(p[3:])+'/';names=[x['ref'].split('/',2)[2] for k in('heads','tags') for x in data(f'{api}/git/matching-refs/{k}/{Q(p[3])}/')]
        ref=max((n for n in names if at.startswith(n+'/')),key=len,default='')
        if not ref:raise
        under=at[len(ref)+1:].strip('/');d=tree()
    top=under+'/' if under else ''
    return r,[row(top+t['path'],f'https://github.com/{Q(o)}/{Q(r)}/raw/{Q(ref)}/{Q(top+t["path"])}',t.get('size')) for t in d.get('tree',[]) if t['type']=='blob']
def hugging(u,p):
    kind='models'
    if p[0] in('datasets','spaces'):kind,p=p[0],p[1:]
    if len(p)<2:raise Stop('missing')
    n='/'.join(p[:2]);ref=p[3] if p[2:3]==['tree'] and len(p)>3 else 'main';under='/'.join(p[4:])
    d=[];next=f'https://huggingface.co/api/{kind}/{Q(n)}/tree/{Q(ref)}'+('/'+Q(under) if under else '')+'?recursive=true'
    while next and len(d)<LIMIT:
        b,h=get(next);d+=json.loads(b);m=re.search(r'<(https://huggingface\.co/[^>]+)>;\s*rel="next"',h.get('Link') or '');next=m and m[1]
    base='https://huggingface.co/'+('' if kind=='models' else kind+'/')+Q(n)
    return p[1],[row(x['path'],f'{base}/resolve/{Q(ref)}/{Q(x["path"])}',x.get('size'),(x.get('lfs') or {}).get('oid')) for x in d if x.get('type')=='file']
def archive(u,p):
    if len(p)<2:raise Stop('missing')
    d=data('https://archive.org/metadata/'+Q(p[1]))
    return p[1],[row(f['name'],f'https://archive.org/download/{Q(p[1])}/{Q(f["name"])}',f.get('size'),f.get('md5')) for f in d.get('files',[]) if f.get('private')!='true']
def dropbox(u,p):
    q=dict(U.parse_qsl(u.query));q['dl']='1';name=p[-1] if p[0]!='sh' or len(p)>3 else 'dropbox'
    return name,[row(U.unquote(name)+('' if '.' in name else '.zip'),U.urlunsplit(u._replace(query=U.urlencode(q),fragment='')))]
def drive(u,p):
    i=re.search(r'/file/d/([\w-]{10,})',u.path);i=i[1] if i else dict(U.parse_qsl(u.query)).get('id')
    if not i or not re.fullmatch(r'[\w-]{10,}',i):raise Stop('missing')
    url=f'https://drive.usercontent.google.com/download?id={i}&export=download&confirm=t'
    _,h=get(url,'HEAD');n=h.get_filename()
    # 没有公开时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠返回的是登录或提示网页
    if not n:raise Stop('login')
    return n,[row(n,url,h.get('Content-Length'))]
def pixel(u,p):
    if p[0]=='l':d=data('https://pixeldrain.com/api/list/'+Q(p[1]));fs,t=d.get('files',[]),d.get('title')
    else:f=data(f'https://pixeldrain.com/api/file/{Q(p[1])}/info');fs,t=[f],f.get('name')
    return t or 'pixeldrain',[row(f['name'],'https://pixeldrain.com/api/file/'+Q(f['id'])+'?download',f.get('size'),f.get('hash_sha256')) for f in fs]
def dav(url,user,pw):
    "WebDAV：逐层读取，不跟随到别的主机"
    root=U.urlsplit(url if url.endswith('/') else url+'/');h={'Depth':'1','Content-Type':'application/xml'}
    if user:
        if root.scheme!='https' and root.hostname not in('127.0.0.1','localhost'):raise Stop('https')
        h['Authorization']='Basic '+base64.b64encode(f'{user}:{pw}'.encode()).decode()
    todo,seen,out=[root.path],set(),[]
    while todo and len(out)<LIMIT and len(seen)<400:
        at=todo.pop(0)
        if at in seen:continue
        seen.add(at);b,_=get(U.urlunsplit(root._replace(path=at)),'PROPFIND',h)
        if b'<!DOCTYPE' in b[:2000] or b'<!ENTITY' in b:raise Stop('missing')
        try:t=X.fromstring(b)
        except X.ParseError:raise Stop('missing') from None
        for r in t.iter('{DAV:}response'):
            q=U.urlsplit(U.urljoin(U.urlunsplit(root),r.findtext('{DAV:}href','')))
            if q.netloc!=root.netloc or not U.unquote(q.path).startswith(U.unquote(root.path)) or '/../' in U.unquote(q.path)+'/':continue
            if r.find('.//{DAV:}collection') is not None:
                if q.path.rstrip('/')!=at.rstrip('/'):todo.append(q.path if q.path.endswith('/') else q.path+'/')
            else:out.append(row(U.unquote(q.path)[len(U.unquote(root.path)):],U.urlunsplit(root._replace(path=q.path)),r.findtext('.//{DAV:}getcontentlength') or 0))
    return U.unquote(root.path.rstrip('/').split('/')[-1]) or root.hostname,out
class Links(html.parser.HTMLParser):
    "目录网页里的链接，以及每个链接后面的文字（大小写在那里）"
    def __init__(s):super().__init__();s.rows=[];s.said='';s.on=False
    def handle_starttag(s,t,a):
        if t=='a' and (h:=dict(a).get('href')):s.rows.append([h.strip(),'']);s.on=True
        elif t=='tr':s.on=False
    def handle_endtag(s,t):
        if t=='a':s.on=False
    def handle_data(s,d):
        s.said+=d if len(s.said)<20000 else ''
        if s.rows and not s.on:s.rows[-1][1]+=' '+d
def amount(t):
    "Apache 写 1.2M，nginx 写字节数。只用来显示"
    t=re.sub(r'\d{4}-\d\d-\d\d|\d\d-\w{3}-\d{4}|\d\d:\d\d(:\d\d)?',' ',t);m=re.search(r'(?<![\w.])(\d+(?:\.\d+)?)\s*([KMGT]?)i?B?(?![\w.])',t,re.I)
    return int(float(m[1])*1024**' KMGT'.index(m[2].upper() or ' ')) if m else 0
def index(url,user,pw):
    "网页形式的文件目录（Index of）：只看这个文件夹以内、同一台服务器上的链接"
    root=U.urlsplit(url if url.endswith('/') else url+'/')._replace(query='',fragment='');h={}
    if user:
        if root.scheme!='https' and root.hostname not in('127.0.0.1','localhost'):raise Stop('https')
        h['Authorization']='Basic '+base64.b64encode(f'{user}:{pw}'.encode()).decode()
    top=U.unquote(root.path);todo,seen,out=[root.path],set(),{}
    while todo and len(out)<LIMIT and len(seen)<400:
        at=todo.pop(0)
        if U.unquote(at) in seen:continue
        seen.add(U.unquote(at));here=U.urlunsplit(root._replace(path=at))
        try:b,head=get(here,headers=h,cap=8<<20)
        except Stop:
            # 有个别子文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件夹打不开时，其余的照样列出
            if len(seen)==1:raise
            continue
        if 'html' not in (head.get('Content-Type') or ''):
            if len(seen)==1:raise Stop('missing')
            continue
        p=Links();p.feed(b.decode('utf8','replace'))
        if not re.search(r'index of|directory listing|listing of|parent directory|\[to parent directory\]',p.said,re.I) and not any(l in('../','..') for l,_ in p.rows):
            if len(seen)==1:raise Stop('missing')
            continue
        for l,t in p.rows:
            try:q=U.urlsplit(U.urljoin(here,l))
            except ValueError:continue
            path=U.unquote(q.path)
            if q.query or q.scheme!=root.scheme or q.netloc!=root.netloc or not path.startswith(top) or path==U.unquote(at) or '/../' in path+'/' or not path.startswith(U.unquote(at)):continue
            if path.endswith('/'):todo.append(q.path)
            else:out.setdefault(path,row(path[len(top):],U.urlunsplit(q._replace(fragment='')),amount(t)))
    return top.rstrip('/').split('/')[-1] or root.hostname,list(out.values())
def ftp(url,user,pw):
    "FTP 文件夹。路径和下载时一样，从登录后的文件夹算起"
    u=U.urlsplit(url);who=U.unquote(u.username or '') or user;top=U.unquote(u.path).strip('/');base=f'ftp://{u.netloc.rsplit("@",1)[-1]}/'
    if re.search(r'[\x00-\x1f]',top+who+pw):raise Stop('missing')
    def rows(c,at):
        try:
            for n,f in c.mlsd(at,['type','size']):
                k=f.get('type','').lower()
                if k in('dir','file'):yield k=='dir',int(f.get('size') or 0),n
            return
        except (ftplib.error_perm,ftplib.error_proto):pass
        l=[];home=c.pwd()
        if at:c.cwd(at)
        c.retrlines('LIST',l.append);c.cwd(home)
        for x in l:
            if m:=re.match(r'([-d])\S{9}\S*\s+\S+\s+\S+\s+\S+\s+(\d+)\s+\S+\s+\S+\s+\S+\s(.+)$',x):yield m[1]=='d',int(m[2]),m[3]
            elif m:=re.match(r'\d\d-\d\d-\d\d(?:\d\d)?\s+\S+\s+(<DIR>|\d+)\s+(.+)$',x):yield m[1]=='<DIR>',0 if m[1]=='<DIR>' else int(m[1]),m[2]
    try:
        with ftplib.FTP(timeout=25,encoding='utf8') as c:
            c.connect(u.hostname,u.port or 21);c.login(who or 'anonymous',pw or ('' if who else 'guest@'))
            todo,out,n=[top],[],0;home=c.pwd()
            if top:
                try:c.cwd(top);c.cwd(home)
                except ftplib.error_perm:
                    name=top.rsplit('/',1)[-1];c.voidcmd('TYPE I')
                    return name,[row(name,base+Q(top),c.size(top) or 0)]
            while todo and len(out)<LIMIT and n<400:
                at=todo.pop(0);n+=1
                try:l=list(rows(c,at))
                except ftplib.error_perm:
                    if n==1:raise
                    continue
                for d,size,name in l:
                    if name in('.','..') or '/' in name or re.search(r'[\x00-\x1f]',name):continue
                    p=(at+'/' if at else '')+name
                    if d:todo.append(p)
                    else:out.append(row(p[len(top):].lstrip('/'),base+Q(p),size))
            return top.rsplit('/',1)[-1] or u.hostname,out
    except ftplib.error_perm as e:raise Stop('login' if str(e)[:3] in('530','532') else 'missing') from None
    except (ftplib.Error,OSError,EOFError,UnicodeError):raise Stop('network') from None
def quote(p):
    "sftp 命令里的文件名：引号和反斜杠要转义，引号里的通配符 sftp 会自己处理"
    if re.search(r'[\x00-\x1f]',p):raise Stop('missing')
    return '"'+re.sub(r'([\\"])',r'\\\1',p)+'"'
def sftp(url,user,pw,commands,root,extra=()):
    u=U.urlsplit(url);user=U.unquote(u.username or '') or user
    if not u.hostname or u.hostname.startswith('-') or user.startswith('-') or re.search(r'[\s\x00-\x1f]',user):raise Stop('missing')
    # 第一次连接⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时记住对方的密钥，以后变了就拒绝。没有密码时使用用户自己的 SSH 密钥
    a=['/usr/bin/sftp','-oLogLevel=ERROR','-oStrictHostKeyChecking=accept-new',f'-oUserKnownHostsFile="{root}/known_hosts" ~/.ssh/known_hosts','-oConnectTimeout=15','-oServerAliveInterval=15','-oNumberOfPasswordPrompts=1','-oBatchMode='+('no' if pw else 'yes'),*(['-oBindInterface='+TUNNEL] if TUNNEL else []),*extra]
    if os.path.exists(root+'/ssh_config'):a[1:1]=['-F',root+'/ssh_config']
    if u.port:a+=['-P',str(u.port)]
    if user:a+=['-oUser='+user]
    env={k:v for k,v in os.environ.items() if k in('HOME','USER','PATH','SSH_AUTH_SOCK','TMPDIR')}
    env['LC_ALL']='en_US.UTF-8'
    if pw:env.update(SSH_ASKPASS=os.path.join(os.path.dirname(os.path.abspath(__file__)),'askpass'),SSH_ASKPASS_REQUIRE='force',FLUX_PW=pw,DISPLAY=':0')
    return subprocess.Popen(a+['-b','-','--',f'[{u.hostname}]' if ':' in u.hostname else u.hostname],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,env=env),commands
def talk(p,commands,limit=60):
    # 被暂停或 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠Download Manager 退出时，把 sftp 一起结束
    signal.signal(signal.SIGTERM,lambda *_:(p.kill(),os._exit(1)));home=os.getppid();end=time.time()+limit if limit else None;send='\n'.join(commands).encode()+b'\n'
    while True:
        try:o,e=p.communicate(send,1);break
        except subprocess.TimeoutExpired:
            if os.getppid()!=home or end and time.time()>end:p.kill();raise Stop('network') from None
    if p.returncode:
        e=e.decode('utf8','replace')
        raise Stop('changed' if 'IDENTIFICATION HAS CHANGED' in e or 'Host key verification failed' in e else 'denied' if re.search('(dest open|mkdir|rename).*Permission denied',e) else 'login' if 'Permission denied' in e else 'missing' if re.search('not found|No such file',e) else 'network')
    return o.decode('utf8','replace')
def entries(text):
    "sftp 的 ls -lan 输出"
    for l in text.splitlines():
        m=re.match(r'([-dl])\S{9}\S*\s+\S+\s+\S+\s+\S+\s+(\d+)\s+\S+\s+\S+\s+\S+\s(.+)$',l)
        if m:
            n=m[3].rsplit('/',1)[-1]
            if n not in('.','..'):yield m[1],int(m[2]),n
def remote(url,user,pw,root):
    u=U.urlsplit(url);top=U.unquote(u.path) or '/';who=U.quote(U.unquote(u.username or '') or user,safe='');base=f'sftp://{who+"@" if who else ""}{u.netloc.rsplit("@",1)[-1]}'
    todo,out,n=[top.rstrip('/') or '/'],[],0
    while todo and len(out)<LIMIT and n<400:
        batch,todo=todo[:20],todo[20:];n+=len(batch)
        for at in batch:
            rows=list(entries(talk(*sftp(url,user,pw,['ls -lan '+quote(at)],root))))
            if len(rows)==1 and rows[0][0]=='-' and at==top and rows[0][2]==at.rsplit('/',1)[-1]:return rows[0][2],[row(rows[0][2],base+Q(at),rows[0][1])]
            for k,size,name in rows:
                p=at.rstrip('/')+'/'+name
                if k=='d':todo.append(p)
                elif k=='-':out.append(row(p[len(top.rstrip('/')):],base+Q(p),size))
    return top.rstrip('/').rsplit('/',1)[-1] or u.hostname,out
def fetch(job):
    "下载一个 SFTP 文件：已有部分从断点继续，远端大小或时间变了就重新开始"
    root,url=job['root'],job['url'];path=U.unquote(U.urlsplit(url).path);part,tag=job['part'],job['part']+'.tag'
    text=talk(*sftp(url,job['user'],job['password'],['ls -lan '+quote(path)],root));now=[(k,s) for k,s,_ in entries(text)]
    if len(now)!=1 or now[0][0]!='-':raise Stop('missing')
    size=now[0][1];mark=' '.join(text.splitlines()[-1].split()[4:8])
    try:same=open(tag).read()==mark
    except OSError:same=False
    if not same or os.path.exists(part) and os.path.getsize(part)>size:
        if os.path.exists(part):os.unlink(part)
        with open(tag,'w') as f:f.write(mark)
    print(json.dumps(dict(size=size)),flush=True)
    if os.path.exists(part) and os.path.getsize(part)==size:return
    rate=['-l',str(job['rate']*8192)] if job.get('rate') else []
    talk(*sftp(url,job['user'],job['password'],[('reget ' if os.path.exists(part) else 'get ')+quote(path)+' '+quote(part)],root,rate),None)
    if os.path.getsize(part)!=size:raise Stop('network')
def ranged(url,a,b=None):
    "取 a 到 b（不含 b）之间的内容，返回响应、总长度和版本标识；b 为空时取到末尾"
    try:r=R.build_opener(Same).open(R.Request(url,headers={'User-Agent':'Mozilla/5.0','Accept-Encoding':'identity','Range':f'bytes={a}-{"" if b is None else b-1}'}),timeout=25)
    except urllib.error.HTTPError as e:raise Stop({401:'login',403:'login',404:'missing',429:'busy',416:'range'}.get(e.code,'network')) from None
    except (OSError,ValueError,http.client.HTTPException):raise Stop('network') from None
    m=re.fullmatch(r'bytes (\d+)-(\d+)/(\d+)',r.headers.get('Content-Range') or '')
    if r.status!=206 or not m or int(m[1])!=a:r.close();raise Stop('range')
    return r,int(m[3]),r.headers.get('ETag') or r.headers.get('Last-Modified') or ''
def piece(url,a,b):
    r,_,_=ranged(url,a,b)
    try:
        with r:d=r.read(b-a)
    except (OSError,http.client.HTTPException):raise Stop('network') from None
    if len(d)!=b-a:raise Stop('network')
    return d
def apart(rows):
    "截短或换掉字符后重名的，在前面加编号，不能丢掉"
    seen={};out=[]
    for x in rows:
        if not x['path'] or seen.get(x['path'])==(x['url'],x.get('zip')):continue
        d,_,n=x['path'].rpartition('/');p=x['path'];k=1
        while p in seen:p=(d+'/' if d else '')+fit(f'{k}-{n}');k+=1
        x['path']=p;seen[p]=(x['url'],x.get('zip'));out.append(x)
    return out
def zipped(url):
    "读 ZIP 末尾的目录，列出里面的文件，不下载其他内容"
    r,total,_=ranged(url,0,1);r.close();at=max(0,total-65557-20);tail=piece(url,at,total);i=tail.rfind(b'PK\5\6')
    if i<0 or len(tail)-i<22:raise Stop('missing')
    n,size,start=struct.unpack('<H2I',tail[i+10:i+20])
    if n==0xffff or 0xffffffff in(size,start):
        j=tail.rfind(b'PK\6\7',0,i)
        if j<0:raise Stop('missing')
        x=struct.unpack('<Q',tail[j+8:j+16])[0];e=piece(url,x,x+56)
        if e[:4]!=b'PK\6\6':raise Stop('missing')
        n,size,start=struct.unpack('<3Q',e[32:56])
    if size>24<<20 or start+size>total:raise Stop('big')
    d=tail[start-at:start-at+size] if start>=at else piece(url,start,start+size) if size else b'';out={};p=0
    while p+46<=len(d) and d[p:p+4]==b'PK\1\2':
        flag,how=struct.unpack('<2H',d[p+8:p+12]);crc,small,full=struct.unpack('<3I',d[p+16:p+28]);a,b,c=struct.unpack('<3H',d[p+28:p+34]);off=struct.unpack('<I',d[p+42:p+46])[0]
        raw,extra=d[p+46:p+46+a],d[p+46+a:p+46+a+b];p+=46+a+b+c
        while len(extra)>=4:
            k,l=struct.unpack('<2H',extra[:4]);v,extra=extra[4:4+l],extra[4+l:]
            if k==1:
                q=[struct.unpack('<Q',v[z:z+8])[0] for z in range(0,len(v)-7,8)]
                if full==0xffffffff and q:full=q.pop(0)
                if small==0xffffffff and q:small=q.pop(0)
                if off==0xffffffff and q:off=q.pop(0)
        # 有密码的和⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠少见的压缩方式不列出
        if flag&1 or how not in(0,8) or raw.endswith(b'/') or off+small>total:continue
        for code in(['utf-8'] if flag&0x800 else ['utf-8','gb18030','cp437']):
            try:name=raw.decode(code);break
            except UnicodeDecodeError:name=raw.decode('cp437')
        f=row(name,url,full);f['zip']=[off,small,how,crc,full];out[raw]=f # 更新过的压缩包里有同名的旧文件，以后面的为准
    return U.unquote(url.split('?')[0].rsplit('/',1)[-1])[:-4],list(out.values())
def unzip(job):
    "取出 ZIP 里的一个文件：断点续传，解开后核对大小和 CRC"
    url,part=job['url'],Path(job['part']);off,small,how,crc,full=job['zip'];raw=part.with_name(part.name+'.z');tag=part.with_name(part.name+'.z.tag')
    r,total,mark=ranged(url,off,off+30)
    try:
        with r:h=r.read(30)
    except (OSError,http.client.HTTPException):raise Stop('network') from None
    if len(h)!=30 or h[:4]!=b'PK\3\4' or struct.unpack('<H',h[8:10])[0]!=how:raise Stop('other')
    begin=off+30+sum(struct.unpack('<2H',h[26:30]));mark=f'{total} {off} {mark}'
    if begin+small>total:raise Stop('other')
    if not raw.exists() or not tag.exists() or tag.read_text()!=mark or raw.stat().st_size>small:raw.write_bytes(b'');tag.write_text(mark)
    rate=(job.get('rate') or 0)<<20;fails=0
    while (have:=raw.stat().st_size)<small:
        try:
            r,n,_=ranged(url,begin+have,begin+small)
            if n!=total:raise Stop('other')
            t=time.monotonic();got=0
            with r,open(raw,'ab') as f:
                while d:=r.read(min(1<<18,small-have-got)):
                    f.write(d);f.flush();got+=len(d);fails=0
                    if rate:time.sleep(max(0,got/rate-(time.monotonic()-t)))
            if not got:raise OSError
        except (Stop,OSError,http.client.HTTPException) as e:
            fails+=1
            if fails>5 or isinstance(e,Stop) and str(e) not in('network','busy'):raise Stop(str(e) if isinstance(e,Stop) else 'network') from None
            time.sleep(min(8,2**fails))
    z=zlib.decompressobj(-15);sum_=size=0
    with open(raw,'rb') as i,open(part,'wb') as o:
        while d:=i.read(1<<20):
            while d:
                b=z.decompress(d,1<<22) if how==8 else d;d=z.unconsumed_tail if how==8 else b''
                size+=len(b);sum_=zlib.crc32(b,sum_)
                if size>full:raise Stop('other')
                o.write(b)
    if size!=full or sum_!=crc:raw.unlink();part.unlink();raise Stop('other')
    raw.unlink();tag.unlink()
class Meter:
    "读文件时报告进度"
    def __init__(s,f,said):s.f,s.said,s.n=f,said,0
    def read(s,n=-1):
        d=s.f.read(1<<17 if n<0 else n);s.n+=len(d);s.said(s.n);return d
def free(name,taken):
    k=1;n=name
    while n in taken:n=f'{k}-{name}';k+=1
    return n
def send(job):
    """把一个文件或文件夹传到 WebDAV 或 SFTP。先传成临时名字，传完再改名；同名文件不覆盖。
    标准输出每行一个 {sent,size}，最后一行 {done:名字} 或 {error}"""
    src=Path(job['file']);user,pw=job.get('user') or '',job.get('password') or ''
    if src.is_symlink() or not src.exists():raise Stop('gone')
    rows=[(p.relative_to(src).as_posix(),p) for p in sorted(src.rglob('*')) if p.is_file() and not p.is_symlink() and not p.name.startswith('.')] if src.is_dir() else [('',src)]
    total=sum(p.stat().st_size for _,p in rows);last=[0.0]
    if not rows or len(rows)>LIMIT:raise Stop('gone')
    def said(n):
        if time.monotonic()-last[0]>.4:last[0]=time.monotonic();print(json.dumps(dict(sent=n,size=total)),flush=True)
    u=U.urlsplit(job['url']);temp='.'+src.name[:60]+'.part-'+os.urandom(3).hex()
    if u.scheme=='sftp':
        at=(U.unquote(u.path) or '.').rstrip('/') or '/';url,root=job['url'],job['root'];join=lambda *a:'/'.join(x.rstrip('/') if i else (x if x!='/' else '') for i,x in enumerate(a) if x)
        go=lambda c,limit=60:talk(*sftp(url,user,pw,c,root),limit)
        have={n for _,_,n in entries(go(['ls -lan '+quote(at)]))};name=free(src.name,have);said(0)
        dirs=sorted({d.as_posix() for r,_ in rows for d in Path(r).parents if d.as_posix()!='.'});part=join(at,temp)
        try:
            if src.is_dir():go(['mkdir '+quote(part),*['mkdir '+quote(join(part,d)) for d in dirs],*[f'put {quote(str(p))} {quote(join(part,r))}' for r,p in rows]],None)
            else:go([f'put {quote(str(src))} {quote(part)}'],None)
            go([f'rename {quote(part)} {quote(join(at,name))}'])
        except Stop:
            # 传到一半的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠临时文件清掉，清不掉就算了；命令前的减号表示失败也继续
            try:go(['-rm '+quote(join(part,r)) for r,_ in rows if r]+['-rmdir '+quote(join(part,d)) for d in reversed(dirs)]+[('-rmdir ' if src.is_dir() else '-rm ')+quote(part)])
            except Stop:pass
            raise
        return name
    import http.client,ssl
    base=u.path.rstrip('/')+'/';head={'User-Agent':'DownloadManager'};done=[0]
    if user:head['Authorization']='Basic '+base64.b64encode(f'{user}:{pw}'.encode()).decode()
    make=lambda:(http.client.HTTPSConnection if u.scheme=='https' else http.client.HTTPConnection)(u.hostname,u.port,timeout=60)
    def ask(how,path,body=None,ok=(),**h):
        c=make()
        try:
            # 有的服务器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没收完就回答（例如空间不足），这时也要读到它的原因
            try:c.request(how,path,body=body,headers={**head,**{k.replace('_','-'):v for k,v in h.items()}})
            except (BrokenPipeError,ConnectionResetError):pass
            r=c.getresponse();r.read(1<<20);code=r.status
        except ssl.SSLCertVerificationError:raise Stop('tls') from None
        except (OSError,http.client.HTTPException):raise Stop('network') from None
        finally:c.close()
        if 200<=code<300 or code in ok:return code
        raise Stop({401:'login',403:'denied',404:'missing',405:'dav',409:'missing',501:'dav',507:'full'}.get(code,'network'))
    def there(n):return ask('PROPFIND',base+Q(n),b'',(404,),Depth='0')!=404
    ask('PROPFIND',base,b'',Depth='0');name,k=src.name,1
    while there(name):name=f'{k}-{src.name}';k+=1
    def put(p,path):
        with open(p,'rb') as f:ask('PUT',path,Meter(f,lambda n:said(done[0]+n)),Content_Length=str(p.stat().st_size),Content_Type='application/octet-stream')
        done[0]+=p.stat().st_size
    part=base+Q(temp)
    try:
        if src.is_dir():
            ask('MKCOL',part+'/')
            for d in sorted({d.as_posix() for r,_ in rows for d in Path(r).parents if d.as_posix()!='.'}):ask('MKCOL',part+'/'+Q(d)+'/')
            for r,p in rows:put(p,part+'/'+Q(r))
        else:put(src,part)
        ask('MOVE',part+('/' if src.is_dir() else ''),Destination=f'{u.scheme}://{u.netloc}{base}{Q(name)}'+('/' if src.is_dir() else ''),Overwrite='F')
    except Stop:
        try:ask('DELETE',part+('/' if src.is_dir() else ''))
        except Stop:pass
        raise
    return name
def main(job):
    url,user,pw=job['url'],job.get('user') or '',job.get('password') or '';u=U.urlsplit(url);h=(u.hostname or '').lower().removeprefix('www.');p=[U.unquote(x) for x in u.path.split('/') if x]
    if u.scheme=='sftp':return remote(url,user,pw,job['root'])
    if u.scheme=='ftp':return ftp(url,user,pw)
    if u.scheme not in('http','https'):raise Stop('missing')
    if h=='github.com' and len(p)>1:return github(u,p)
    if h in('huggingface.co','hf.co') and p:return hugging(u,p)
    if h=='archive.org' and p[:1] in(['details'],['download']):return archive(u,p)
    if h=='dropbox.com' and len(p)>1:return dropbox(u,p)
    if h=='drive.google.com':return drive(u,p)
    if h=='pixeldrain.com' and len(p)==2:return pixel(u,p)
    if u.path.lower().endswith('.zip'):return zipped(url)
    try:
        if (r:=index(url,user,pw))[1]:return r
    except Stop as e:
        if str(e)=='https':raise
        why=str(e)
    else:why=''
    try:return dav(url,user,pw)
    except Stop:
        if why=='login':raise Stop(why) from None
        raise
if __name__=='__main__':
    job=json.loads(sys.stdin.readline())
    try:
        if job.get('send'):print(json.dumps(dict(done=send(job))))
        elif job.get('zip'):unzip(job)
        elif job.get('part'):fetch(job)
        else:
            t,f=main(job);f=apart(f)
            print(json.dumps(dict(title=clean(t).replace('/','_') or 'files',files=f[:LIMIT],more=len(f)>LIMIT)))
    except Stop as e:print(json.dumps(dict(error=str(e))));sys.exit(3)
    except (KeyError,TypeError,IndexError,AttributeError,ValueError):print(json.dumps(dict(error='missing')));sys.exit(3)
