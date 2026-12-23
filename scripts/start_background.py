import subprocess, sys, time, os
import httpx

ROOT = r'C:\Users\user\Doubao\chats\2026-12-23\new-chat-1'
PY = os.path.join(ROOT, 'runtime', 'python', 'python.exe')
LOGP = os.path.join(ROOT, 'backend', 'data', 'server.log')
BACKEND = os.path.join(ROOT, 'backend')

# 先看是否已有服务在跑
try:
    r = httpx.get('http://127.0.0.1:8000/api/health', timeout=2)
    print('already running:', r.status_code)
    sys.exit(0)
except Exception:
    pass

for flag_name, flags in [
    ('BREAKAWAY+DETACHED+NEWGROUP', 0x01000000 | 0x00000008 | 0x00000200),
    ('DETACHED+NEWGROUP', 0x00000008 | 0x00000200),
]:
    log = open(LOGP, 'ab')
    try:
        p = subprocess.Popen(
            [PY, '-m', 'uvicorn', 'app.main:app', '--host', '0.0.0.0', '--port', '8000'],
            cwd=BACKEND, stdout=log, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
            creationflags=flags, close_fds=True,
        )
        print('started with', flag_name, 'pid=', p.pid)
    except Exception as e:
        print('failed', flag_name, type(e).__name__, str(e)[:120])
        log.close()
        continue
    for i in range(20):
        time.sleep(0.5)
        try:
            r = httpx.get('http://127.0.0.1:8000/api/health', timeout=2)
            print('health OK after', (i + 1) * 0.5, 's:', r.status_code, r.text[:180])
            sys.exit(0)
        except Exception:
            pass
    print('no response using', flag_name, 'poll=', p.poll())