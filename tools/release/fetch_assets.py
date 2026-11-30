"""Fetch the version-matched public asset bundle, verify it, then populate game/."""
import argparse,hashlib,json,os,shutil,stat,tempfile,urllib.request,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]

def unpack(archive,destination):
    with zipfile.ZipFile(archive) as z:
        if sum(i.file_size for i in z.infolist())>512*1024*1024:raise ValueError('Asset archive too large')
        seen=set()
        for info in z.infolist():
            p=Path(info.filename)
            if p.is_absolute() or '..'in p.parts or not p.parts or p.parts[0]not in ['assets','print_art'] or '\\'in info.filename or stat.S_ISLNK(info.external_attr>>16) or info.filename in seen:
                raise ValueError('Unsafe asset archive entry')
            seen.add(info.filename)
        z.extractall(destination)

def fetch(root=ROOT,tag=None):
    config=json.loads((root/'game/app-release.json').read_text())
    tag=tag or 'v'+config['version_name']
    if tag!='v'+config['version_name']:raise ValueError('Asset version must match source checkout')
    prefix='https://github.com/'+config['github_repository']+'/releases/download/'+tag+'/'
    name='game-assets-'+tag+'.zip'
    cache=root/'.local';cache.mkdir(exist_ok=True)
    request=urllib.request.Request(prefix+'SHA256SUMS',headers={'User-Agent':'yf-ptcg-assets'})
    with urllib.request.urlopen(request,timeout=30) as response:checks=response.read(65536).decode()
    expected=next(line.split()[0] for line in checks.splitlines() if line.split()[-1]==name)
    local=root/'source-manifest.json'
    if local.exists() and json.loads(local.read_text())['asset_bundle_sha256']!=expected:raise ValueError('Release assets differ from the checked-out source manifest')
    archive=cache/name
    valid=archive.exists() and hashlib.file_digest(archive.open('rb'),'sha256').hexdigest()==expected
    if not valid:
        part=archive.with_suffix('.part')
        try:
            request=urllib.request.Request(prefix+name,headers={'User-Agent':'yf-ptcg-assets'})
            with urllib.request.urlopen(request,timeout=120) as response,part.open('wb') as stream:shutil.copyfileobj(response,stream)
            with part.open('rb') as stream:actual=hashlib.file_digest(stream,'sha256').hexdigest()
            if actual!=expected:raise ValueError('Asset checksum mismatch')
            os.replace(part,archive)
        finally:part.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory(dir=cache) as stage:
        unpack(archive,stage)
        for folder in ['assets','print_art']:shutil.copytree(Path(stage)/folder,root/'game'/folder,dirs_exist_ok=True)
    print('Assets verified and installed for '+tag)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--tag');a=parser.parse_args();fetch(tag=a.tag)
