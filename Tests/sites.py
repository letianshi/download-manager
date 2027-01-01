# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""各网站的特殊情况：直播标记、预览图、试听片段、Coub、Twitch 聊天记录、字幕并行、播客平台、抓取器能去哪些地址。不联网。"""
import importlib.util,io,json,contextlib,sys,threading,time
from pathlib import Path
sys.dont_write_bytecode=True;R=Path(__file__).resolve().parents[1]/'DownloadManager.app/Contents/Resources';sys.path.insert(0,str(R/'modules'))
def load(n):s=importlib.util.spec_from_file_location('flux_'+n,R/(n+'.py'));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
E=load('engine');import yt_dlp
seen=[];E.plain_result=lambda self,info,download=True:seen.append(info)
def result(**k):E.process_video_result(None,k);return seen[-1]
F=lambda e,**k:dict(ext=e,url='x',**k)
assert result(extractor='huya:live',formats=[F('flv')])['is_live'] is True and 'is_live' not in result(extractor='huya:live',duration=9,formats=[F('flv')]) and 'is_live' not in result(extractor='huya:video',formats=[F('mp4')])
assert [x['ext'] for x in result(extractor='Weibo',formats=[F('jpg'),F('mp4')])['formats']]==['mp4'] and len(result(extractor='x',formats=[F('jpg')])['formats'])==1
song=lambda size,**k:result(extractor='netease:song',duration=212,formats=[F('mp3',filesize=size)],**k)
song(3_400_000)
try:song(721_023);raise SystemExit('试听片段没有说明')
except yt_dlp.utils.DownloadError as e:assert 'FLUXPREVIEW' in str(e)
print('PASS 直播标记、预览图和试听片段')
class Y:
    def __init__(s,**p):s.params=p
E.plain_dl=lambda self,name,info,*a,**k:('下载',dict(self.params))
import os;os.environ['FLUX_LIVE']='1';err=io.StringIO()
with contextlib.redirect_stderr(err):
    try:E.dl(Y(),'a',dict(is_live=True));raise AssertionError('直播没有交给应用')
    except SystemExit as e:assert e.code==3
assert 'FLUXLIVE' in err.getvalue() and E.dl(Y(live_from_start=True),'a',dict(is_live=True))[0]=='下载' and E.dl(Y(),'a',{})[1]=={}
assert E.dl(Y(),'a',dict(extractor='Coub'))[1]['postprocessor_args']['merger']==['-shortest'];print('PASS 直播交给应用，Coub 按画面收尾')
top=[0,0];lock=threading.Lock();rates=[]
def one(self,info,name):
    with lock:top[0]+=1;top[1]=max(top);rates.append(self.params['concurrent_fragment_downloads'])
    time.sleep(.05)
    with lock:top[0]-=1
    (k,v),=info['requested_subtitles'].items();v['filepath']=k;return None if k=='bad' else [(k,k)]
E.plain_subs=one;y=Y(concurrent_fragment_downloads=4);subs=lambda *l,p='m3u8_native':dict(requested_subtitles={k:dict(protocol=p) for k in l})
i=subs(*'abcdef');assert E.write_subs(y,i,'n')==[(k,k) for k in 'abcdef'] and 1<top[1]<=4 and set(rates)=={6} and y.params['concurrent_fragment_downloads']==4 and i['requested_subtitles']['a']['filepath']=='a'
assert E.write_subs(y,subs('a','bad'),'n') is None;E.plain_subs=lambda *a:'原样';assert E.write_subs(y,subs('a','b',p='https'),'n')=='原样'==E.write_subs(y,{},'n');print('PASS 字幕并行取')
# 聊天记录：每页 20 条，第 100 秒有 30 条挤在一起
all_=sorted([(i*7,f'm{i}') for i in range(400)]+[(100,f's{i}') for i in range(30)])
class T:
    asks=0
    def _download_base_gql(s,vid,ops,note,fatal=True):
        v=ops[0]['variables'];assert vid=='9' and v['videoID']=='9';T.asks+=1
        l=[x for x in all_ if x[0]>=v['contentOffsetSeconds']][:40]
        return [dict(data=dict(video=dict(comments=dict(edges=[dict(node=dict(id=n,contentOffsetSeconds=t,commenter=None if n=='m3' else dict(displayName='某人'),message=dict(fragments=[dict(text=n),dict(text='!')]))) for t,n in l],pageInfo=dict(hasNextPage=bool(l) and l[-1]!=all_[-1])))))]
c=E.twitch_chat(T(),'9',2800);assert len(c)==430 and [x['contentOffsetSeconds'] for x in c]==sorted(t for t,_ in all_) and c[0]['message']['fragments']==[dict(text='m0'),dict(text='!')] and T.asks<60,(len(c),T.asks)
assert len(E.twitch_chat(T(),'9',None))==430 and E.twitch_chat(T(),'9',2800,-1)==[];T._download_base_gql=lambda *a,**k:[dict(errors=1)];assert E.twitch_chat(T(),'9',60)==[];print('PASS Twitch 聊天记录')
P=load('feeds');import urllib.parse as U;asked=[]
rss=b'<rss><channel><title>P</title><item><title>E1</title><guid>1</guid><enclosure url="https://c.test/1.mp3"/></item></channel></rss>'
page=dict(props=dict(pageProps=dict(podcast=dict(title='酒馆',episodes=[dict(eid='a',title='一\n期',duration=60,enclosure=dict(url='https://m.test/a.m4a')),dict(eid='b',title='私',isPrivateMedia=True,enclosure=dict(url='https://m.test/b.m4a')),dict(eid='c',title='无')]))))
def fetch(u,most=0):
    asked.append(u)
    if 'itunes.apple.com' in u:return json.dumps(dict(results=[dict(feedUrl='https://f.test/rss')] if 'id=12' in u else [])).encode(),u
    return (rss if 'f.test' in u else b'<script id="__NEXT_DATA__" type="x">'+json.dumps(page).encode()+b'</script>'),u
P.fetch=fetch;a=P.main('https://podcasts.apple.com/cn/podcast/x/id12');assert a['title']=='P' and a['entries'][0]['url']=='https://c.test/1.mp3' and 'country=cn' in asked[0],a
assert P.main('https://podcasts.apple.com/podcast/id3')=={'error':'missing'} and 'country=us' in asked[-1]
b=P.main('https://www.xiaoyuzhoufm.com/podcast/6');assert b==dict(title='酒馆',entries=[dict(id='a',url='https://m.test/a.m4a',title='一 期',video=False,length=60)]),b;page['props']={};assert P.main('https://www.xiaoyuzhoufm.com/podcast/6')=={'error':'network'};print('PASS 苹果播客和小宇宙订阅')
G=load('grabber');away='https://a.com/'
for u in('https://b.com/x','http://8.8.8.8/x'):assert G.outside(u,away),u
for u in('http://127.0.0.1/x','http://192.168.1.1/','http://router/x','http://nas.local/','http://[::1]/','http://[fe80::1]/','http://2130706433/','http://0x7f.1/','ftp://b.com/','http://u:p@b.com/','file:///etc/hosts','https://b.com/'+'a'*4000):assert not G.outside(u,away),u
assert G.outside('http://127.0.0.1:81/x','http://127.0.0.1:80/');print('PASS 抓取器不去本机和内网')
