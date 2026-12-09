"""Local-only HTTP fixture: exact assets and same-length corruption."""
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]/"build/qa/pseries4/packs"
manifest=json.loads((root/"manifest.json").read_text())
allowed={r["file"] for r in manifest.values()}
class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        parts=self.path.split("/")
        if len(parts)!=3 or parts[1] not in ("packs","bad") or parts[2] not in allowed:
            self.send_error(404); return
        data=(root/parts[2]).read_bytes()
        if parts[1]=="bad":
            data=bytes([data[0]^1])+data[1:]
        self.send_response(200)
        self.send_header("Content-Type","application/octet-stream")
        self.send_header("Content-Length",str(len(data)))
        self.end_headers()
        self.wfile.write(data)
ThreadingHTTPServer(("127.0.0.1",4194),Handler).serve_forever()
