"""Local transport fixture. GitHub-shaped metadata is served without touching GitHub."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import hashlib,json,struct,sys,time
PAYLOAD=b'yf-ptcg APK download fixture\n'*16384
DIGEST=hashlib.sha256(PAYLOAD).hexdigest()
BASE=PAYLOAD[:-1]+b'X'
PATCH=b'YFAPKD1\0'+struct.pack('<BII',1,0,len(PAYLOAD)-1)+struct.pack('<BII',0,0,1)+PAYLOAD[-1:]
BAD_RANGE=b'YFAPKD1\0'+struct.pack('<BII',1,len(BASE),len(PAYLOAD))
WRONG_TARGET=PATCH[:-1]+b'Y'
CONTENT=b'{"schema":1,"revision":1,"client_version_code":18,"railgun":{"core":5.6,"glow":0.42,"ring_radius":34.0}}'
PREFIX='https://github.com/q871795224/yf-ptcg/releases/download/v0.18.0/'
class Handler(BaseHTTPRequestHandler):
    def log_message(self,*args): pass
    def do_GET(self):
        parts=self.path.split('?',1)[0].strip('/').split('/')
        mode=parts[0]; filename=parts[-1]
        version=17 if mode=='current' else 18
        if mode=='notfound': self.send_error(404); return
        patch=BAD_RANGE if mode=='delta-range' else WRONG_TARGET if mode=='delta-target' else PATCH
        if filename=='release':
            body=json.dumps({'draft':False,'prerelease':False,'tag_name':'v0.18.0','body':'Fixture release notes','assets':[
                {'name':'update.json','size':500,'browser_download_url':PREFIX+'update.json'},
                {'name':'PTCG-A.apk','size':len(PAYLOAD),'digest':'sha256:'+DIGEST,'browser_download_url':PREFIX+'PTCG-A.apk'}]}).encode()
        elif filename=='update.json':
            body=json.dumps({'schema':1,'package_name':'org.yfptcg.amidgame','tag_name':'v0.18.0','version_name':'0.18.0','version_code':version,'apk_name':'PTCG-A.apk','size':len(PAYLOAD),'sha256':DIGEST}).encode()
            if mode.startswith('delta'):
                manifest=json.loads(body)
                manifest['delta']=dict(format='yf-apkd-1',name='update.apkd',size=len(patch),
                                       sha256=hashlib.sha256(patch).hexdigest(),base_size=len(BASE),
                                       base_sha256=hashlib.sha256(BASE).hexdigest(),
                                       base_version_code=16 if mode=='delta-skip' else 17)
                body=json.dumps(manifest).encode()
            if mode.startswith('content'):
                manifest=json.loads(body)
                manifest['content']=dict(revision=1,client_version_code=18,name='runtime-content-18-1.json',
                                         size=len(CONTENT),sha256=hashlib.sha256(CONTENT).hexdigest())
                body=json.dumps(manifest).encode()
            if mode=='malformed': body=b'not json'
        elif filename=='runtime-content-18-1.json':
            body=(b'X'+CONTENT[1:]) if mode=='content-corrupt' else CONTENT
        elif filename=='update.apkd':
            if mode=='delta-missing':self.send_error(404);return
            body=(b'X'+patch[1:]) if mode=='delta-corrupt' else patch
        elif filename=='base.apk':body=BASE
        elif filename=='PTCG-A.apk':body=(b'X'+PAYLOAD[1:]) if mode=='corrupt' else PAYLOAD
        else:self.send_error(404);return
        self.send_response(200);self.send_header('Content-Type','application/octet-stream');self.send_header('Content-Length',str(len(body)));self.end_headers()
        try:
            for offset in range(0,len(body),8192):
                self.wfile.write(body[offset:offset+8192]);self.wfile.flush()
                if mode=='slow' and filename=='PTCG-A.apk':time.sleep(.025)
        except (BrokenPipeError,ConnectionResetError):pass
if __name__=='__main__':
    server=ThreadingHTTPServer(('127.0.0.1',0),Handler)
    Path(sys.argv[1]).write_text(str(server.server_port))
    server.serve_forever()
