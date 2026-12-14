"""Start the downloaded Web edition on this computer only (Python 3.8+)."""
import http.server
import os
from pathlib import Path
import webbrowser

folder = Path(__file__).resolve().parent
allowed = {"/" + p.name for p in folder.glob("index.*") if p.is_file() and not p.is_symlink()}
host = "127.0.0.1"
port = 18873
url = f"http://{host}:{port}/"

class Player(http.server.SimpleHTTPRequestHandler):
    extensions_map = {".wasm": "application/wasm", ".pck": "application/octet-stream", ".js": "text/javascript"}

    def send_head(self):
        path = self.path.split("?", 1)[0]
        if self.headers.get("Host") != f"{host}:{port}" or (path != "/" and path not in allowed):
            return self.send_error(404)
        return super().send_head()

    def log_message(self, *_args):
        pass

if __name__ == "__main__":
    os.chdir(folder)
    if "/index.html" not in allowed:
        raise SystemExit("请在解压后的网页版目录中运行。 / Run from the extracted Web edition.")
    try:
        server = http.server.ThreadingHTTPServer((host, port), Player)
    except OSError:
        raise SystemExit("端口已占用，请先关闭旧窗口。 / Port in use. Close the previous session.")
    print("放学以后 · After School", url, "   Ctrl+C 退出 / stop", flush=True)
    if not os.getenv("AFTER_SCHOOL_NO_BROWSER"):
        webbrowser.open(url)
    with server:
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
