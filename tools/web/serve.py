"""Serves an HTML5 export on 127.0.0.1 for the tests.   python tools/web/serve.py <folder> <port> [threads]
With "threads" it sends the two headers that allow WebAssembly threads (the page is then "cross-origin isolated")."""
import functools, http.server, sys

H = http.server.SimpleHTTPRequestHandler
H.extensions_map.update({".js": "text/javascript", ".wasm": "application/wasm", ".json": "application/json", ".ogg": "audio/ogg"})


class Handler(H):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        if "threads" in sys.argv[3:]:
            self.send_header("Cross-Origin-Opener-Policy", "same-origin")
            self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        super().end_headers()


http.server.ThreadingHTTPServer.request_queue_size = 128
http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[2])), functools.partial(Handler, directory=sys.argv[1])).serve_forever()
