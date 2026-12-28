# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""PNG 外壳拆解：本机站点提供清单和分段（压缩与未压缩），引擎合并后内容应与原分段一致；普通图片不改动。"""
import http.server,os,shutil,struct,subprocess,sys,tempfile,threading,zlib
from pathlib import Path
R=Path(__file__).resolve().parent.parent;A=R/'Flux.app/Contents'
FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
def chunk(t,d):return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
def wrap(d,z):return b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',b'\0'*13)+chunk(b'roUd',bytes([z])+(zlib.compress(d) if z else d))+chunk(b'IEND',b'')
with tempfile.TemporaryDirectory() as t:
    t=Path(t);src=t/'s.ts'
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=size=320x240:rate=25:duration=6','-f','lavfi','-i','sine=duration=6','-c:v','libx264','-g','25','-c:a','aac','-f','mpegts',src],check=True)
    raw=src.read_bytes();n=len(raw)//188//3*188;parts=[raw[:n],raw[n:2*n],raw[2*n:]]
    files={'/hls/abc':wrap(b'#EXTM3U\n#EXT-X-TARGETDURATION:2\n'+b''.join(b'#EXTINF:2,\n/%d.png\n'%i for i in range(3))+b'#EXT-X-ENDLIST\n',1)}
    for i,p in enumerate(parts):files[f'/{i}.png']=wrap(p,i%2)
    class H(http.server.BaseHTTPRequestHandler):
        def do_GET(s):
            b=files.get(s.path);s.send_response(200 if b else 404);s.send_header('Content-Type','image/png');s.send_header('Content-Length',str(len(b or b'')));s.end_headers();s.wfile.write(b or b'')
        def log_message(s,*a):pass
    h=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=h.serve_forever,daemon=True).start()
    e={'PYTHONPATH':str(A/'Resources/modules'),'PYTHONDONTWRITEBYTECODE':'1','PATH':'/usr/bin:/bin','HOME':str(t)}
    r=subprocess.run([sys.executable,'-P',R/'Source/engine.py','--ignore-config','--no-cache-dir','--fixup','never','--ffmpeg-location',A/'MacOS/ffmpeg','-o','out.%(ext)s',f'http://127.0.0.1:{h.server_port}/hls/abc'],cwd=t,env=e,capture_output=True,text=True)
    out=list(t.glob('out.*'));assert r.returncode==0 and len(out)==1,r.stderr[-800:]
    assert out[0].read_bytes()==raw,'合并内容不一致'
    sys.path.insert(0,str(A/'Resources/modules'));sys.path.insert(0,str(R/'Source'));sys.dont_write_bytecode=True
    import engine
    # 清单或分段⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠直接接在完整图片后面
    blank=wrap(b'x',0).replace(b'roUd',b'teXt');jpg=b'\xff\xd8\xff\xe0'+b'\0'*300+b'\xff\xd9'
    for head in(blank,jpg):
        assert engine.unwrap(head+raw)==raw and engine.unwrap(head+b'#EXTM3U\nx')==b'#EXTM3U\nx' and engine.unwrap(head) is None
    assert engine.unwrap(wrap(b'x',0)[:30]) is None and engine.unwrap(b'\x89PNG\r\n\x1a\n'+chunk(b'IEND',b'')) is None
print('PASS PNG 外壳清单与分段拆解后逐字节一致，普通图片不改动')
