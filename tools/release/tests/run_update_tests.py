"""Run the updater against a local HTTP fixture with isolated saves and optional GUI taps."""
import argparse,shutil,subprocess,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]

def run(godot,source,out,gui=True):
    project=out/'project';out.mkdir(parents=True,exist_ok=True)
    shutil.copytree(source,project,dirs_exist_ok=True)
    # Exported binary settings override project.godot. Keep the runtime resources,
    # replace only settings so tests never address a player's actual save directory.
    binary=project/'project.binary'
    exported=binary.exists()
    if exported:binary.replace(project/'project.binary.test-original')
    settings=project/'project.godot'
    text=settings.read_text()
    if 'config/use_custom_user_dir=true'not in text:
        text=text.replace('[application]','[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="yf-ptcg-update-test"')
    if 'config/custom_user_dir_name="yf-ptcg-update-test"'not in text:raise ValueError('Refuse to use another save directory')
    settings.write_text(text)
    def godot_run(name,args,success=None):
        log=out/(name+'.log')
        with log.open('w') as stream:result=subprocess.run([str(godot),'--path',str(project),*args],stdout=stream,stderr=subprocess.STDOUT,timeout=120)
        output=log.read_text()
        if result.returncode or 'ERROR:'in output or success and success not in output:raise RuntimeError('Check '+str(log))
        print(name+' PASS',flush=True)
    if not exported:godot_run('import',['--headless','--editor','--import'])
    godot_run('update_policy_check',['--headless','--script',str(Path(__file__).with_name('update_policy_check.gd'))],'UPDATE_POLICY_PASS')
    portfile=out/'fixture.port';portfile.unlink(missing_ok=True)
    server=subprocess.Popen(['python3',str(Path(__file__).with_name('update_fixture.py')),str(portfile)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        for n in range(200):
            if portfile.exists():break
            time.sleep(.025)
        endpoint='http://127.0.0.1:'+portfile.read_text().strip()
        (out/'screenshots').mkdir(exist_ok=True)
        for name,graphical,success in [('update_flow_check',False,'UPDATE_FLOW_PASS'),('update_touch_check',True,'UPDATE_TOUCH_PASS')]:
            if graphical and not gui:continue
            args=[] if graphical else ['--headless']
            godot_run(name,args+['--script',str(Path(__file__).with_name(name+'.gd')),'--',endpoint,str(out/'screenshots')],success)
    finally:server.terminate();server.wait(timeout=10)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--godot',type=Path,required=True)
    parser.add_argument('--project',type=Path,default=ROOT/'game');parser.add_argument('--out',type=Path,default=ROOT/'.local/update-tests')
    parser.add_argument('--headless-only',action='store_true');a=parser.parse_args()
    run(a.godot.resolve(),a.project.resolve(),a.out.resolve(),not a.headless_only)
