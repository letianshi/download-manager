# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""解压带密码的压缩包。标准输入是 {file,to,passwords}，标准输出是 {ok:第几个密码（-1 表示不需要）} 或 {error:password|kind|bad}。
用系统自带的 tar。密码经管道交给它，不出现在进程参数里；tar 对错误密码会一直重问，所以看到第二次询问就停止。"""
import json,os,shutil,subprocess,sys,threading,time
ASK=b'Enter passphrase:'
def attempt(file,to,pw):
    os.makedirs(to)
    p=subprocess.Popen(['/usr/bin/tar','-x','-k','-f',file,'-C',to],stdin=subprocess.PIPE,stdout=subprocess.DEVNULL,stderr=subprocess.PIPE,start_new_session=True,env={'PATH':'/usr/bin:/bin','LC_ALL':'en_US.UTF-8'})
    if pw is not None:
        try:p.stdin.write(pw.encode()+b'\n');p.stdin.flush()
        except OSError:pass
    p.stdin.close();log=b'';again=False
    while True:
        b=os.read(p.stderr.fileno(),65536)
        if not b:break
        log+=b
        if log.count(ASK)>1:again=True;p.kill();break
        if len(log)>1<<20:p.kill();break
    p.stderr.close();code=p.wait()
    if code==0 and os.listdir(to):return 'ok'
    shutil.rmtree(to,ignore_errors=True)
    low=log.lower()
    if again or ASK in log or b'passphrase' in low:return 'password'
    return 'kind' if b'encrypt' in low else 'bad'
def main(q):
    r=attempt(q['file'],q['to'],None);last=r
    if r=='ok':return {'ok':-1}
    if r!='password':return {'error':r}
    for i,pw in enumerate(q['passwords']):
        if not pw or '\n' in pw or len(pw)>500:continue
        if attempt(q['file'],q['to'],pw)=='ok':return {'ok':i}
    return {'error':'password'}
if __name__=='__main__':print(json.dumps(main(json.load(sys.stdin))))
