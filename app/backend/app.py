"""API backend de l'application de démonstration.

Serveur HTTP Python (bibliothèque standard) écoutant sur 127.0.0.1:5000, derrière nginx.

Routes :
  GET  /api/health  -> état du backend (utilisé par le health check de l'ALB)
  GET  /api/info    -> identité de l'instance (ID, zone, hôte)
  GET  /api/visits  -> nombre de visites et dernières visites (lues dans RDS)
  POST /api/visits  -> enregistre une visite dans RDS

Configuration : /etc/app/config.json (hôte, base, utilisateur, paramètre SSM, région).
Le mot de passe n'est jamais écrit sur disque : il est lu dans SSM Parameter Store.
"""
import json
import socket
import subprocess
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CONFIG_PATH = "/etc/app/config.json"
CA_PATH = "/etc/app/rds-ca.pem"


def imds(path):
    try:
        req = urllib.request.Request("http://169.254.169.254/latest/api/token", method="PUT",
                                     headers={"X-aws-ec2-metadata-token-ttl-seconds": "300"})
        token = urllib.request.urlopen(req, timeout=2).read().decode()
        req = urllib.request.Request(f"http://169.254.169.254/latest/meta-data/{path}",
                                     headers={"X-aws-ec2-metadata-token": token})
        return urllib.request.urlopen(req, timeout=2).read().decode()
    except Exception:
        return "inconnu"


INFO = {
    "instance_id": imds("instance-id"),
    "zone": imds("placement/availability-zone"),
    "hostname": socket.gethostname(),
}

try:
    with open(CONFIG_PATH) as f:
        CONFIG = json.load(f)
except Exception:
    CONFIG = {}

_password = None
_table_ready = False


def db_password():
    global _password
    if _password is None:
        _password = subprocess.run(
            ["aws", "ssm", "get-parameter", "--name", CONFIG["password_param"], "--with-decryption",
             "--query", "Parameter.Value", "--output", "text", "--region", CONFIG["region"]],
            capture_output=True, text=True, check=True, timeout=15).stdout.strip()
    return _password


def db_connect():
    global _table_ready
    import pymysql
    conn = pymysql.connect(host=CONFIG["db_host"], user=CONFIG["db_user"], password=db_password(),
                           database=CONFIG["db_name"], ssl_ca=CA_PATH, connect_timeout=3, autocommit=True)
    if not _table_ready:
        with conn.cursor() as cur:
            cur.execute("CREATE TABLE IF NOT EXISTS visits ("
                        "id INT AUTO_INCREMENT PRIMARY KEY, instance_id VARCHAR(32), zone VARCHAR(32), "
                        "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)")
        _table_ready = True
    return conn


def visits(record):
    conn = db_connect()
    try:
        with conn.cursor() as cur:
            if record:
                cur.execute("INSERT INTO visits (instance_id, zone) VALUES (%s, %s)", (INFO["instance_id"], INFO["zone"]))
            cur.execute("SELECT COUNT(*) FROM visits")
            total = cur.fetchone()[0]
            cur.execute("SELECT instance_id, zone, DATE_FORMAT(created_at, '%H:%i:%s') "
                        "FROM visits ORDER BY id DESC LIMIT 5")
            last = [{"instance_id": r[0], "zone": r[1], "time": r[2]} for r in cur.fetchall()]
        return {"database": "connectée", "total": total, "last": last}
    finally:
        conn.close()


class Handler(BaseHTTPRequestHandler):
    def send_json(self, code, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def handle_visits(self, record):
        try:
            self.send_json(200, visits(record))
        except Exception as exc:
            self.send_json(503, {"database": "indisponible", "error": type(exc).__name__})

    def do_GET(self):
        if self.path == "/api/health":
            self.send_json(200, {"status": "ok"})
        elif self.path == "/api/info":
            self.send_json(200, INFO)
        elif self.path == "/api/visits":
            self.handle_visits(record=False)
        else:
            self.send_json(404, {"error": "route inconnue"})

    def do_POST(self):
        if self.path == "/api/visits":
            self.handle_visits(record=True)
        else:
            self.send_json(404, {"error": "route inconnue"})

    def log_message(self, fmt, *args):
        pass


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", 5000), Handler).serve_forever()
