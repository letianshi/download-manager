# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Flux 动态传输数据完整性测试（第 2 步）。

只启动本机回环服务，使用临时目录，不读写 FluxLocal。
验收口径：退出码 0 时输出必须与服务器当前版本逐字节相同；
非 0 时 ranges.json 不得显示已完成，续传后必须逐字节相同。
用法：python3 Tests/integrity.py
"""
import json, os, signal, subprocess, sys, tempfile, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

code = Path(__file__).resolve().parents[1] / 'Source'
SIZE = 8 * 1048576
A = bytes((i * 7 + 3) % 251 for i in range(251)) * (SIZE // 251) + b'A' * (SIZE % 251)
B = bytes((i * 11 + 5) % 251 for i in range(251)) * (SIZE // 251) + b'B' * (SIZE % 251)
assert len(A) == len(B) == SIZE and A != B

S = dict(body=A, etag='"v1"', mode='ok', delay=0.03)
lock = threading.Lock()


class H(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'

    def log_message(self, *a):
        pass

    def do_GET(self):
        with lock:
            body, etag, mode, delay = S['body'], S['etag'], S['mode'], S['delay']
        if mode == 'html':
            page = b'<html>login</html>'
            self.send_response(200); self.send_header('Content-Type', 'text/html')
            self.send_header('Content-Length', str(len(page))); self.end_headers(); self.wfile.write(page); return
        rng = self.headers.get('Range', '')
        ifr = self.headers.get('If-Range')
        full = mode == 'norange' or not rng or (ifr is not None and ifr != etag and mode != 'ignore-ifrange')
        if full:
            a, b, status = 0, len(body) - 1, 200
        else:
            a, b = map(int, rng[6:].split('-')); status = 206
        self.send_response(status)
        self.send_header('ETag', etag)
        self.send_header('Content-Length', str(b - a + 1))
        if status == 206:
            self.send_header('Content-Range', f'bytes {a}-{b}/{len(body)}')
        if mode == 'gzip':
            self.send_header('Content-Encoding', 'gzip')
        self.end_headers()
        try:
            for i in range(a, b + 1, 65536):
                self.wfile.write(body[i:min(i + 65536, b + 1)]); time.sleep(delay)
        except OSError:
            self.close_connection = True


server = ThreadingHTTPServer(('127.0.0.1', 0), H)
server.handle_error = lambda *a: None  # 客户端被杀时的连接重置属预期
threading.Thread(target=server.serve_forever, daemon=True).start()
URL = 'http://127.0.0.1:%d/f.bin' % server.server_port


def cfg(tag='"v1"', **kw):
    c = dict(url=URL, size=SIZE, count=4, tag=tag, validator='ETag', timeout=6, retries=2)
    c.update(kw); return c


def start(c, wrapper=None):
    args = [sys.executable, '-I', '-B']
    args += ['-c', wrapper, str(code / 'transfer.py')] if wrapper else [str(code / 'transfer.py')]
    p = subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    p.stdin.write(json.dumps(c).encode()); p.stdin.close()
    return p


def run(c, wrapper=None):
    p = start(c, wrapper); err = p.stderr.read().decode(); return p.wait(timeout=120), err


def done():
    try:
        return sum(b - a for a, b, c in json.loads(Path('ranges.json').read_text())['ranges'])
    except (OSError, ValueError):
        return 0


def payload():
    return Path('payload').read_bytes() if Path('payload').exists() else b''


def setserver(**kw):
    with lock: S.update(kw)


results = []


def case(name, ok, detail):
    results.append((name, ok, detail))
    print(('通过' if ok else '失败'), name, detail, flush=True)


def fresh():
    for f in ('payload', 'ranges.json', 'ranges.next'):
        Path(f).unlink(missing_ok=True)
    setserver(body=A, etag='"v1"', mode='ok', delay=0.03)


with tempfile.TemporaryDirectory() as d:
    os.chdir(d)

    # 1 进程被⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ SIGKILL 后续传：模拟应用崩溃或被强制退出
    fresh(); setserver(delay=0.1); kills = []
    for t in (1.4, 1.4, 1.4):
        p = start(cfg()); time.sleep(t); p.kill(); p.wait(); kills.append(done())
    rc, _ = run(cfg())
    case('SIGKILL 三次后续传', kills[0] > 0 and kills[2] > kills[0] and rc == 0 and payload() == A, f'中断时已记录字节 {kills}，最终 rc={rc}')

    # 2 同长度⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠换 ETag，续传仍带旧标识：必须拒绝，不得拼接
    fresh(); setserver(delay=0.1); p = start(cfg()); time.sleep(1.4); p.kill(); p.wait(); before = done()
    setserver(body=B, etag='"v2"', delay=0.03)
    rc, _ = run(cfg('"v1"'))
    case('同长度换 ETag，旧标识续传', before > 0 and rc == 12 and done() < SIZE, f'中断前 {before} 字节，rc={rc}，记录 {done()}')
    rc, _ = run(cfg('"v2"'))
    case('换用新 ETag 重新开始', rc == 0 and payload() == B, f'rc={rc}，结果等于新版本={payload()==B}')

    # 3 下载过⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠程中服务器换版本
    fresh(); p = start(cfg()); time.sleep(0.3); setserver(body=B, etag='"v2"')
    rc = p.wait(timeout=60)
    ok = (rc == 0 and payload() == A) or (rc != 0 and done() < SIZE)
    case('传输中途换版本', ok, f'rc={rc}，记录 {done()}')

    # 4 服务器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠忽略 Range，返回 200 全量
    fresh(); setserver(mode='norange'); rc, _ = run(cfg())
    case('服务器忽略 Range', rc == 12 and done() == 0, f'rc={rc}，记录 {done()}')

    # 5 返回 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠200 HTML 登录页
    fresh(); setserver(mode='html'); rc, _ = run(cfg())
    case('返回 200 HTML', rc == 12 and done() == 0, f'rc={rc}')

    # 6 服务器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠忽略 If-Range，仍返回 206 但内容和 ETag 已换
    fresh(); setserver(delay=0.1); p = start(cfg()); time.sleep(1.4); p.kill(); p.wait(); before = done()
    setserver(body=B, etag='"v2"', mode='ignore-ifrange', delay=0.03); rc, _ = run(cfg('"v1"'))
    case('忽略 If-Range 的 206 新版本', before > 0 and rc == 12 and done() < SIZE, f'中断前 {before} 字节，rc={rc}')

    # 7 响应被压缩
    fresh(); setserver(mode='gzip'); rc, _ = run(cfg())
    case('Content-Encoding 变化', rc == 12, f'rc={rc}')

    # 8 磁盘写⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠满：写入约 3 MiB 后 pwrite 抛 ENOSPC（故障注入，不是真实满盘）
    fresh()
    inject = ("import errno,os,runpy,sys,threading\n"
              "n=[0];l=threading.Lock();real=os.pwrite\n"
              "def w(fd,data,pos):\n"
              " with l:\n"
              "  n[0]+=len(data)\n"
              "  if n[0]>3*1048576:raise OSError(errno.ENOSPC,'No space left on device')\n"
              " return real(fd,data,pos)\n"
              "os.pwrite=w;sys.argv=sys.argv[1:];runpy.run_path(sys.argv[0],run_name='__main__')\n")
    t0 = time.monotonic(); rc, err = run(cfg(), inject); spent = time.monotonic() - t0
    full_rc, kept = rc, done()
    rc, _ = run(cfg())
    case('磁盘写满：退出码 13、不重试、可续传', full_rc == 13 and spent < 1.5 and kept < SIZE and rc == 0 and payload() == A,
         f'满盘 rc={full_rc}，耗时 {spent:.1f}s，保留 {kept} 字节，错误信息={err.strip()[:60]!r}，释放后 rc={rc}')

    # 9 SIG⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠TERM（应用暂停）后续传
    fresh(); p = start(cfg()); time.sleep(0.3); p.terminate(); trc = p.wait(); kept = done()
    rc, _ = run(cfg())
    case('暂停（SIGTERM）后续传', rc == 0 and payload() == A, f'暂停 rc={trc}，保留 {kept}，续传 rc={rc}')

    # 10 落盘⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠快照：ranges 记录的进度不得超过实时进度，且记录的区间内容必须正确
    fresh(); p = start(cfg()); samples = []; bad = 0
    for _ in range(12):
        time.sleep(0.1)
        try:
            st = json.loads(Path('ranges.json').read_text())
        except (OSError, ValueError):
            continue
        rec = sum(b - a for a, b, c in st['ranges']); samples.append((rec, st.get('live')))
        data = payload()
        for a, b, c in st['ranges']:
            if data[a:b] != A[a:b]: bad += 1
    p.kill(); p.wait()
    ok = samples and all(l is not None and r <= l for r, l in samples) and bad == 0 and any(r < l for r, l in samples)
    case('落盘快照落后于实时进度', ok, f'采样 {len(samples)} 次，内容错误区间 {bad}，示例 {samples[2:4]}')
    rc, _ = run(cfg())
    case('快照中断后续传', rc == 0 and payload() == A, f'rc={rc}')

server.shutdown()
failed = [r for r in results if not r[1]]
print(f'\n{len(results) - len(failed)}/{len(results)} 通过')
sys.exit(1 if failed else 0)
