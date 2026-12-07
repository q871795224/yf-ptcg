"""Check the shipped APK with independent Android tools before publishing."""
import argparse,hashlib,json,os,re,subprocess,zipfile
from pathlib import Path
from prepare_bundle import b_collection_print_files, b_rendered_print_files, generated_art_files

def verify(apk,tools,jdk,expected_certificate=None):
    tools=Path(tools);env=dict(os.environ,JAVA_HOME=str(jdk),PATH=str(Path(jdk)/'bin')+os.pathsep+os.environ['PATH'])
    def command(name,*args):return subprocess.check_output([str(tools/name),*map(str,args)],env=env,text=True,stderr=subprocess.STDOUT)
    badging=command('aapt','dump','badging',apk)
    xml=command('aapt','dump','xmltree',apk,'AndroidManifest.xml')
    permissions=command('aapt','dump','permissions',apk)
    signature=command('apksigner','verify','--verbose','--print-certs',apk)
    command('zipalign','-c','-P','16','4',apk)
    for name in ['INTERNET','ACCESS_NETWORK_STATE','REQUEST_INSTALL_PACKAGES']:
        if 'android.permission.'+name not in permissions:raise ValueError('Missing Android permission '+name)
    debug=re.search(r'android:debuggable[^\n]*=\(type 0x12\)0x([a-f0-9]+)',xml)
    if debug and int(debug[1],16)!=0:raise ValueError('Debuggable APK cannot be released')
    providers=re.findall(r'android:authorities[^\n]*="([^"]+)"',xml)
    if len(providers)!=len(set(providers)):raise ValueError('Provider authority collision')
    for scheme in [2,3]:
        if not re.search(r'Verified using v'+str(scheme)+r' scheme[^\n]*: true',signature):raise ValueError('Missing APK signature scheme v'+str(scheme))
    certificate=re.search(r'Signer #1 certificate SHA-256 digest: ([a-f0-9]+)',signature)[1]
    if expected_certificate and certificate!=expected_certificate:raise ValueError('Signing certificate changed')
    with zipfile.ZipFile(apk) as z:
        if len(z.namelist())!=len(set(z.namelist())):raise ValueError('Duplicate APK entries')
        config=json.loads(z.read('assets/app-release.json'))
        match=re.search(r"package: name='([^']+)' versionCode='([0-9]+)' versionName='([^']+)'",badging)
        if not match or (match[1],int(match[2]),match[3])!=(config['package_name'],config['version_code'],config['version_name']):raise ValueError('APK version metadata mismatch')
        if config['package_name']+'.fileprovider'not in providers:raise ValueError('Missing download file provider')
        paths=command('aapt','dump','xmltree',apk,'res/xml/godot_provider_paths.xml')
        if 'files-path'not in paths:raise ValueError('File provider cannot expose app download files')
        if {n.split('/')[1] for n in z.namelist() if n.startswith('lib/')}!={'arm64-v8a'}:raise ValueError('Unexpected ABI set')
        gallery=json.loads(z.read('assets/gallery.json'));data=json.loads(z.read('assets/data.json'));provenance=json.loads(z.read('assets/asset-provenance.json'))
        if len(gallery)!=604 or len(data['cards'])!=461 or not all(c['playable'] for c in gallery):raise ValueError('A pool coverage changed')
        if provenance.get('pocket_extracted_assets') is not False:raise ValueError('Private Pocket asset profile')
        prints=provenance['card_images'].get('complete_chinese_prints',{})
        names=set(z.namelist())
        rust_entries={'assets/native-battle-rules.json','assets/ptcg.gdextension','lib/arm64-v8a/libptcg_godot.so'}
        rust_enabled=bool(names & rust_entries)
        if rust_enabled and not rust_entries <= names:
            raise ValueError('Missing Rust battle files: '+', '.join(sorted(rust_entries - names)))
        for card in gallery:
            original=card.get('cn_original',card.get('full_print'))
            if original:
                asset='assets/'+original.removeprefix('res://')
                if card['id'] not in prints or asset+'.import' not in names:
                    raise ValueError('Missing full print in APK: '+card['id'])
        references={**provenance['card_images']['sources'],**provenance['card_images'].get('authored_illustrations',{})}
        generated_art_files(provenance,lambda name:z.read('assets/'+name))
        launch_gallery = json.loads(z.read('assets/launch-b.json'))['gallery']
        b_collection_print_files(provenance, launch_gallery, lambda name:z.read('assets/'+name))
        b_rendered_print_files(provenance, launch_gallery, lambda name:z.read('assets/'+name))
        if not all(c['artwork']in references for c in gallery):raise ValueError('Untracked illustration remains')
        for key,spec in provenance['card_images'].get('authored_illustrations',{}).items():
            if hashlib.sha256(z.read('assets/print_art/'+key+'-art.bin')).hexdigest()!=spec['sha256']:raise ValueError('Authored illustration changed in APK: '+key)
        for script in ['AppUpdater','AndroidInstaller','UpdatePolicy']:
            if 'assets/'+script+'.gdc'not in z.namelist():raise ValueError('Missing updater component '+script)
    with Path(apk).open('rb') as stream:digest=hashlib.file_digest(stream,'sha256').hexdigest()
    return dict(version=config['version_name'],version_code=config['version_code'],package=config['package_name'],sha256=digest,
                certificate_sha256=certificate,signature_v2=True,signature_v3=True,alignment_kb=16,debuggable=False,providers=providers,
                public_asset_profile=True,card_numbers=461,printing_records=604,rust_battle=rust_enabled,android_device_tested=False)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ['apk','tools','jdk']:parser.add_argument('--'+name,type=Path,required=True)
    parser.add_argument('--expected-certificate');a=parser.parse_args()
    print(json.dumps(verify(a.apk,a.tools,a.jdk,a.expected_certificate),ensure_ascii=False,indent=2))
