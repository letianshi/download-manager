# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Collect links from public pages on a single origin."""
import sys,json,urllib.request as request,urllib.parse as parse,urllib.robotparser as robots,time
from html.parser import HTMLParser
from collections import deque
from urllib.error import HTTPError
revision='6c7473fb00aff6741f8c'
class Page(HTMLParser):
    def __init__(self,base):
        super().__init__()
        self.base=base
        self.links=[]
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if tag=='base' and a.get('href'):self.base=parse.urljoin(self.base,a['href'])
        if tag in ('a','link','img','audio','video','source','iframe','embed','track','script'):
            for key in ('href','src','poster','data-src'):
                if a.get(key):self.links.append((a[key],tag))
def origin(u):
    p=parse.urlsplit(u)
    if p.username is not None or p.scheme not in ('http','https') or not p.hostname:return None
    return p.scheme,p.hostname,p.port or (443 if p.scheme=='https' else 80)
from pathlib import Path
from html import escape
import re,hashlib,tempfile,subprocess

class StaticPage(HTMLParser):
    allowed=set('a p div span img picture header footer article section nav blockquote ul ol li b i em strong main pre code br hr h1 h2 h3 h4 h5 h6 table thead tbody tr td th title link style details summary figure figcaption dl dt dd small time aside sup sub'.split())
    def __init__(self,base,mapping):
        super().__init__()
        self.base,self.mapping=base,mapping
        self.result=['<!doctype html><meta charset="utf-8"><meta http-equiv="Content-Security-Policy" content="default-src \'none\'; img-src \'self\' data: file:; style-src \'self\' \'unsafe-inline\' file:; font-src \'self\' file:; base-uri \'none\'; form-action \'none\'">']
        self.style=self.skip=False
    def target(self,value):
        if value.startswith('#'):return value
        try:
            link,anchor=parse.urldefrag(parse.urljoin(self.base,value))
            if link in self.mapping:return self.mapping[link]+('#'+parse.quote(anchor) if anchor else '')
        except ValueError:pass
        return ''
    def css(self,s):
        s=re.sub(r'@import[^;]*;','',s,flags=re.I)
        return re.sub(r'''url\(\s*['"]?([^'")]+)['"]?\s*\)''',lambda m:'url("'+self.target(m[1].strip())+'")',s,flags=re.I)
    def handle_starttag(self,tag,attrs):
        if tag=='script':self.skip=True
        if tag not in self.allowed:return
        if tag=='style':self.style=True
        if tag=='link' and dict(attrs).get('rel')!='stylesheet':return
        parts=[]
        for key,val in attrs:
            if not val:continue
            if key in ('href','src'):
                val=self.target(val)
                if not val:continue
            elif key=='style':val=self.css(val)
            elif key not in ('class','title','id','alt','rel','width','height','colspan','rowspan','lang','dir'):continue
            parts.append(key+'="'+escape(val,quote=True)+'"')
        self.result.append('<'+tag+' '+' '.join(parts)+'>')
    def handle_endtag(self,tag):
        if tag=='script':self.skip=False
        if tag=='style':self.style=False
        if tag in self.allowed:self.result.append('</'+tag+'>')
    def handle_data(self,data):
        if not self.skip:self.result.append(self.css(data) if self.style else escape(data))

def mirror(opts,docs,assets,read,rules,agent,site):
    if not docs:raise ValueError('没有可保存的 HTML 页面')
    folder=Path(opts['folder'])
    folder.mkdir(parents=True,exist_ok=True)
    dest=Path(tempfile.mkdtemp(prefix='MacDownloadManager-Offline-',dir=folder))
    names={u:('index.html' if i==0 else f'page-{i}.html') for i,u in enumerate(docs)}
    saved=failed=volume=0
    styles={}
    extensions={'image/jpeg':'jpg','image/png':'png','image/gif':'gif','image/webp':'webp','image/avif':'avif','text/css':'css','font/woff2':'woff2','font/woff':'woff','image/x-icon':'ico'}
    while assets and saved+failed<500 and volume<100000000:
        url=assets.popleft()
        try:
            if url in names or origin(url)!=site or not rules.can_fetch(agent,url):continue
            if opts['exclude'] and opts['exclude'].lower() in url.lower():continue
            time.sleep(max(.2,rules.crawl_delay(agent) or 0))
            with read(url) as r:
                ext=extensions.get(r.headers.get_content_type())
                if not ext:failed+=1;continue
                data=r.read(10000001)
                if len(data)>10000000 or volume+len(data)>100000000:failed+=1;continue
                name='asset-'+hashlib.sha256(url.encode()).hexdigest()[:24]+'.'+ext
                if ext=='css':
                    css=data.decode(r.headers.get_content_charset() or 'utf-8','replace')
                    styles[url]=css
                    for ref in re.findall(r'''url\(\s*['"]?([^'")]+)['"]?\s*\)''',css,flags=re.I):
                        if len(assets)<2000:assets.append(parse.urljoin(r.url,ref.strip()))
                else:(dest/name).write_bytes(data)
                names[url]=name;volume+=len(data);saved+=1
        except Exception:failed+=1
    for url,css in styles.items():(dest/names[url]).write_text(StaticPage(url,names).css(css))
    for url,(base,text) in docs.items():
        page=StaticPage(base,names);page.feed(text);page.close()
        file=dest/names[url];file.write_text(''.join(page.result))
        if sys.platform=='darwin':subprocess.run(['/usr/bin/xattr','-w','com.apple.quarantine',f'0083;{int(time.time()):x};Mac Download Manager;',str(file)],check=True)
    return dict(index=str(dest/'index.html'),resources=saved,skipped=failed+len(assets))

def scan(opts):
    root=opts['start']
    site=origin(root)
    if not site:raise ValueError('请输入有效的 HTTP 或 HTTPS 起始页')
    agent='MacDownloadManager'
    rules=robots.RobotFileParser()
    rules.parse([])
    class Redirect(request.HTTPRedirectHandler):
        def redirect_request(self,req,fp,code,msg,hdrs,url):
            if origin(url)!=site or not rules.can_fetch(agent,url):raise ValueError('已跳过跨站或受限跳转')
            return super().redirect_request(req,fp,code,msg,hdrs,url)
    op=request.build_opener(Redirect)
    def read(u):return op.open(request.Request(u,headers={'User-Agent':agent}),timeout=12)
    try:
        with read(parse.urljoin(root,'/robots.txt')) as r:
            rules=robots.RobotFileParser()
            rules.parse(r.read(512000).decode(errors='replace').splitlines())
    except HTTPError as e:
        if e.code not in (404,410):raise
    types=set(opts['types'].lower().replace(',',' ').replace('.','').split())
    found={}
    docs={};assets=deque();volume=0
    queue=deque([(root,0)])
    visited={root}
    count=errors=0
    while queue and count<opts['pages'] and len(found)<2000:
        u,depth=queue.popleft()
        if not rules.can_fetch(agent,u):continue
        if count:time.sleep(max(.3,rules.crawl_delay(agent) or 0))
        count+=1
        try:
            with read(u) as r:
                if r.headers.get_content_type() not in ('text/html','application/xhtml+xml'):continue
                page=Page(r.url)
                source=r.read(4000000).decode(r.headers.get_content_charset() or 'utf-8','replace')
                page.feed(source)
                if opts.get('offline'):
                    volume+=len(source)
                    if volume>40000000:raise ValueError('页面内容达到上限')
                    docs[u]=(page.base,source)
            for href,tag in page.links:
                if len(found)>=2000:break
                try:
                    link=parse.urldefrag(parse.urljoin(page.base,href))[0]
                    if origin(link)!=site or not rules.can_fetch(agent,link):continue
                    p=parse.urlsplit(link)
                    name=parse.unquote(p.path.split('/')[-1])
                    ext=name.lower().rpartition('.')[2] if '.' in name else ''
                    if opts['exclude'] and opts['exclude'].lower() in link.lower():continue
                    if opts.get('offline') and tag in ('img','link','source','video') and len(assets)<2000 and ext not in ('webm','mov','mp4','m3u8','mpd'):assets.append(link)
                    if ext and (ext in types or '*' in types):
                        if opts['exclude'] and opts['exclude'].lower() in link.lower():continue
                        found[link]=name
                    if tag in ('a','iframe') and ext in ('','html','htm','php','aspx','asp','jsp') and depth<opts['depth'] and link not in visited and len(visited)<500:
                        visited.add(link);queue.append((link,depth+1))
                except ValueError:continue
        except Exception:
            if count==1:raise
            errors+=1
    result=dict(links=sorted(found),pages=count,errors=errors)
    if opts.get('offline'):result.update(mirror(opts,docs,assets,read,rules,agent,site))
    return result
if __name__=='__main__':
    try:print(json.dumps(scan(json.load(sys.stdin))))
    except Exception as e:print(json.dumps(dict(error=str(e))))
