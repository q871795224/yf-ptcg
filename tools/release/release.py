#!/usr/bin/env python3
"""Checkpointed yf-ptcg releases. See the project skill; status emits a small JSON summary."""
import urllib.error,urllib.parse
import argparse,fcntl,hashlib,json,os,re,shutil,signal,subprocess,sys,time,urllib.request,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
CERT='8b3a85806a134d7ee0e4a7a61c50865cfa704a1726817d1435216be8b3ee53ff'

def write(path,value):
    path=Path(path);tmp=path.with_suffix('.tmp');tmp.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n');os.replace(tmp,path)

def digest(path):
    with Path(path).open('rb') as stream:return hashlib.file_digest(stream,'sha256').hexdigest()

def defaults(root=ROOT):
    source=root/'.local/work/pocket/github-release/repository'
    cfg=dict(root=str(root),project=str(root/'game' if (root/'game').exists() else root/'.local/work/pocket/public-release/project'),source_repo=str(root if (root/'game').exists() else source),
        godot=str(root/'.local/tools/godot-mac/Godot.app/Contents/MacOS/Godot'),sdk=str(root/'.local/tools/android-sdk'),
        jdk='/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home',template=str(root/'.local/tools/android-build/android_debug.apk'),
        keystore=str(root/'.local/work/pocket/mobile-apk/config/debug.keystore'),key_alias='androiddebugkey',certificate=CERT,
        repository='q871795224/yf-ptcg',gui=False,tool_path=os.environ.get('PATH','/usr/bin:/bin'),legacy_save=str(root/'.local/work/pocket/a-theme/legacy.save'))
    path=root/'.local/release-config.json'
    if path.exists():cfg.update(json.loads(path.read_text()))
    return cfg

def doctor(cfg):
    checks={key:Path(cfg[key]).exists() for key in ['project','source_repo','godot','sdk','jdk','template','keystore']}
    checks.update(gh=bool(shutil.which('gh')),launchctl=bool(shutil.which('launchctl')) if sys.platform=='darwin' else False)
    return dict(ok=all(value for key,value in checks.items() if key!='launchctl'),checks=checks,config=str(Path(cfg['root'])/'.local/release-config.json'))

def checked_run(args,log,cwd=None,env=None):
    with Path(log).open('w') as stream:
        result=subprocess.run(list(map(str,args)),cwd=cwd,env=env,stdout=stream,stderr=subprocess.STDOUT,timeout=3600)
    if result.returncode:raise RuntimeError(f'Command failed ({result.returncode}); see {log}')
    if Path(args[0]).name=='Godot' and re.search(r'(?:SCRIPT ERROR:|Parse Error:|\bERROR:)',Path(log).read_text()):raise RuntimeError(f'Godot reported an error; see {log}')

def json_command(args,cwd=None):return json.loads(subprocess.check_output(args,cwd=cwd,text=True))

def update_export(project,cfg):
    path=project/'app-release.json';data=json.loads(path.read_text());data.update(version_name=cfg['version'],version_code=cfg['code']);write(path,data)
    path=project/'export_presets.cfg';text=path.read_text()
    options={'version/code':str(cfg['code']),'version/name':json.dumps(cfg['version']),'custom_template/release':json.dumps(cfg['template']),
        'keystore/release':json.dumps(cfg['keystore']),'keystore/release_user':json.dumps(cfg['key_alias'])}
    password=os.environ.get('YF_PTCG_KEYSTORE_PASSWORD')
    if password is None and cfg['key_alias']=='androiddebugkey':password='android'
    if password is None:raise RuntimeError('YF_PTCG_KEYSTORE_PASSWORD is required for this signing key')
    # Only the private build snapshot contains this value; prepare_bundle emits a portable preset.
    options['keystore/release_password']=json.dumps(password)
    for key,value in options.items():
        pattern=r'(?m)^'+re.escape(key)+r'=.*$'
        text=re.sub(pattern,lambda _:key+'='+value,text) if re.search(pattern,text) else text+'\n'+key+'='+value+'\n'
    path.write_text(text)
    return password

def snapshot(job,state):
    cfg=state['config'];project=Path(cfg['project']);dest=job/'project'
    if dest.exists():shutil.rmtree(dest)
    shutil.copytree(project,dest,ignore=shutil.ignore_patterns('.godot'))
    current=json.loads((dest/'app-release.json').read_text())
    if cfg['code']<=current['version_code']:raise RuntimeError('Version code must exceed the source version')
    # Freeze release tools/docs and tests so later work cannot enter this release.
    state['source_version']=current['version_name']
    state['config']['package_name']=current['package_name']
    state['snapshot_files']={str(p.relative_to(dest)):digest(p) for p in dest.rglob('*') if p.is_file() and p.name!='export_presets.cfg'}
    update_export(dest,cfg)
    if cfg['publish']:
        repo=Path(cfg['source_repo'])
        if subprocess.check_output(['git','status','--porcelain'],cwd=repo,text=True).strip():raise RuntimeError('Release source worktree is dirty; preserve and resolve its changes before publishing')

def build(job,state):
    cfg=state['config'];project=job/'project';update_export(project,cfg)
    checked_run([cfg['godot'],'--headless','--path',project,'--editor','--import'],job/'import.log')
    text=(project/'export_presets.cfg').read_text();name=re.search(r'(?m)^name="([^"]+)"',text)[1]
    checked_run([cfg['godot'],'--headless','--path',project,'--export-release',name,job/'game.apk'],job/'export.log')
    from finalize_apk import finalize
    password=update_export(project,cfg)
    finalize(job/'game.apk',cfg['package_name'],Path(cfg['sdk'])/'build-tools/35.0.0',Path(cfg['jdk']),Path(cfg['keystore']),cfg['key_alias'],password)
    from verify_android_release import verify
    write(job/'apk-verification.json',verify(job/'game.apk',Path(cfg['sdk'])/'build-tools/35.0.0',cfg['jdk'],cfg['certificate']))

def test(job,state):
    cfg=state['config'];exported=job/'apk-project'
    if exported.exists():shutil.rmtree(exported)
    exported.mkdir()
    with zipfile.ZipFile(job/'game.apk') as archive:
        for name in archive.namelist():
            if name.startswith('assets/') and not name.endswith('/'):
                relative=Path(name).relative_to('assets')
                if '..'in relative.parts:raise RuntimeError('Unsafe APK path')
                target=exported/relative;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(archive.read(name))
    shutil.copyfile(job/'project/project.godot',exported/'project.godot')
    desktop_library = job/'project/lib/libptcg_godot.dylib'
    if (exported/'ptcg.gdextension').exists() and desktop_library.is_file():
        (exported/'lib').mkdir(exist_ok=True)
        shutil.copyfile(desktop_library, exported/'lib'/desktop_library.name)
    tools=job/'inputs/tools/release'
    checked_run([sys.executable,'-m','unittest','discover','-s',tools/'tests','-p','test_*.py'],job/'tooling-tests.log')
    args=[sys.executable,tools/'tests/run_update_tests.py','--godot',cfg['godot'],'--project',exported,'--out',job/'updater-tests','--apk',job/'game.apk']
    if cfg['gui']:args.append('--gui')
    checked_run(args,job/'updater-tests.log')
    # Rules/save regression uses another directory, never the updater cache or player saves.
    binary=exported/'project.binary'
    if binary.exists():binary.rename(exported/'project.binary.original')
    path=exported/'project.godot';text=path.read_text().replace('[application]','[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="yf-ptcg-a-theme-test-'+job.name+'"');path.write_text(text)
    checks=job/'inputs/tools/pocket/tests'
    if desktop_library.is_file():
        checked_run([cfg['godot'],'--headless','--path',exported,'--script',checks/'native_board_check.gd','--','--rust-battle'],job/'native-board.log')
    checked_run([cfg['godot'],'--headless','--path',exported,'--script',checks/'standard_a_theme_check.gd'],job/'rules.log')
    if Path(cfg['legacy_save']).is_file():checked_run([cfg['godot'],'--headless','--path',exported,'--script',checks/'legacy_resume_check.gd','--','read',cfg['legacy_save']],job/'legacy-save.log')
    checked_run([cfg['godot'],'--headless','--path',exported,'--script',checks/'generated_art_check.gd'],job/'generated-art.log')
    # Verify the shipped collection UI using its normal buttons and drag input.
    for name in ['collection_touch_check','collection_card_check','move_preview_check','a_shared_touch_check','a_advanced_touch_check','pack_open_check','adventure_batch_check','adventure_ui_check','adventure_route_check','b_remaining_check','battle_feedback_check','adventure_rewards_check','mobile_state_feedback_check']:
        args=[cfg['godot']]
        if not cfg['gui']:args.append('--headless')
        args+=['--path',exported,'--script',checks/(name+'.gd'),'--',job/'collection-screenshots']
        checked_run(args,job/(name+'.log'))

def source_hashes(repo):
    names=subprocess.check_output(['git','ls-files','--cached','--others','--exclude-standard','-z'],cwd=repo).decode().split('\0')
    return {name:digest(repo/name) for name in names if name and (repo/name).is_file()}

def bundle(job,state):
    import prepare_bundle
    prepare_bundle.ROOT=job/'inputs'
    cfg=state['config'];repo=Path(cfg['source_repo']) if cfg['publish'] else job/'review-source'
    artifacts=job/'artifacts'
    for stale in artifacts.glob('update-*-*.apkd'):
        stale.unlink()
    manifest=prepare_bundle.prepare(job/'project',job/'game.apk',artifacts,repo,Path(cfg['sdk'])/'build-tools/35.0.0/aapt',job/'release-notes.md')
    if cfg['publish'] and manifest.get('delta_capable'):
        register_delta(job, cfg['repository'], manifest)
    state['manifest']=manifest
    if cfg['publish']:state['source_hashes']=source_hashes(repo)

def release_download(repository, tag, name):
    prefix = f'https://github.com/{repository}/releases/'
    route = 'latest/download/' if tag is None else 'download/' + urllib.parse.quote(tag, safe='') + '/'
    return urllib.request.urlopen(
        urllib.request.Request(prefix + route + urllib.parse.quote(name, safe=''),
                               headers={'User-Agent': 'yf-ptcg-release'}), timeout=180,
    )


def register_delta(job, repository, manifest):
    import apk_delta
    try:
        with release_download(repository, None, 'update.json') as response:
            previous = json.load(response)
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return
        raise
    if previous.get('delta_capable') is not True:
        return
    if (previous.get('schema') != 1 or previous.get('package_name') != manifest['package_name']
            or type(previous.get('version_code')) is not int
            or not 0 < previous['version_code'] < manifest['version_code']
            or previous.get('tag_name') != 'v' + previous.get('version_name', '')
            or not re.fullmatch(r'[A-Za-z0-9_.-]+[.]apk', previous.get('apk_name', ''))
            or type(previous.get('size')) is not int or not 0 < previous['size'] <= 512 * 1024**2
            or not re.fullmatch(r'[a-f0-9]{64}', previous.get('sha256', ''))):
        raise ValueError('Invalid preceding release manifest')
    base = job/'delta-base.apk'
    artifacts = job/'artifacts'
    if not base.is_file() or base.stat().st_size != previous['size'] or digest(base) != previous['sha256']:
        part = base.with_suffix('.part')
        with release_download(repository, previous['tag_name'], previous['apk_name']) as response, part.open('wb') as stream:
            remaining = previous['size']
            while data := response.read(min(1024**2, remaining + 1)):
                if len(data) > remaining:
                    raise ValueError('Previous release APK exceeds its declared size')
                stream.write(data)
                remaining -= len(data)
        if remaining or digest(part) != previous['sha256']:
            raise ValueError('Previous release APK failed verification')
        os.replace(part, base)
    delta = apk_delta.attach(base, previous, artifacts/manifest['apk_name'], manifest, artifacts)
    if delta is None:
        return
    manifest['delta'] = delta
    write(artifacts/'update.json', manifest)
    files = sorted(p for p in artifacts.iterdir() if p.is_file() and p.name != 'SHA256SUMS')
    (artifacts/'SHA256SUMS').write_text(''.join(f'{digest(p)}  {p.name}\n' for p in files))


def release_info(repository,tag):
    releases=json_command(['gh','api',f'repos/{repository}/releases?per_page=100'])
    return next((r for r in releases if r['tag_name']==tag),None)

def verify_remote(info,artifacts):
    remote={a['name']:a for a in info['assets']};local={p.name:p for p in artifacts.iterdir() if p.is_file()}
    if set(remote)!=set(local):raise RuntimeError('Release attachment set is incomplete')
    for name,path in local.items():
        value=remote[name]
        if value['state']!='uploaded' or value['size']!=path.stat().st_size or value.get('digest')!='sha256:'+digest(path):raise RuntimeError('Remote attachment does not match: '+name)

def publish(job,state):
    cfg=state['config'];repo=Path(cfg['source_repo']);tag='v'+cfg['version'];repository=cfg['repository']
    if not state.get('commit'):
        if source_hashes(repo)!=state['source_hashes']:raise RuntimeError('Release worktree changed after bundling; refusing to include unrelated changes')
        checked_run(['git','diff','--check'],job/'publish.log',repo)
        paths=['game','rust','docs','tools','LICENSE','NOTICE','README.md','source-manifest.json','.gitignore','AGENTS.md','.agents/skills/yf-ptcg-release']
        checked_run(['git','add','--',*[p for p in paths if (repo/p).exists()]],job/'publish.log',repo)
        diff=subprocess.run(['git','diff','--cached','--quiet'],cwd=repo)
        if diff.returncode==1:checked_run(['git','commit','-m',f'Release {cfg["version"]}: '+cfg['title']],job/'publish.log',repo)
        elif diff.returncode:raise RuntimeError('Cannot inspect staged release changes')
        state['commit']=subprocess.check_output(['git','rev-parse','HEAD'],cwd=repo,text=True).strip();write(job/'state.json',state)
    if subprocess.check_output(['git','rev-parse','HEAD'],cwd=repo,text=True).strip()!=state['commit']:raise RuntimeError('Source HEAD moved; refusing to publish a different commit')
    checked_run(['git','push','origin','HEAD:main'],job/'publish.log',repo)
    existing=release_info(repository,tag)
    if existing and not existing['draft']:
        verify_remote(existing,job/'artifacts');state['release_url']=existing['html_url'];return
    if existing and existing['target_commitish']!=state['commit']:raise RuntimeError('An unrelated draft already uses this version')
    if not existing:checked_run(['gh','release','create',tag,'--repo',repository,'--target',state['commit'],'--draft','--title',cfg['version']+' · '+cfg['title'],'--notes-file',job/'release-notes.md'],job/'publish.log')
    checked_run(['gh','release','upload',tag,'--repo',repository,'--clobber',*sorted((job/'artifacts').iterdir())],job/'publish.log')
    info=release_info(repository,tag);verify_remote(info,job/'artifacts');write(job/'remote-verified.json',info)
    checked_run(['gh','release','edit',tag,'--repo',repository,'--draft=false','--latest'],job/'publish.log')
    state['release_url']='https://github.com/'+repository+'/releases/tag/'+tag

def online(job,state):
    cfg=state['config'];manifest=state['manifest'];base='https://github.com/'+cfg['repository']+'/releases/'
    def request(url):return urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'yf-ptcg-release'}),timeout=180)
    with request(base+'latest/download/update.json') as response:remote=json.load(response)
    if remote!=manifest:raise RuntimeError('Latest manifest differs; inspect the remote release before retrying')
    destination=job/'download-verified.apk';expected=manifest['sha256']
    if not destination.exists() or digest(destination)!=expected:
        part=job/'download.part'
        with request(base+'download/v'+cfg['version']+'/'+manifest['apk_name']) as response,part.open('wb') as stream:shutil.copyfileobj(response,stream)
        if part.stat().st_size!=manifest['size'] or digest(part)!=expected:raise RuntimeError('Live APK download integrity check failed')
        os.replace(part,destination)
    if delta := manifest.get('delta'):
        local = job/'artifacts'/delta['name']
        with release_download(cfg['repository'], manifest['tag_name'], delta['name']) as response:
            checksum = hashlib.sha256()
            count = 0
            while data := response.read(1024**2):
                count += len(data)
                if count > delta['size']:
                    raise RuntimeError('Live delta exceeds its declared size')
                checksum.update(data)
        if count != delta['size'] or checksum.hexdigest() != delta['sha256'] or digest(local) != delta['sha256']:
            raise RuntimeError('Live delta integrity check failed')
    if content := manifest.get('content'):
        with release_download(cfg['repository'],manifest['tag_name'],content['name']) as response:
            data=response.read(content['size']+1)
        if len(data)!=content['size'] or hashlib.sha256(data).hexdigest()!=content['sha256']:
            raise RuntimeError('Live content patch integrity check failed')
    write(job/'online-verification.json',dict(version=cfg['version'],size=manifest['size'],sha256=expected,
        full_download_verified=True,content_download_verified='content' in manifest))

def worker(job):
    state=json.loads((job/'state.json').read_text());cfg=state['config'];root=Path(cfg['root']);lock=(root/'.local/release-worker.lock').open('w')
    try:fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    except BlockingIOError:
        state.update(status='failed',error='Another release is already running');write(job/'state.json',state);lock.close();raise RuntimeError(state['error'])
    os.environ['PATH']=str(Path(cfg['jdk'])/'bin')+os.pathsep+cfg.get('tool_path',os.environ.get('PATH','/usr/bin:/bin'))
    os.environ['JAVA_HOME']=cfg['jdk'];os.environ['ANDROID_HOME']=cfg['sdk']
    sys.path.insert(0,str(job/'inputs/tools/release'))
    state.update(status='running',pid=os.getpid(),error=None);write(job/'state.json',state)
    def canceled(_signal,_frame):
        state['cancel_requested']=True
        raise InterruptedError('Release canceled; uploaded files are retained')
    previous_signal=signal.signal(signal.SIGTERM,canceled)
    steps=[('snapshot',snapshot),('build',build),('test',test),('bundle',bundle)]
    if cfg['publish']:steps += [('publish',publish),('online',online)]
    try:
        for name,action in steps:
            if name in state['completed']:continue
            state.update(step=name,updated_at=time.time());write(job/'state.json',state)
            action(job,state);state['completed'].append(name);write(job/'state.json',state)
        state.update(status='published' if cfg['publish'] else 'ready',step='done',finished_at=time.time())
    except Exception as error:
        state.update(status='canceled' if state.get('cancel_requested') else 'failed',error=str(error),finished_at=time.time());raise
    finally:
        write(job/'state.json',state);signal.signal(signal.SIGTERM,previous_signal);lock.close()

def freeze_inputs(root,dest):
    for path in ['tools/release','tools/pocket/tests','tools/rust-engine','rust','.agents/skills/yf-ptcg-release','docs']:
        source=root/path
        if source.exists():shutil.copytree(source,dest/path,ignore=shutil.ignore_patterns('__pycache__','target'),dirs_exist_ok=True)
    for name in ['README.md','LICENSE']:
        source=root/name
        if name=='LICENSE' and not source.exists():source=root/'PtcgDeckAgent-Windows/source/LICENSE'
        if source.exists():shutil.copyfile(source,dest/name)

def launch(job,foreground=False):
    state=json.loads((job/'state.json').read_text())
    if state['status'] in ['published','ready']:return summary(job)
    if state.get('pid'):
        try:os.kill(state['pid'],0)
        except ProcessLookupError:pass
        else:raise RuntimeError('This release worker is still running')
    state.update(status='queued',pid=None,error=None);write(job/'state.json',state)
    script=job/'inputs/tools/release/release.py'
    if foreground:worker(job)
    elif sys.platform=='darwin':
        label='org.yfptcg.release.'+job.name
        subprocess.run(['launchctl','remove',label],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        subprocess.run(['launchctl','submit','-l',label,'-o',str(job/'worker.log'),'-e',str(job/'worker-error.log'),'--',sys.executable,str(script),'_worker','--job',str(job)],check=True)
    else:raise RuntimeError('Use --foreground here, or run it under your service manager; background mode currently uses macOS launchctl')
    return summary(job)

def summary(job):
    state=json.loads((job/'state.json').read_text())
    return dict(job=str(job),version=state['config']['version'],status=state['status'],step=state.get('step'),completed=state['completed'],error=state.get('error'),release_url=state.get('release_url'),logs=str(job))

def main():
    parser=argparse.ArgumentParser(description=__doc__);sub=parser.add_subparsers(dest='command',required=True)
    sub.add_parser('doctor')
    p=sub.add_parser('start');p.add_argument('--version',required=True);p.add_argument('--code',type=int,required=True);p.add_argument('--notes-file',type=Path,required=True);p.add_argument('--title',required=True);p.add_argument('--publish',action='store_true');p.add_argument('--foreground',action='store_true')
    for name in ['status','resume','cancel','_worker']:
        p=sub.add_parser(name);p.add_argument('--job',type=Path,required=True)
        if name=='resume':p.add_argument('--foreground',action='store_true')
    args=parser.parse_args()
    if args.command=='doctor':result=doctor(defaults())
    elif args.command=='start':
        if not re.fullmatch(r'\d+\.\d+\.\d+',args.version) or args.code<=0:raise ValueError('Use a numeric x.y.z version and a positive code')
        cfg=defaults();cfg.update(version=args.version,code=args.code,publish=args.publish,title=args.title)
        check=doctor(cfg)
        if not check['ok']:raise RuntimeError(json.dumps(check))
        job=ROOT/'.local/releases'/('v'+args.version+'-'+str(time.time_ns()));job.mkdir(parents=True)
        freeze_inputs(ROOT,job/'inputs');shutil.copyfile(args.notes_file,job/'release-notes.md')
        write(job/'state.json',dict(config=cfg,status='created',completed=[],created_at=time.time()))
        result=launch(job,args.foreground)
    elif args.command=='_worker':
        job=args.job.resolve()
        # launchd may invoke this command again after an error. Only an explicit launch queues a run.
        if json.loads((job/'state.json').read_text())['status']=='queued':worker(job)
        return
    elif args.command=='resume':result=launch(args.job.resolve(),args.foreground)
    elif args.command=='cancel':
        job=args.job.resolve();state=json.loads((job/'state.json').read_text())
        if state.get('pid') and state['status']=='running':
            process=subprocess.check_output(['ps','-p',str(state['pid']),'-o','args='],text=True).strip()
            if '_worker' not in process or str(job) not in process:raise RuntimeError('Worker identity changed; refusing to signal another process')
            os.kill(state['pid'],signal.SIGTERM)
        state.update(status='canceled',pid=None);write(job/'state.json',state);result=summary(job)
    else:result=summary(args.job.resolve())
    print(json.dumps(result,ensure_ascii=False,indent=2))
if __name__=='__main__':main()
