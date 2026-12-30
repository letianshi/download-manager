# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""其他浏览器启动桥接程序时，连接状态记在各自的文件里。用假的浏览器应用启动，不需要安装它们。"""
import json,os,plistlib,struct,subprocess,tempfile
from pathlib import Path
A=Path(__file__).resolve().parents[1]/'DownloadManager.app/Contents/Resources/bridge-host';ID='chrome-extension://knpplbgcnagfcnhepjaefcgjaeicjcai/'
SRC='''#include <spawn.h>
#include <sys/wait.h>
extern char **environ;int main(int c,char**v){pid_t p;int s=1;if(posix_spawn(&p,v[1],0,0,v+1,environ))return 9;waitpid(p,&s,0);return WEXITSTATUS(s);}'''
with tempfile.TemporaryDirectory(prefix='flux-br-') as t:
    t=Path(t);(t/'b.c').write_text(SRC);subprocess.run(['clang',t/'b.c','-o',t/'b'],check=True,env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools'))
    for name,id,want in(('Microsoft Edge','com.microsoft.edgemac','connected-com.microsoft.edgemac.json'),('Brave Browser','com.brave.Browser','connected-com.brave.Browser.json'),('Google Chrome','com.google.Chrome','chrome-connected.json'),('Firefox','org.mozilla.firefox','connected-org.mozilla.firefox.json'),('Other','../../evil','chrome-connected.json')):
        c=t/(name+'.app')/'Contents';(c/'MacOS').mkdir(parents=True);x=c/'MacOS'/name;x.write_bytes((t/'b').read_bytes());x.chmod(0o755);(c/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleIdentifier=id,CFBundleExecutable=name)))
        h=t/('home '+name);r=h/'Library/Application Support/FluxLocal';r.mkdir(parents=True);m=json.dumps(dict(pending=True,installed='0.25.1')).encode()
        subprocess.run([x,A,*([str(t/'host.json'),'download-manager@lts'] if name=='Firefox' else [ID])],input=struct.pack('=I',len(m))+m,capture_output=True,timeout=20,env=dict(HOME=str(h),CFFIXED_USER_HOME=str(h),PATH='/usr/bin:/bin'))
        got=[p.name for p in r.glob('*connected*')];assert got==[want],(name,got);assert json.loads((r/want).read_text())['version']=='0.25.1'
print('PASS 各浏览器的连接状态')
