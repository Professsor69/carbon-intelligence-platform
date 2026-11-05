import functools
import http.server
import os
import socketserver
import sys

PORT = 3000
DIRECTORY = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "frontend", "build", "web"))

class NoCacheHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate')
        self.send_header('Pragma', 'no-cache')
        self.send_header('Expires', '0')
        self.send_header('Access-Control-Allow-Origin', '*')
        super().end_headers()

if __name__ == '__main__':
    handler_factory = functools.partial(NoCacheHandler, directory=DIRECTORY)
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.ThreadingTCPServer(('0.0.0.0', PORT), handler_factory) as httpd:
        print(f"Serving {DIRECTORY} on port {PORT}")
        sys.stdout.flush()
        httpd.serve_forever()
