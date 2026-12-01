import argparse, csv, json, os, statistics, subprocess, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent
HEX = ROOT.parent.parent / "train_model/outputs_q88"

class Worker:
    def __init__(self, mode):
        cmd = [str(ROOT/"worker"), mode, str(HEX)]
        if os.geteuid(): cmd = ["sudo", "-n", "--"] + cmd
        self.p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        while self.line() != "READY": pass

    def line(self):
        b = self.p.stdout.readline()
        if not b: raise RuntimeError("Worker stopped; see terminal")
        return b.decode().strip()

    def run(self, command):
        self.p.stdin.write(command)
        self.p.stdin.flush()
        a = self.line().split()
        if len(a) != 16 or a[0] != "RESULT": raise RuntimeError("Bad worker reply")
        return dict(digit=int(a[1]), score=int(a[2])/256, cycles=int(a[3]),
                    transfer_us=float(a[4]), total_us=float(a[5]), logits=a[6:])

    def close(self):
        self.p.stdin.close()
        self.p.wait()

def bench(n):
    with open("bench.csv","w",newline="") as f:
        out = csv.writer(f)
        out.writerow(["mode","case","run","bytes","transfer_us","total_us","cycles","pass"])
        for mode in ("pio","zdma"):
            w = Worker(mode)
            try:
                for name, op, size in [("full",b"F",90420),("image",b"S",1568)]:
                    tr, tot = [], []
                    for i in range(-5,n):
                        w.run(b"Z")  # overwrite image before measured run
                        d = w.run(op)
                        if i < 0: continue
                        tr.append(d["transfer_us"]); tot.append(d["total_us"])
                        out.writerow([mode,name,i,size,tr[-1],tot[-1],d["cycles"],1])
                    f.flush()
                    print(mode,name,"median us: transfer",statistics.median(tr),
                          "total",statistics.median(tot),flush=True)
            finally: w.close()

def serve(mode,host,port):
    if not os.geteuid(): sys.exit("Run web as ubuntu; first run sudo -v")
    w = Worker(mode)
    page = (ROOT/"index.html").read_bytes()
    class Handler(BaseHTTPRequestHandler):
        def send(self, code, kind, data):
            self.send_response(code); self.send_header("Content-Type",kind)
            self.send_header("Content-Length",str(len(data))); self.end_headers()
            self.wfile.write(data)
        def do_GET(self):
            if self.path != "/": return self.send_error(404)
            self.send(200,"text/html; charset=utf-8",page)
        def do_POST(self):
            if self.path not in ("/sample","/predict"): return self.send_error(404)
            sample = self.path == "/sample"
            if self.headers.get("Content-Length") != str(0 if sample else 784):
                return self.send_error(400,"Invalid frame length")
            if not sample and self.headers.get_content_type() != "application/octet-stream":
                return self.send_error(415)
            data = self.rfile.read(0 if sample else 784)
            if not sample and len(data)!=784: return self.send_error(400)
            try: result = dict(mode=mode,**w.run(b"S" if sample else b"D"+data))
            except (OSError,RuntimeError) as e: return self.send_error(503,str(e))
            self.send(200,"application/json",json.dumps(result).encode())
    try:
        with HTTPServer((host,port),Handler) as srv:
            print(f"Serving {mode} on {host}:{port}",flush=True)
            srv.serve_forever()
    except KeyboardInterrupt: pass
    finally: w.close()

if __name__ == "__main__":
    a=argparse.ArgumentParser()
    a.add_argument("action",choices=["bench","web"])
    a.add_argument("--mode",choices=["pio","zdma"],default="zdma")
    a.add_argument("--runs",type=int,default=100)
    a.add_argument("--host",default="127.0.0.1"); a.add_argument("--port",type=int,default=8080)
    q=a.parse_args()
    if q.runs<1: a.error("--runs must be positive")
    if q.action=="bench": bench(q.runs)
    else: serve(q.mode,q.host,q.port)
