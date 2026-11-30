import struct,sys,unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from finalize_apk import _length,_encode_length,patch_manifest
class AndroidManifest(unittest.TestCase):
    def test_android_utf8_extended_length(self):
        self.assertEqual(_length(b'\x81\x2c',0,True),(300,2))
        self.assertEqual(_encode_length(300,True),b'\x81\x2c')
    def test_android_utf16_extended_length(self):
        self.assertEqual(_length(bytes.fromhex('01803412'),0,False),(0x11234,4))
        self.assertEqual(_encode_length(0x11234,False),bytes.fromhex('01803412'))
    def test_reject_invalid_binary_manifest_before_rewriting(self):
        with self.assertRaises(ValueError):patch_manifest(struct.pack('<HHI',3,8,99),'org.test.app')
if __name__=='__main__':unittest.main()
