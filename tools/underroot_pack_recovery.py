"""Local HTTP fault/recovery probe for the real optional-pack runtime."""
import functools, http.server, os, subprocess, threading
from pathlib import Path
root=Path(__file__).resolve().parents[1]
server=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(http.server.SimpleHTTPRequestHandler,directory=str(root/"build/web")))
threading.Thread(target=server.serve_forever,daemon=True).start()
try:
    subprocess.run([os.environ["BELLROOT_GODOT"],"--headless","--path",str(root),"--script","res://tools/underroot_pack_recovery.gd","--quit-after","3600","--",f"http://127.0.0.1:{server.server_port}"],check=True,timeout=90)
finally:
    server.shutdown()
    server.server_close()
