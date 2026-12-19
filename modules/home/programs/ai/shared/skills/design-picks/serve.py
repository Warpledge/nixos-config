#!/usr/bin/env python3
"""Serve a design picks folder on 127.0.0.1 for opencode's browser.

Usage: python3 serve.py <folder> [port]

GET serves the folder; an .html page without a doctype (the template's shape,
which the Artifact tool wraps on claude.ai) gets the same skeleton here.
POST /picks?page=<path> writes the page's Send picks payload beside it as
<page>.picks.txt (the line first, then the JSON), for the agent to read.
"""

import json
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, unquote, urlparse

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
SKELETON = (
    '<!doctype html><html lang="en"><head><meta charset="utf-8">'
    '<meta name="viewport" content="width=device-width,initial-scale=1,'
    'viewport-fit=cover"><style>body{margin:0}[hidden]{display:none!important}'
    "</style></head><body>"
)


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def page(self, raw):
        # Only files inside ROOT; the path comes from the browser.
        path = (ROOT / unquote(raw).lstrip("/")).resolve()
        if ROOT not in path.parents or path.suffix != ".html" or not path.is_file():
            return None
        return path

    def do_GET(self):
        path = self.page(urlparse(self.path).path)
        if path is None:
            return super().do_GET()
        body = path.read_text(encoding="utf-8")
        if not body.lstrip().lower().startswith("<!doctype"):
            body = SKELETON + body + "</body></html>"
        data = body.encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        url = urlparse(self.path)
        path = self.page(parse_qs(url.query).get("page", [""])[0])
        length = int(self.headers.get("Content-Length") or 0)
        if url.path != "/picks" or path is None or not 0 < length <= 65536:
            self.send_error(400)
            return
        try:
            payload = json.loads(self.rfile.read(length))
            text = str(payload["line"]) + "\n\n" + json.dumps(payload, indent=2) + "\n"
        except (ValueError, KeyError, TypeError):
            self.send_error(400)
            return
        path.with_name(path.name + ".picks.txt").write_text(text, encoding="utf-8")
        self.send_response(204)
        self.end_headers()


if __name__ == "__main__":
    print(f"Serving {ROOT} on http://127.0.0.1:{PORT}/", flush=True)
    ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
