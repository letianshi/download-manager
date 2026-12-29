# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""把一个链接展开成文件列表。标准输入读 JSON {url,user,password,hosts}，标准输出写 {title,files:[{path,url,size,sum}]} 或 {error}。
支持 GitHub 项目和发布页、Hugging Face、Internet Archive、WebDAV 和 SFTP 文件夹，以及 Dropbox、Google Drive、pixeldrain 的公开链接。"""
import base64,json,os,re,signal,subprocess,sys,time,urllib.error,urllib.parse as U,urllib.request as R
import xml.etree.ElementTree as X
LIMIT=5000
class Stop(Exception):pass
class Same(R.HTTPRedirectHandler):
    "登录信息只发给原来的主机"
    def redirect_request(s,q,f,c,m,h,new):
        a,b=U.urlsplit(q.full_url),U.urlsplit(new)
        if q.has_header('Authorization') and (a.scheme,a.netloc)!=(b.scheme,b.netloc):raise Stop('login')
        return super().redirect_request(q,f,c,m,h,new)
def get(url,method='GET',headers={},cap=24<<20):
    try:
        with R.build_opener(Same).open(R.Request(url,method=method,headers={'User-Agent':'MacDownloadManager',**headers}),timeout=25) as r:
            d=r.read(cap+1)
            if len(d)>cap:raise Stop('big')
            return d,r.headers
    except urllib.error.HTTPError as e:raise Stop({401:'login',403:'login',404:'missing',429:'busy'}.get(e.code,'network')) from None
    except (OSError,ValueError):raise Stop('network') from None
def data(url):
    try:return json.loads(get(url)[0])
    except ValueError:raise Stop('network') from None
def clean(path):
    "去掉绝对路径、.. 和系统不接受的字符"
    out=[re.sub(r'[\x00-\x1f:]','_',p)[:200] for p in str(path).replace('\\','/').split('/') if p not in('','.','..')]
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
    ref=p[3] if p[2:3]==['tree'] and len(p)>3 else 'HEAD';under='/'.join(p[4:]) if ref!='HEAD' else ''
    d=data(f'{api}/git/trees/{Q(ref)}?recursive=1')
    return r,[row(t['path'],f'https://github.com/{Q(o)}/{Q(r)}/raw/{Q(ref)}/{Q(t["path"])}',t.get('size')) for t in d.get('tree',[]) if t['type']=='blob' and t['path'].startswith(under+'/' if under else '')]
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
def quote(p):
    "sftp 命令里的文件名：引号和反斜杠要转义，引号里的通配符 sftp 会自己处理"
    if re.search(r'[\x00-\x1f]',p):raise Stop('missing')
    return '"'+re.sub(r'([\\"])',r'\\\1',p)+'"'
def sftp(url,user,pw,commands,root,extra=()):
    u=U.urlsplit(url);user=U.unquote(u.username or '') or user
    if not u.hostname or u.hostname.startswith('-') or user.startswith('-') or re.search(r'[\s\x00-\x1f]',user):raise Stop('missing')
    # 第一次连接⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时记住对方的密钥，以后变了就拒绝。没有密码时使用用户自己的 SSH 密钥
    a=['/usr/bin/sftp','-oLogLevel=ERROR','-oStrictHostKeyChecking=accept-new',f'-oUserKnownHostsFile="{root}/known_hosts" ~/.ssh/known_hosts','-oConnectTimeout=15','-oServerAliveInterval=15','-oNumberOfPasswordPrompts=1','-oBatchMode='+('no' if pw else 'yes'),*extra]
    if os.path.exists(root+'/ssh_config'):a[1:1]=['-F',root+'/ssh_config']
    if u.port:a+=['-P',str(u.port)]
    if user:a+=['-oUser='+user]
    env={k:v for k,v in os.environ.items() if k in('HOME','USER','PATH','SSH_AUTH_SOCK','TMPDIR')}
    env['LC_ALL']='en_US.UTF-8'
    if pw:env.update(SSH_ASKPASS=os.path.join(os.path.dirname(os.path.abspath(__file__)),'askpass'),SSH_ASKPASS_REQUIRE='force',FLUX_PW=pw,DISPLAY=':0')
    return subprocess.Popen(a+['-b','-','--',f'[{u.hostname}]' if ':' in u.hostname else u.hostname],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,env=env),commands
def talk(p,commands,limit=60):
    # 被暂停或 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠Mac Download Manager 退出时，把 sftp 一起结束
    signal.signal(signal.SIGTERM,lambda *_:(p.kill(),os._exit(1)));home=os.getppid();end=time.time()+limit if limit else None;send='\n'.join(commands).encode()+b'\n'
    while True:
        try:o,e=p.communicate(send,1);break
        except subprocess.TimeoutExpired:
            if os.getppid()!=home or end and time.time()>end:p.kill();raise Stop('network') from None
    if p.returncode:
        e=e.decode('utf8','replace')
        raise Stop('changed' if 'IDENTIFICATION HAS CHANGED' in e or 'Host key verification failed' in e else 'login' if 'Permission denied' in e else 'missing' if re.search('not found|No such file',e) else 'network')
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
def main(job):
    url,user,pw=job['url'],job.get('user') or '',job.get('password') or '';u=U.urlsplit(url);h=(u.hostname or '').lower().removeprefix('www.');p=[U.unquote(x) for x in u.path.split('/') if x]
    if u.scheme=='sftp':return remote(url,user,pw,job['root'])
    if u.scheme not in('http','https'):raise Stop('missing')
    if h=='github.com' and len(p)>1:return github(u,p)
    if h in('huggingface.co','hf.co') and p:return hugging(u,p)
    if h=='archive.org' and p[:1] in(['details'],['download']):return archive(u,p)
    if h=='dropbox.com' and len(p)>1:return dropbox(u,p)
    if h=='drive.google.com':return drive(u,p)
    if h=='pixeldrain.com' and len(p)==2:return pixel(u,p)
    return dav(url,user,pw)
if __name__=='__main__':
    job=json.loads(sys.stdin.readline())
    try:
        if job.get('part'):fetch(job)
        else:
            t,f=main(job);seen={};f=[seen.setdefault(x['path'],x) for x in f if x['path'] and x['path'] not in seen]
            print(json.dumps(dict(title=clean(t).replace('/','_') or 'files',files=f[:LIMIT],more=len(f)>LIMIT)))
    except Stop as e:print(json.dumps(dict(error=str(e))));sys.exit(3)
    except (KeyError,TypeError,IndexError,AttributeError,ValueError):print(json.dumps(dict(error='missing')));sys.exit(3)
