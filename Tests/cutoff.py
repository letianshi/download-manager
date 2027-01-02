# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""传到一半断开的内容不能当成完整的；链接列出的文件不漏、不丢扩展名；命令行等待的任务被移出列表时说明白。只用本机服务器，不连接外部网络。"""
import contextlib,datetime,http.server,importlib.util,io,json,os,struct,subprocess,sys,tempfile,threading,time,zipfile
from pathlib import Path
sys.dont_write_bytecode=True
R=Path(os.environ.get('FLUX_TEST_SOURCE') or Path(__file__).resolve().parents[1]/'Source')
def load(n):
    s=importlib.util.spec_from_file_location('x_'+n,R/(n+'.py'));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
T0=time.time()-60;tries={};Z=b''
class H(http.server.BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(*a):pass
    def cut(s,code=200,chunk=False,**h):
        "说好给很多，只给一点就断开"
        s.send_response(code);s.close_connection=True
        for k,v in h.items():s.send_header(k.replace('_','-'),v)
        if chunk:s.send_header('Transfer-Encoding','chunked')
        elif 'Content_Length' not in h:s.send_header('Content-Length','1000')
        s.end_headers();s.wfile.write(b'3e8\r\nshort' if chunk else b'short');s.wfile.flush();s.connection.shutdown(2)
    def send(s,b,code=200,**h):
        s.send_response(code);s.send_header('Content-Length',str(len(b)))
        for k,v in h.items():s.send_header(k.replace('_','-'),v)
        s.end_headers();s.wfile.write(b)
    def do_GET(s):
        n=tries[s.path]=tries.get(s.path,0)+1
        if s.path.endswith('.mpd'):
            at=datetime.datetime.fromtimestamp(T0,datetime.timezone.utc).isoformat()
            return s.send(f'<MPD xmlns="urn:mpeg:dash:schema:mpd:2011" type="dynamic" availabilityStartTime="{at}" minimumUpdatePeriod="PT1S"><Period start="PT0S"><AdaptationSet mimeType="video/mp4"><SegmentTemplate media="{s.path[1:-4]}-$Number$" timescale="1" duration="1" startNumber="1"/><Representation id="a" bandwidth="1"/></AdaptationSet></Period></MPD>'.encode())
        # 每个分段第一次都传到一半断开，再要一次才完整
        if s.path.startswith(('/chunk-','/short-')):return s.cut(chunk=s.path.startswith('/chunk')) if n==1 else s.send(b'%08d'%int(s.path[7:])*100)
        if s.path=='/list/':return s.cut(Content_Type='text/html')
        if s.path=='/a.zip':
            a,b=s.headers['Range'][6:].split('-');a=int(a);b=int(b or len(Z)-1);h=dict(Content_Range=f'bytes {a}-{b}/{len(Z)}',ETag='"z"')
            if b-a>5000 and tries.get('cut',0)<2:tries['cut']=tries.get('cut',0)+1;return s.cut(206,chunk=True,**h)
            return s.send(Z[a:b+1],206,**h)
        s.send(b'',404)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/'
L=load('listing')
with tempfile.TemporaryDirectory(prefix='flux-cut-') as t:
    t=Path(t);run=[]
    for k in('chunk','short'):
        d=t/k;d.mkdir();p=subprocess.Popen([sys.executable,'-I','-B',R/'dashlive.py'],stdin=subprocess.PIPE,stderr=subprocess.PIPE);p.stdin.write(json.dumps(dict(url=f'{B}{k}.mpd',dir=str(d),ffmpeg='/usr/bin/false')).encode()+b'\n');p.stdin.close();run.append((k,d,p))
    time.sleep(7)
    for k,d,p in run:
        alive=p.poll() is None
        if alive:p.terminate();p.wait(10)
        assert alive,(k,'录制中途退出',p.stderr.read()[-300:])
        b=(d/'rec.video').read_bytes();l=[int(b[i:i+8]) for i in range(0,len(b),800)];assert len(b)%800==0 and len(l)>3 and l==list(range(l[0],l[0]+len(l))),(k,len(b),l)
    # 目录网页只传来一半时要报错，不能给出不全的列表
    try:L.index(B+'list/','','');raise AssertionError('不全的目录被当成完整的')
    except L.Stop as e:assert str(e)=='network',e
    # ZIP 里取一个文件，中途断开后接着取；同名的以后面的为准
    o=io.BytesIO();big=os.urandom(200000)
    with zipfile.ZipFile(o,'w') as z:
        import warnings;warnings.simplefilter('ignore');z.writestr('big.bin',big);z.writestr('v.txt','old');z.writestr('v.txt','newer')
    Z=o.getvalue()
    try:L.zipped(B+'a.zip');raise AssertionError('ZIP 目录不全')
    except L.Stop as e:assert str(e)=='network',e
    tries['cut']=9;_,f=L.zipped(B+'a.zip');tries['cut']=1;f=L.apart(f);assert [(x['path'],x['size']) for x in f]==[('big.bin',200000),('v.txt',5)],f
    L.unzip(dict(url=f[0]['url'],zip=f[0]['zip'],part=str(t/'part')));assert (t/'part').read_bytes()==big and tries['cut']==2
# 文件名：按字节截短，扩展名留着；截短后重名的都留下
n=L.clean('夹/'+'长'*100+'.tar.gz').split('/');assert n[0]=='夹' and len(n[1].encode())<=200 and n[1].endswith('长.tar.gz'),n
f=L.apart([L.row('d/'+'x'*210+k+'.bin',B+k) for k in 'abc']+[L.row('d/y',B+'y')]*2);assert [x['url'][-1] for x in f]==list('abcy') and len({x['path'] for x in f})==4 and all(x['path'].startswith('d/') for x in f) and f[1]['path'].endswith('x.bin'),f
# GitHub：只问这个文件夹；分支名里可以有斜杠
asked=[];BLOB=dict(type='blob',path='in/a b.txt',size=3)
def data(u):
    u=u.removeprefix('https://api.github.com/repos/o/r/git/');asked.append(u)
    got={'trees/HEAD?recursive=1':dict(tree=[BLOB]),'trees/main:docs/x?recursive=1':dict(tree=[BLOB,dict(type='tree',path='in')]),'trees/feat%2Fnew%2Fui:docs?recursive=1':dict(tree=[BLOB]),'trees/feat%2Fnew%2Fui?recursive=1':dict(tree=[BLOB]),
         'matching-refs/heads/feat/':[dict(ref='refs/heads/feat/new/ui'),dict(ref='refs/heads/feat/new/uix')],'matching-refs/tags/feat/':[dict(ref='refs/tags/feat/new')],'matching-refs/heads/main/':[],'matching-refs/tags/main/':[]}.get(u)
    if got is None:raise L.Stop('missing')
    return got
L.data=data;look=lambda p:[(x['path'],x['url'].removeprefix('https://github.com/o/r/raw/')) for x in L.github(None,p.split('/'))[1]]
assert look('o/r')==[('in/a b.txt','HEAD/in/a%20b.txt')] and look('o/r/tree/main/docs/x')==[('docs/x/in/a b.txt','main/docs/x/in/a%20b.txt')] and len(asked)==2,asked
assert look('o/r/tree/feat/new/ui/docs')==[('docs/in/a b.txt','feat/new/ui/docs/in/a%20b.txt')] and look('o/r/tree/feat/new/ui')==[('in/a b.txt','feat/new/ui/in/a%20b.txt')]
try:look('o/r/tree/main/none');raise AssertionError('不存在的文件夹')
except L.Stop as e:assert str(e)=='missing'
# 命令行：下完才算完，被移出列表的要说明
C=load('cli');C.time.sleep=lambda s:None
def wait(*states):
    l=[dict(id='AB',finished=False,active=True,waiting=False,state='x',total=9,done=1)];seq=iter([l]+[[dict(l[0],**s)] if s is not None else [] for s in states]);C.call=lambda *a:{'items':next(seq)}
    try:return C.main(['wait','ab'])
    except C.Off as e:return str(e)
assert wait({},dict(finished=True))==0 and wait({},None)=='Stopped: removed from the list.' and wait(dict(done=9),None)==0
print('PASS 断开的传输、列出的文件名、GitHub 分支和命令行等待')
