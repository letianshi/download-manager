# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""启动 yt-dlp，并拆开套在 PNG 图片里的分段视频。
部分网站把 HLS 清单和 TS 分段放进 PNG 的 roUd 数据块（首字节最低位为 1 时再经 zlib 压缩），本身未加密。
只处理图片类型且确有该数据块的响应，其余响应原样返回。"""
import io,re,struct,sys,zlib
import yt_dlp
from yt_dlp.networking import Response
revision='6c7473fb00aff6741f8c'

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
import os
if os.environ.get('FLUX_IF'):
    bound(os.environ['FLUX_IF'])
    # FFmpe⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠g 自己联网时不能绑定接口，所以不让它下载
    import yt_dlp.downloader.external as external
    def refuse(*a,**k):raise yt_dlp.utils.DownloadError('FLUXVPN')
    external.FFmpegFD.real_download=external.FFmpegFD._call_downloader=refuse
LIMIT=256*1024*1024
def unwrap(data):
    if data[:8]!=b'\x89PNG\r\n\x1a\n':
        return tail(data,1) if data[:3]==b'\xff\xd8\xff' or data[:4] in(b'GIF8',b'RIFF') or data[:2]==b'BM' else None
    pos=8
    while pos+12<=len(data):
        size,tag=struct.unpack_from('>I4s',data,pos)
        if pos+12+size>len(data):return None
        if tag==b'roUd' and size:
            body=data[pos+9:pos+8+size]
            if not data[pos+8]&1:return body
            z=zlib.decompressobj();out=z.decompress(body,LIMIT)
            if not z.eof:raise ValueError('分段数据不完整')
            return out
        pos+=size+12
        if tag==b'IEND':break
    return tail(data,pos)

def tail(data,start):
    """图片数据后面直接接着的清单、TS 分段或 MP4 分段；找不到返回 None。"""
    at=data.find(b'#EXTM3U',start,start+262144)
    if at>=0:return data[at:]
    for i in range(start,min(start+262144,len(data)-564)):
        if data[i]==0x47 and data[i+188]==0x47 and data[i+376]==0x47 and data[i+564]==0x47:return data[i:]
        if data[i+4:i+8] in(b'ftyp',b'styp',b'moof') and i:return data[i:]

# 一个视频里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠留几条音轨：按语言各取最好的一条，原声排在最前
build=yt_dlp.YoutubeDL.build_format_selector
def tongues(formats,height,want):
    best={}
    for f in formats:
        if f.get('vcodec')=='none' and f.get('acodec')!='none' and f.get('format_id'):best[(f.get('language') or '').lower()]=f
    hit=lambda l:'all' in want or any(l==w or l.startswith(w+'-') for w in want)
    first=lambda f:(-(f.get('language_preference') or -1),)
    picks=sorted((f for l,f in best.items() if hit(l)),key=first)[:12];cap=f'[height<=?{height}]' if height else ''
    more=f'bv*{cap}+ba/b{cap}/b'
    if not picks:return more
    return f'(bv{cap}/bv*{cap})'+''.join('+ba[format_id="%s"]'%f['format_id'].replace('"','') for f in picks)+'/'+more
def build_format_selector(self,spec):
    if not isinstance(spec,str) or not spec.startswith('FLUXAUDIO:'):return build(self,spec)
    _,height,want=spec.split(':',2)
    return lambda ctx:build(self,tongues(list(ctx['formats']),int(height or 0),[w for w in want.split(',') if w]))(ctx)
yt_dlp.YoutubeDL.build_format_selector=build_format_selector
original=yt_dlp.YoutubeDL.urlopen
def urlopen(self,req):
    r=original(self,req)
    if not (r.headers.get('Content-Type') or '').lower().startswith('image/'):return r
    start=0
    if r.status==206:
        # 续传的字节⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠位置按拆壳后的内容计算，需取回完整分段再截取
        m=re.fullmatch(r'bytes=(\d+)-',req.headers.get('Range') or '') if hasattr(req,'headers') else None
        if not m:return r
        start=int(m[1]);r.close();req=req.copy();req.headers.pop('Range',None);r=original(self,req)
    data=r.read(LIMIT+1)
    if len(data)>LIMIT:raise ValueError('分段过大')
    body=unwrap(data);headers=dict(r.headers.items());status=r.status
    if body is None:body=data
    else:
        for k in list(headers):
            if k.lower() in('content-type','content-length','content-encoding','content-range','accept-ranges'):del headers[k]
        headers['Content-Type']='application/vnd.apple.mpegurl' if body.lstrip().startswith(b'#EXTM3U') else 'video/mp2t'
        if start and start<len(body):
            headers['Content-Range']=f'bytes {start}-{len(body)-1}/{len(body)}';body=body[start:];status=206
        headers['Content-Length']=str(len(body))
    return Response(io.BytesIO(body),r.url,headers,status=status)
yt_dlp.YoutubeDL.urlopen=urlopen

# 应用要求让⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠出网速时，在任务目录里写下 pace 文件；所有分段连接合计不超过这个速度
import threading,time
from yt_dlp.downloader.common import FileDownloader
gate=threading.Lock();turn=[0.0,0.0,0];own=threading.local()
def slow_down(self,start,now,count,plain=FileDownloader.slow_down):
    now=time.time();last=getattr(own,'at',None);own.at=(start,count)
    size=count-(last[1] if last and last[0]==start else 0)
    with gate:
        if now-turn[1]>.4:
            turn[1]=now
            try:
                with open('pace') as f:turn[2]=max(16384,int(f.read()))
            except (OSError,ValueError):turn[2]=0
        wait=0
        if turn[2] and size>0:turn[0]=max(turn[0],now)+size/turn[2];wait=turn[0]-now
    # 分几次等，⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠恢复全速后不用等完
    while wait>0:
        time.sleep(min(wait,1));wait-=1
        if not os.path.exists('pace'):
            with gate:turn[0]=0.0
            break
    return plain(self,start,None,count)
FileDownloader.slow_down=slow_down
BLOCK=8*1024*1024
def track(urls,referer):
    """返回第一个可用地址和它的大小。必须支持按范围读取，否则不能分块。"""
    import urllib.request
    last=None
    for url in urls:
        try:
            req=urllib.request.Request(url,headers={'Range':'bytes=0-0','Referer':referer,'User-Agent':'Mozilla/5.0'})
            with urllib.request.urlopen(req,timeout=15) as r:
                m=re.fullmatch(r'bytes 0-0/(\d+)',r.headers.get('Content-Range') or '')
                if r.status==206 and m and int(m[1])>0:return url,int(m[1])
                last=ValueError('server ignored range')
        except OSError as e:last=e
    raise last or ValueError('no track')
def playlist(url,size):
    """用字节范围清单描述一个完整文件：各块依次拼接即原文件。"""
    rows=['#EXTM3U','#EXT-X-VERSION:4','#EXT-X-TARGETDURATION:1']
    for at in range(0,size,BLOCK):rows+=['#EXTINF:1,',f'#EXT-X-BYTERANGE:{min(BLOCK,size-at)}@{at}',url]
    return '\n'.join([*rows,'#EXT-X-ENDLIST',''])
def load_tracks(path):
    """把播放器已取得的画面、声音地址写成引擎的输入，返回要替换的参数。"""
    import json,os
    with open(path) as f:job=json.load(f)
    formats=[];total=0
    for kind in('video','audio'):
        if not job.get(kind):continue
        url,size=track(job[kind],job['referer']);total+=size
        f=dict(format_id=kind,url=url,ext='mp4' if kind=='video' else 'm4a',protocol='m3u8_native',hls_media_playlist_data=playlist(url,size),http_headers={'Referer':job['referer']},filesize=size)
        f.update(dict(vcodec='hevc' if job.get('hevc') else 'h264',acodec='none') if kind=='video' else dict(vcodec='none',acodec='aac'))
        formats.append(f)
    print('FLUXSIZE',total,flush=True)
    info=path+'.info'
    with open(os.open(info,os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600),'w') as f:json.dump(dict(id='media',title='media',extractor='flux',extractor_key='Download Manager',formats=formats),f)
    both=len(formats)>1
    return ['-f','video+audio' if both else 'video','--fixup','never',*(['--postprocessor-args',('Merger' if both else 'VideoRemuxer')+':-tag:v hvc1'] if job.get('hevc') else []),'--load-info-json',info]
if __name__=='__main__':
    if '--flux-tracks' in sys.argv:
        i=sys.argv.index('--flux-tracks')
        try:sys.argv[i:i+2]=load_tracks(sys.argv[i+1])
        except Exception as e:sys.exit(f'ERROR: {type(e).__name__}: {e}')
    yt_dlp.main()
