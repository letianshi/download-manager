# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""读取一个订阅。标准输入是网址，标准输出是 {title,entries:[{id,url,title,video,length}]}、{page:true}（不是订阅，交给 yt-dlp）或 {error}。
支持 RSS 2.0、RSS 1.0 和 Atom。只取能直接下载的内容：附件、文件链接、磁力链接和 YouTube 视频。"""
import json,re,sys,urllib.error,urllib.parse as U,urllib.request as R
import xml.etree.ElementTree as X
FILE=re.compile(r'\.(zip|7z|rar|t?gz|tar|bz2|xz|iso|dmg|pkg|exe|msi|apk|pdf|epub|mp3|m4a|m4b|aac|ogg|opus|flac|wav|mp4|m4v|mov|mkv|webm|avi|torrent|jpe?g|png)$',re.I)
def local(e):return e.tag.rsplit('}',1)[-1].lower() if isinstance(e.tag,str) else ''
def text(e,*names):
    for n in names:
        for c in e:
            if local(c)==n and (c.text or '').strip():return c.text.strip()
    return ''
def seconds(e):
    "时长：播客的 itunes:duration（秒数或 1:02:03），或 media:content 的 duration"
    for c in e.iter():
        s=(c.text or '').strip() if local(c)=='duration' else c.get('duration') or '' if local(c)=='content' else ''
        if re.fullmatch(r'\d{1,6}(\.\d+)?|(\d{1,3}:)?\d{1,3}:\d\d',s):
            n=0
            for x in s.split(':'):n=n*60+float(x)
            if n>0:return int(n)
def video(u):return bool(re.fullmatch(r'(www\.|m\.)?youtube\.com|youtu\.be',U.urlsplit(u).hostname or ''))
def entry(e,base):
    links=[]
    for c in e:
        n=local(c)
        if n=='enclosure':links.append((0,c.get('url')))
        elif n=='link':links.append((0 if c.get('rel')=='enclosure' else 2,c.get('href') or c.text)) if c.get('rel') in(None,'alternate','enclosure') else None
        elif n=='content' and c.get('url'):links.append((1,c.get('url')))
        elif n=='group':links+=[(1,x.get('url')) for x in c if local(x)=='content' and x.get('url')]
        elif n in('magneturi','guid') and (c.text or '').startswith('magnet:'):links.append((0,c.text))
    for rank,u in sorted((x for x in links if x[1]),key=lambda x:x[0]):
        u=u.strip()
        if u.startswith('magnet:?'):pass
        else:
            u=U.urljoin(base,u);p=U.urlsplit(u)
            if p.scheme not in('http','https') or not p.hostname or p.username or len(u)>4000:continue
            # YouTu⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠be 的 media:content 是播放器地址，不是文件
            if rank==1 and video(u):continue
            if rank and not video(u) and not FILE.search(p.path):continue
        t=re.sub(r'[\x00-\x1f]+',' ',text(e,'title'))[:200]
        return dict(id=(text(e,'guid','id') or u)[:500],url=u,title=t,video=not u.startswith('magnet:') and video(u),length=seconds(e))
def parse(data,base):
    if re.search(rb'<!ENTITY',data[:20000]):raise ValueError
    r=X.fromstring(data)
    if local(r) not in('rss','rdf','feed'):raise ValueError
    ch=next((c for c in r if local(c)=='channel'),r)
    es=[c for p in ([r] if ch is r else [r,ch]) for c in p if local(c) in('item','entry')]
    return dict(title=text(ch,'title')[:120],entries=[x for x in (entry(e,base) for e in es[:300]) if x])
def fetch(u,most=8<<20):
    with R.urlopen(R.Request(u,headers={'User-Agent':'DownloadManager'}),timeout=25) as r:return r.read(most),r.geturl()
def show(p):
    """播客平台的节目页。苹果用它公开的目录接口查到节目自己的订阅地址；小宇宙的网页里带着最近几期的音频地址。不是这两家返回 None"""
    if p.hostname=='podcasts.apple.com' and (m:=re.search(r'/id(\d+)',p.path)):
        at=re.match(r'/([a-z]{2})/',p.path)
        r=(json.loads(fetch('https://itunes.apple.com/lookup?entity=podcast&country='+(at[1] if at else 'us')+'&id='+m[1])[0]).get('results') or [{}])[0];u=r.get('feedUrl') or ''
        return parse(*fetch(u)) if u.startswith(('http://','https://')) else dict(error='missing')
    if p.hostname in('www.xiaoyuzhoufm.com','xiaoyuzhoufm.com') and p.path.startswith('/podcast/'):
        m=re.search(rb'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>',fetch(p.geturl())[0],re.S);d=json.loads(m[1])['props']['pageProps']['podcast'] if m else {}
        l=[dict(id=x['eid'],url=x['enclosure']['url'],title=re.sub(r'[\x00-\x1f]+',' ',x.get('title') or '')[:200],video=False,length=int(x.get('duration') or 0) or None) for x in d.get('episodes') or [] if (x.get('enclosure') or {}).get('url','').startswith('https://') and not x.get('isPrivateMedia')]
        return dict(title=(d.get('title') or '')[:120],entries=l)
def main(url):
    p=U.urlsplit(url)
    if p.scheme not in('http','https') or not p.hostname or p.username:return dict(error='bad')
    try:
        if known:=show(p):return known
        with R.urlopen(R.Request(url,headers={'User-Agent':'DownloadManager','Accept':'application/rss+xml,application/atom+xml,application/xml;q=0.9,*/*;q=0.5'}),timeout=25) as r:d,base=r.read(8<<20),r.geturl()
    except urllib.error.HTTPError as e:return dict(error={401:'login',403:'login',404:'missing',429:'busy'}.get(e.code,'network'))
    except (OSError,ValueError,KeyError,TypeError,X.ParseError):return dict(error='network')
    try:return parse(d,base)
    except (ValueError,X.ParseError):pass
    # 网页里声明的订阅地址
    for t in re.findall(rb'<link\b[^>]*>',d[:400000],re.I) if not video(url) else []:
        t=t.decode('utf-8','replace');h=re.search(r'href=["\']([^"\']+)',t)
        if h and re.search(r'type=["\']application/(rss|atom)\+xml',t):
            u=U.urljoin(base,h[1].replace('&amp;','&'))
            if u!=url and U.urlsplit(u).scheme in('http','https'):
                try:
                    with R.urlopen(R.Request(u,headers={'User-Agent':'DownloadManager'}),timeout=25) as r:return parse(r.read(8<<20),r.geturl())
                except (OSError,ValueError,X.ParseError):break
    return dict(page=True)
if __name__=='__main__':print(json.dumps(main(sys.stdin.read().strip()),ensure_ascii=False))
