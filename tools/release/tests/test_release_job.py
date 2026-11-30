import hashlib,importlib.util,json,tempfile,unittest
from pathlib import Path
from unittest.mock import patch
SPEC=importlib.util.spec_from_file_location('release_cli',Path(__file__).parents[1]/'release.py')
cli=importlib.util.module_from_spec(SPEC);SPEC.loader.exec_module(cli)

class ReleaseJob(unittest.TestCase):
    def test_remote_verification_requires_all_exact_artifacts(self):
        with tempfile.TemporaryDirectory() as folder:
            path=Path(folder)/'app.apk';path.write_bytes(b'signed release')
            asset=dict(name=path.name,size=path.stat().st_size,state='uploaded',digest='sha256:'+hashlib.sha256(path.read_bytes()).hexdigest())
            cli.verify_remote({'assets':[asset]},Path(folder))
            for assets in [[],[dict(asset,digest='sha256:'+'0'*64)],[dict(asset,size=1)],[dict(asset,state='starter')]]:
                with self.assertRaises(RuntimeError):cli.verify_remote({'assets':assets},Path(folder))

    def test_failed_worker_resumes_at_failed_step(self):
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder);(root/'.local').mkdir();job=root/'job';job.mkdir()
            cli.write(job/'state.json',dict(config=dict(root=str(root),publish=False,jdk='/tmp/jdk',sdk='/tmp/sdk'),completed=[],status='created'))
            called=[]
            def action(name):
                def invoke(_job,_state):called.append(name)
                return invoke
            with patch.object(cli,'snapshot',action('snapshot')),patch.object(cli,'build',side_effect=RuntimeError('disk full')):
                with self.assertRaisesRegex(RuntimeError,'disk full'):cli.worker(job)
            state=json.loads((job/'state.json').read_text())
            self.assertEqual((state['status'],state['completed']),('failed',['snapshot']))
            with patch.object(cli,'snapshot',action('snapshot')),patch.object(cli,'build',action('build')),patch.object(cli,'test',action('test')),patch.object(cli,'bundle',action('bundle')):cli.worker(job)
            self.assertEqual(called,['snapshot','build','test','bundle'])
            self.assertEqual(json.loads((job/'state.json').read_text())['status'],'ready')

    def test_published_version_is_never_uploaded_or_edited(self):
        with tempfile.TemporaryDirectory() as folder:
            job=Path(folder);(job/'artifacts').mkdir();apk=job/'artifacts/app.apk';apk.write_bytes(b'apk')
            sha='a'*40;state=dict(config=dict(source_repo=str(job),version='1.2.3',repository='owner/repo'),commit=sha)
            info=dict(draft=False,html_url='https://example.test/release',assets=[dict(name='app.apk',size=3,state='uploaded',digest='sha256:'+hashlib.sha256(b'apk').hexdigest())])
            calls=[]
            with patch.object(cli.subprocess,'check_output',return_value=sha),patch.object(cli,'checked_run',side_effect=lambda args,*a,**kw:calls.append(args)),patch.object(cli,'release_info',return_value=info):cli.publish(job,state)
            self.assertTrue(all(args[0]=='git' for args in calls))
            self.assertEqual(state['release_url'],info['html_url'])

if __name__=='__main__':unittest.main()
