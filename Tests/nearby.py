# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""互传文件：两个进程互相发现、经用户同意后传送、拒绝、取消、伪造请求、校验值，以及浏览器网页的收发。"""
import hashlib,http.client,json,os,queue,re,socket,ssl,subprocess,sys,tempfile,threading,time
from pathlib import Path
G=Path(__file__).resolve().parents[1]
s=socket.socket();s.bind(('',0));PORT=s.getsockname()[1];s.close()
class Side:
    def __init__(s,name,d):
        s.dir=d/name;s.dir.mkdir();s.q=queue.Queue();s.old=[]
        s.p=subprocess.Popen([sys.executable,'-I','-B',G/'Source/nearby.py'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
        threading.Thread(target=lambda:[s.q.put(json.loads(l)) for l in s.p.stdout],daemon=True).start()
        s.say(alias=name,home=str(s.dir),dir=str(s.dir/'in'),port=PORT);s.port=s.wait('ready')
    def say(s,**o):s.p.stdin.write(json.dumps(o)+'\n');s.p.stdin.flush()
    def wait(s,k,good=lambda v:True,t=15):
        end=time.time()+t
        while time.time()<end:
            try:o=s.q.get(timeout=max(0.01,end-time.time()))
            except queue.Empty:break
            if k in o and good(o[k]):return o[k]
        raise AssertionError('没有等到 '+k)
def raw(port,method,path,body=b'',secure=True):
    c=ssl._create_unverified_context();x=http.client.HTTPSConnection('127.0.0.1',port,context=c,timeout=10) if secure else http.client.HTTPConnection('127.0.0.1',port,timeout=10)
    x.request(method,path,body);r=x.getresponse();return r.status,r.read(),r
with tempfile.TemporaryDirectory() as d:
    d=Path(d);a,b=Side('甲',d),Side('乙',d);assert a.port!=b.port
    to=a.wait('device',lambda v:v['name']=='乙');back=b.wait('device',lambda v:v['name']=='甲');assert to['port']==b.port and back['port']==a.port and to['proto']=='https'
    big=d/'大文件.bin';big.write_bytes(os.urandom(5<<20)+b'x');small=d/'s.txt';small.write_text('');files=[dict(path=str(big),name='文件夹/大文件.bin'),dict(path=str(small),name='文件夹/../../.x')]
    def send(**k):a.say(cmd='send',files=files,**to,**k)
    send();q=b.wait('ask');assert q['name']=='甲' and q['count']==2 and q['bytes']==big.stat().st_size,q
    # 用户还没同意时不能上传，别的请求也要等
    assert raw(b.port,'POST',f'/api/localsend/v2/upload?sessionId={q["id"]}&fileId=0&token=',b'x')[0]==403
    assert raw(b.port,'POST','/api/localsend/v2/prepare-upload',json.dumps(dict(info=dict(alias='z'),files={'1':dict(id='1',fileName='a',size=1)})).encode())[0]==409
    b.say(cmd='answer',id=q['id'],yes=True);got=b.wait('received');assert got['all'] and a.wait('sent')['how']=='done'
    r=Path(got['path']);assert (r/'文件夹/大文件.bin').read_bytes()==big.read_bytes() and sorted(str(p.relative_to(r)) for p in r.rglob('*') if p.is_file())==['文件夹/_x','文件夹/大文件.bin'],list(r.rglob('*'))
    send();q=b.wait('ask');b.say(cmd='answer',id=q['id'],yes=False);assert a.wait('sent')['how']=='refused'
    # 指纹对不上的设备不发送
    a.say(cmd='send',files=files,**{**to,'id':'0'*64});assert a.wait('sent')['how']=='failed'
    # 校验值不一致、内容不完整的文件不留下
    body=lambda n,h:json.dumps(dict(info=dict(alias='丙'),files={'1':dict(id='1',fileName='/etc/x',size=n,sha256=h)})).encode();out=[]
    for n,h,data,want in((3,'0'*64,b'abc',422),(5,None,b'abc',500),(3,hashlib.sha256(b'abc').hexdigest(),b'abc',200)):
        t=threading.Thread(target=lambda:out.append(raw(b.port,'POST','/api/localsend/v2/prepare-upload',body(n,h))));t.start();q=b.wait('ask');assert q['files']==['etc/x'];b.say(cmd='answer',id=q['id'],yes=True);t.join();code,x,_=out.pop();x=json.loads(x);assert code==200
        assert raw(b.port,'POST',f'/api/localsend/v2/upload?sessionId={x["sessionId"]}&fileId=1&token={"0"*32}',data)[0]==403
        assert raw(b.port,'POST',f'/api/localsend/v2/upload?sessionId={x["sessionId"]}&fileId=1&token={x["files"]["1"]}',data)[0]==want,want
        if want!=200:assert raw(b.port,'POST',f'/api/localsend/v2/cancel?sessionId={x["sessionId"]}')[0]==200 and b.wait('closed')==x['sessionId'] and not (d/'乙/in'/x['sessionId']).exists()
    assert (Path(b.wait('received')['path'])/'etc/x').read_bytes()==b'abc'
    assert raw(b.port,'POST','/api/localsend/v2/prepare-upload',b'[1')[0]==400 and raw(b.port,'GET','/x')[0]==404 and json.loads(raw(b.port,'GET','/api/localsend/v2/info')[1])['alias']=='乙'
    # 浏览器网页
    b.say(cmd='web',on=True,files=[dict(path=str(big),name='大<b>.bin')],words=['T','F','U','P']);port,key=b.wait('web').split('/')[:2];port=int(port)
    assert raw(port,'GET','/',secure=False)[0]==404 and raw(port,'GET','/wrong/',secure=False)[0]==404
    code,page,_=raw(port,'GET',f'/{key}/',secure=False);assert code==200 and '大&lt;b&gt;.bin'.encode() in page and b'<b>' not in page
    assert raw(port,'GET',f'/{key}/f/0',secure=False)[1]==big.read_bytes() and raw(port,'GET',f'/{key}/f/1',secure=False)[0]==404
    x=http.client.HTTPConnection('127.0.0.1',port);x.request('GET',f'/{key}/f/0',headers={'Range':'bytes=10-19'});r=x.getresponse();assert r.status==206 and r.read()==big.read_bytes()[10:20]
    assert raw(port,'POST',f'/{key}/u?name=..%2F..%2F%E7%85%A7%E7%89%87.jpg',b'photo',False)[0]==200;assert (Path(b.wait('received')['path'])/'照片.jpg').read_bytes()==b'photo'
    b.say(cmd='web',on=False);b.wait('web',lambda v:v=='')
    try:code=raw(port,'GET',f'/{key}/',secure=False)[0]
    except OSError:code=0
    assert code in(0,404)
    for x in(a,b):x.p.stdin.close();assert x.p.wait(10)==0
print('互传文件：互相发现、同意后传送、拒绝、伪造请求、指纹和校验值、浏览器收发通过')
