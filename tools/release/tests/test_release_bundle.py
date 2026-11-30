import hashlib,json,sys,tempfile,unittest,zipfile
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from prepare_bundle import create_manifest
from fetch_assets import unpack

class ReleaseBundle(unittest.TestCase):
    def test_manifest_matches_actual_binary_and_version(self):
        with tempfile.TemporaryDirectory() as folder:
            apk=Path(folder)/'PTCG-A.apk';apk.write_bytes(b'fixture APK bytes')
            config=dict(package_name='org.yfptcg.amidgame',version_name='0.17.0',version_code=17)
            m=create_manifest(apk,config,'v0.17.0')
            self.assertEqual(m['sha256'],hashlib.sha256(b'fixture APK bytes').hexdigest())
            self.assertEqual(m['size'],17);self.assertEqual(m['version_code'],17)
            with self.assertRaises(ValueError):create_manifest(apk,config,'v0.18.0')
            with self.assertRaises(ValueError):create_manifest(apk,dict(config,version_code=17.5),'v0.17.0')

    def test_asset_archive_cannot_escape_game_directories(self):
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            for name in ['../escape','/absolute','other/file','assets/../../escape','assets\\escape']:
                archive=root/'bad.zip'
                with zipfile.ZipFile(archive,'w') as z:z.writestr(name,b'bad')
                with self.assertRaises(ValueError):unpack(archive,root/'out')
            archive=root/'valid.zip'
            with zipfile.ZipFile(archive,'w') as z:z.writestr('assets/font-license.txt','license');z.writestr('print_art/test.bin',b'bytes')
            unpack(archive,root/'out');self.assertEqual((root/'out/print_art/test.bin').read_bytes(),b'bytes')

if __name__=='__main__':unittest.main()
