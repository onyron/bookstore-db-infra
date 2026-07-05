from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

metrics_file = Path("/metrics/backup.prom")
default_metrics = """# HELP backup_last_success_timestamp_seconds Unix timestamp of the last successful backup
# TYPE backup_last_success_timestamp_seconds gauge
backup_last_success_timestamp_seconds 0
# HELP backup_last_size_bytes Size of the last successful backup in bytes
# TYPE backup_last_size_bytes gauge
backup_last_size_bytes 0
"""

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/metrics":
            self.send_response(404)
            self.end_headers()
            return
        body = default_metrics
        if metrics_file.exists():
            body = metrics_file.read_text(encoding="utf-8")
        payload = body.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; version=0.0.4; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, format, *args):
        return

HTTPServer(("0.0.0.0", 8000), Handler).serve_forever()