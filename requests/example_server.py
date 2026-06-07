import json
from http.server import BaseHTTPRequestHandler, HTTPServer

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass

    def _send(self, code, obj, extra=None):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        if extra:
            for k, v in extra.items():
                self.send_header(k, v)
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/notfound":
            return self._send(404, {"error": "nope"})
        self._send(200, {"method": "GET", "path": self.path,
                         "ua": self.headers.get("User-Agent", ""),
                         "host": self.headers.get("Host", "")},
                   extra={"X-Custom": "hi"})

    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(n).decode()
        self._send(201, {"method": "POST", "got": raw,
                         "ct": self.headers.get("Content-Type", "")})

    def do_PUT(self):
        n = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(n).decode()
        self._send(200, {"method": "PUT", "got": raw})

    def do_DELETE(self):
        self._send(200, {"method": "DELETE"})

HTTPServer(("127.0.0.1", 8077), H).serve_forever()
