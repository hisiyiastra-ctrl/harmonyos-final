#!/usr/bin/env python3
import json, os, threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
D = "/opt/flags"
L = threading.Lock()

def rp(name):
    return os.path.join(D, name)

def rd(name):
    with open(rp(name), encoding="utf-8") as h:
        return json.load(h)

def wr(name, obj):
    raw = json.dumps(obj, ensure_ascii=False, separators=(",", ":"))
    tmp = rp(name) + ".tmp"
    with open(tmp, "w", encoding="utf-8") as h:
        h.write(raw)
    os.replace(tmp, rp(name))

def seed():
    os.makedirs(D, exist_ok=True)
    if os.path.exists(rp("pacts.json")):
        return
    user = {"id": "u1", "nickname": "王思懿", "avatar": "", "schoolId": "sch_swut", "credit": 86}
    wr("pacts.json", {"code": 0, "msg": "ok", "data": {"list": [{
        "id": "p1", "schoolId": "sch_swut", "title": "7:15 起床 · 期末冲刺局", "type": "morning",
        "cover": "", "deposit": 20, "startAt": 1796691600000, "endAt": 1799283600000,
        "checkinDeadline": "07:15", "maxMembers": 8, "memberCount": 5, "status": "recruiting",
        "creator": user, "members": [user], "myState": "none", "result": ""}]}})
    wr("posts.json", {"code": 0, "msg": "ok", "data": {"list": [{
        "id": "post1", "schoolId": "sch_swut", "type": "normal", "content": "今天 7:14 打卡，保证金还在。",
        "user": {"id": "u3", "nickname": "李四", "avatar": "", "schoolId": "sch_swut", "credit": 81},
        "likes": 3, "liked": False, "createdAt": 1796605200000, "pactId": "p1"}]}})
    wr("schools.json", {"code": 0, "msg": "ok", "data": {"list": [
        {"id": "sch_swut", "name": "山东外国语职业技术大学", "city": "日照"}]}})

class H(BaseHTTPRequestHandler):
    def sendj(self, code, obj):
        raw = json.dumps(obj, ensure_ascii=False, separators=(",", ":")).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def body(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n <= 0:
            return {}
        try:
            return json.loads(self.rfile.read(n).decode())
        except Exception:
            return {}

    def do_GET(self):
        path = self.path.split("?")[0]
        if path in ("/", "/index.html"):
            html_path = os.path.join(D, "index.html")
            if os.path.exists(html_path):
                with open(html_path, "rb") as handle:
                    raw = handle.read()
                self.send_response(200)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(raw)))
                self.end_headers()
                self.wfile.write(raw)
                return
        name = path.rsplit("/", 1)[-1]
        if name not in ("pacts.json", "posts.json", "schools.json"):
            self.sendj(404, {"code": 404, "msg": "no"})
            return
        with L:
            self.sendj(200, rd(name))

    def do_POST(self):
        name = self.path.split("?")[0].rsplit("/", 1)[-1]
        data = self.body()
        with L:
            if name == "pacts.json" and data.get("title"):
                doc = rd(name)
                doc["data"]["list"] = [x for x in doc["data"]["list"] if x.get("id") != data.get("id")]
                doc["data"]["list"].insert(0, data)
                wr(name, doc)
            elif name == "posts.json" and data.get("content"):
                doc = rd(name)
                doc["data"]["list"] = [x for x in doc["data"]["list"] if x.get("id") != data.get("id")]
                doc["data"]["list"].insert(0, data)
                wr(name, doc)
            elif name == "like.json":
                doc = rd("posts.json")
                for row in doc["data"]["list"]:
                    if row.get("id") == data.get("id"):
                        row["likes"] = int(data.get("likes") or 0)
                        row["liked"] = False
                wr("posts.json", doc)
            elif name == "join.json":
                doc = rd("pacts.json")
                for row in doc["data"]["list"]:
                    if row.get("id") == data.get("id"):
                        row["memberCount"] = int(data.get("memberCount") or 0)
                wr("pacts.json", doc)
            elif name == "pact-delete.json":
                doc = rd("pacts.json")
                doc["data"]["list"] = [x for x in doc["data"]["list"] if x.get("id") != data.get("id")]
                wr("pacts.json", doc)
            elif name == "post-delete.json":
                doc = rd("posts.json")
                doc["data"]["list"] = [x for x in doc["data"]["list"] if x.get("id") != data.get("id")]
                wr("posts.json", doc)
        self.sendj(200, {"code": 0, "msg": "ok"})

    def log_message(self, fmt, *args):
        return

if __name__ == "__main__":
    seed()
    ThreadingHTTPServer(("0.0.0.0", 80), H).serve_forever()
