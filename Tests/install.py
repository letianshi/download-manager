# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""终端安装脚本：全新安装、更新、校验不符、断网、半截脚本、Download Manager 正在运行、同名软件；用本机服务器和小安装包，不碰“应用程序”。"""
import hashlib,http.server,os,plistlib,subprocess,tempfile,threading,time
from functools import partial
from pathlib import Path
G=Path(__file__).resolve().parents[1];SH=(G/'install.sh').read_text()
class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a):pass
    hang=set()
    def do_GET(self):
        # 连上了却一直不给数据
        if self.path in self.hang:self.hang.discard(self.path);self.send_response(200);self.send_header('Content-Length','100');self.end_headers();time.sleep(40);self.close_connection=True;return
        super().do_GET()
def app(d,version,id='local.flux.macdownload'):
    c=d/'Download Manager.app/Contents';(c/'MacOS').mkdir(parents=True);b=c/'MacOS/DownloadManager';b.write_text('#!/bin/sh\nsleep 30\n');b.chmod(0o755)
    (c/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleIdentifier=id,CFBundleExecutable='DownloadManager',CFBundlePackageType='APPL',CFBundleShortVersionString=version)))
    subprocess.run(['codesign','-f','-s','-',str(d/'Download Manager.app')],check=True,capture_output=True)
with tempfile.TemporaryDirectory(prefix='flux-install-') as t:
    t=Path(os.path.realpath(t));w=t/'web';w.mkdir();dest=t/'My Apps'
    # 和真实系统一样：临时目录经过符号链接，末尾带斜杠
    L=t/'link';L.symlink_to(t)
    s=http.server.ThreadingHTTPServer(('127.0.0.1',0),partial(Quiet,directory=str(w)));threading.Thread(target=s.serve_forever,daemon=True).start()
    base=f'http://127.0.0.1:{s.server_port}'
    def release(v,cpu="",**k):
        for f in w.iterdir():f.unlink()
        d=t/('src'+v+k.get('id',''));app(d,v,**k);f=w/f'DownloadManager-{v}{cpu}.dmg';other=f'DownloadManager-{v}{"" if cpu else "-Intel"}.dmg'
        subprocess.run(['hdiutil','create','-quiet','-volname','DMTest','-srcfolder',str(d),'-fs','HFS+',str(f)],check=True)
        (w/'SHA256SUMS.txt').write_text(f'{"1"*64}  {other}\n{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.name}\n{"0"*64}  ffmpeg-9.0.tar.xz\n');return f
    def run(script=SH,base=base,lang='zh',loc='en_US.UTF-8',cpu='1'):  # 和“终端”一样用 UTF-8；这时系统自带的 bash 会把 $变量 后面的中文当成变量名
        r=subprocess.run(['/bin/bash'],input=script,text=True,capture_output=True,timeout=60,env=dict(PATH='/usr/bin:/bin:/usr/sbin:/sbin',HOME=str(t),TMPDIR=str(L)+'/',DM_BASE=base,DM_DIR=str(dest),DM_NO_OPEN='1',DM_LANG=lang,LANG=loc,FLUX_CPU=cpu,DM_STALL='2'))
        # 每次运行后都不留临时文件，也不留挂载的镜像
        left=[p.name for p in dest.glob('.dm*')]+[p.name for p in t.glob('dm.*')];assert not left,(left,r.stderr)
        # 已经推出的镜像偶尔会在系统的列表里多留一会儿；几秒后还在才是真的没推出
        for n in range(25):
            if str(t) not in (o:=subprocess.run(['hdiutil','info'],capture_output=True,text=True).stdout):break
            time.sleep(.2)
        else:raise AssertionError(o)
        return r.returncode,r.stdout+r.stderr
    ver=lambda:plistlib.loads((dest/'Download Manager.app/Contents/Info.plist').read_bytes())['CFBundleShortVersionString']
    # 校验文件里两种芯片都有，只装适合这台 Mac 的
    release('0.9',cpu='-Intel');c,o=run();assert c==1 and '下载失败' in o and not (dest/'Download Manager.app').exists(),o
    c,o=run(cpu='0');assert c==0 and ver()=='0.9',o
    release('1.0');c,o=run(cpu='0');assert c==1 and ver()=='0.9',o
    Quiet.hang.add('/SHA256SUMS.txt');w0=time.time();c,o=run();assert c==0 and ver()=='1.0' and not Quiet.hang and time.time()-w0<20,o
    c,o=run();assert c==0 and '已安装 Download Manager 1.0' in o and ver()=='1.0',o
    for lang,loc in(('en','en_US.UTF-8'),('zh','zh_CN.UTF-8'),('zh','C')):c,o=run(lang=lang,loc=loc);assert c==0 and 'unbound' not in o and ('Installed Download Manager 1.0: ' if lang=='en' else '已安装 Download Manager 1.0：')+str(dest) in o,o
    assert 'quarantine' not in subprocess.run(['xattr','-r',str(dest/'Download Manager.app')],capture_output=True,text=True).stdout
    f=release('1.1');b=bytearray(f.read_bytes());b[len(b)//2]^=1;f.write_bytes(b)
    c,o=run();assert c==1 and '校验不一致' in o and ver()=='1.0',o
    for id in('other.app','other.id'):release('1.2',id=id);c,o=run();assert c==1 and '不是 Download Manager' in o and ver()=='1.0',o  # .app 结尾时镜像根目录里没有 Download Manager.app
    c,o=run(base=base+'/missing',lang='en');assert c==1 and 'Not installed: download failed' in o and ver()=='1.0',o
    f=release('1.3')
    for n in(len(SH)//3,len(SH)*2//3,SH.rindex('main')):
        run(SH[:n]);assert ver()=='1.0','半截脚本不应改动已安装的版本'
    p=subprocess.Popen([str(dest/'Download Manager.app/Contents/MacOS/DownloadManager')])
    try:time.sleep(.3);c,o=run();assert c==1 and '请先退出 Download Manager' in o and ver()=='1.0' and p.poll() is None,o
    finally:p.kill();p.wait()
    c,o=run();assert c==0 and ver()=='1.3',o
    # 从改名前的版本更新：旧应用开着时不动，关掉后换成新名字；别人的同名应用不碰
    W=dest/'Mac Download Manager.app';(dest/'Download Manager.app').rename(W);p=subprocess.Popen([str(W/'Contents/MacOS/DownloadManager')])
    try:time.sleep(.3);c,o=run();assert c==1 and '请先退出 Download Manager' in o and W.exists() and not (dest/'Download Manager.app').exists() and p.poll() is None,o
    finally:p.kill();p.wait()
    c,o=run(base=base+'/missing');assert c==1 and W.exists() and not (dest/'Download Manager.app').exists(),o
    c,o=run();assert c==0 and ver()=='1.3' and not W.exists(),o
    app(t/'other','5',id='someone.else');(t/'other/Download Manager.app').rename(W);c,o=run();assert c==0 and ver()=='1.3' and W.exists(),o
    (dest/'Download Manager.app').rename(t/'gone');app(dest,'9',id='someone.else');c,o=run();assert c==1 and '另一个软件' in o and ver()=='9',o
    s.shutdown()
print('PASS 终端安装脚本')
