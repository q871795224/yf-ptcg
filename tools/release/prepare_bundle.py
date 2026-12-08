"""Assemble public release assets and a credential-free, runnable Godot source snapshot."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import zipfile
import re
import subprocess
ROOT=Path(__file__).resolve().parents[2]

def sha256(path):
    with Path(path).open('rb') as stream:return hashlib.file_digest(stream,'sha256').hexdigest()

def generated_art_files(provenance,read_bytes):
    record=provenance['card_images'].get('generated_illustrations')
    if not record:return set()
    if record['manifest']!='generated-art.json':raise ValueError('Unexpected generated artwork manifest')
    raw=read_bytes(record['manifest'])
    if hashlib.sha256(raw).hexdigest()!=record['manifest_sha256']:raise ValueError('Generated artwork manifest changed')
    artworks=json.loads(raw)['artworks']
    if len(artworks)!=record['artworks']:raise ValueError('Generated artwork count changed')
    files=set()
    for key,entry in artworks.items():
        path='print_art/'+key+'-generated-art.bin'
        if '/' in key or '\\' in key or entry['resource']!='res://'+path:raise ValueError('Unexpected generated artwork path')
        if hashlib.sha256(read_bytes(path)).hexdigest()!=entry['sha256']:raise ValueError('Generated artwork changed: '+key)
        files.add(Path(path).name)
    return files

def b_collection_print_files(provenance, gallery, read_bytes):
    records = provenance['card_images'].get('b_collection_prints', {})
    expected = {c['id']: c['cn_url'] for c in gallery
                if c['sub'] != '基本能量' and not (c.get('artwork') or c.get('full_print'))}
    if records.keys() != expected.keys():
        raise ValueError('B collection print inventory differs from gallery')
    files = set()
    for key, record in records.items():
        if not re.fullmatch(r'[0-9]+', key) or record['source'] != expected[key]:
            raise ValueError('B collection print source mismatch: ' + key)
        name = f'b-collection-{key}.bin'
        if hashlib.sha256(read_bytes('print_art/' + name)).hexdigest() != record['sha256']:
            raise ValueError('B collection print changed: ' + key)
        files.add(name)
    return files

def b_rendered_print_files(provenance, gallery, read_bytes):
    records = provenance['card_images'].get('b_rendered_prints', {})
    eligible = {c['uid'] for c in gallery if not (c.get('artwork') or c.get('full_print'))
                and c['sub'] != '基本能量' and not c['name'].endswith('GX')
                and c['rarity'] not in {'RR', 'SR', 'SSR', 'UR'}}
    if not records.keys() <= eligible:
        raise ValueError('B rendered prints contain an unexpected printing')
    files = set()
    for uid, record in records.items():
        key = record['asset']
        if not re.fullmatch(r'b-en-[A-Za-z0-9-]+', key):
            raise ValueError('Unexpected B rendered print path: ' + uid)
        for suffix, checksum in [('.bin', 'reference_sha256'), ('-art.bin', 'artwork_sha256')]:
            name = key + suffix
            if hashlib.sha256(read_bytes('print_art/' + name)).hexdigest() != record[checksum]:
                raise ValueError('B rendered print changed: ' + uid + ' ' + name)
            files.add(name)
    return files

def create_manifest(apk,config,tag):
    if tag!='v'+config['version_name']:raise ValueError('Release tag must match the built version')
    if type(config['version_code']) is not int or config['version_code']<=0:raise ValueError('Positive integer version code required')
    apk=Path(apk)
    if not apk.name.endswith('.apk') or not 0<apk.stat().st_size<=512*1024*1024:raise ValueError('Invalid APK')
    return dict(schema=1,package_name=config['package_name'],version_name=config['version_name'],version_code=config['version_code'],
                tag_name=tag,apk_name=apk.name,size=apk.stat().st_size,sha256=sha256(apk))

def prepare(project,apk,out,source_repo,aapt="aapt",notes_file=None):
    config=json.loads((project/'app-release.json').read_text())
    badging=subprocess.check_output([str(aapt),'dump','badging',str(apk)],text=True)
    actual=re.search(r"package: name='([^']+)' versionCode='([0-9]+)' versionName='([^']+)'",badging)
    if not actual or (actual[1],int(actual[2]),actual[3])!=(config['package_name'],config['version_code'],config['version_name']):
        raise ValueError('APK package/version does not match the source configuration')
    provenance=json.loads((project/'asset-provenance.json').read_text())
    if provenance.get('profile')!='public' or provenance.get('pocket_extracted_assets') is not False:raise ValueError('Only the public asset profile may be published')
    for name,expected in {**provenance.get('generated_assets',{}),**provenance.get('authored_assets',{})}.items():
        if sha256(project/'assets'/name)!=expected:raise ValueError('Tracked visual asset changed: '+name)
    for name,record in {**provenance.get('booster_fronts',{}),**provenance.get('trainer_sprites',{})}.items():
        if sha256(project/'assets'/name)!=record['sha256']:raise ValueError('Published artwork changed: '+name)
    gallery=json.loads((project/'gallery.json').read_text())
    prints=provenance['card_images'].get('complete_chinese_prints',{})
    complete={c['id']:c for c in gallery if c.get('cn_original',c.get('full_print'))}
    if set(prints)!=set(complete) or {p.stem for p in (project/'assets/prints').glob('*.png')}!=set(prints):
        raise ValueError('Complete print inventory differs from gallery')
    for key,card in complete.items():
        if card.get('cn_original',card.get('full_print'))!='res://assets/prints/'+key+'.png' or sha256(project/'assets/prints'/(key+'.png'))!=prints[key]['sha256']:
            raise ValueError('Complete print source mismatch: '+key)
    references={**provenance['card_images']['sources'],**provenance['card_images'].get('authored_illustrations',{})}
    for key,spec in provenance['card_images'].get('authored_illustrations',{}).items():
        if sha256(project/'print_art'/(key+'-art.bin'))!=spec['sha256']:raise ValueError('Authored illustration changed: '+key)
    for spec in provenance.get('reserve_effects',{}).values():
        if sha256(project/spec['file'])!=spec['sha256']:raise ValueError('Reserve effect changed')
    if len(gallery)!=604 or any(c['artwork']not in references for c in gallery):raise ValueError('Public gallery contains an untracked illustration override')
    expected_art={c['reference']+'.bin' for c in gallery}|{c['artwork']+'-art.bin' for c in gallery if c['sub']!='基本能量' and not c.get('full_print')}
    launch_gallery=json.loads((project/'launch-b.json').read_text())['gallery']
    for card in launch_gallery:
        for field,suffix,checksum in [('reference','.bin','reference_sha256'),('artwork','-art.bin','artwork_sha256')]:
            if field not in card:continue
            key=card[field];name=key+suffix
            spec=references.get(key,{})
            if '/' in key or '\\' in key or checksum not in spec or sha256(project/'print_art'/name)!=spec[checksum]:
                raise ValueError('Launch B artwork source mismatch: '+key)
            expected_art.add(name)
    expected_art |= generated_art_files(provenance,lambda name:(project/name).read_bytes())
    expected_art |= b_collection_print_files(provenance, launch_gallery, lambda name:(project/name).read_bytes())
    expected_art |= b_rendered_print_files(provenance, launch_gallery, lambda name:(project/name).read_bytes())
    if {p.name for p in (project/'print_art').iterdir() if p.is_file() and p.suffix=='.bin'}!=expected_art:raise ValueError('Unexpected card art files in public project')
    out.mkdir(parents=True,exist_ok=True);source_repo.mkdir(parents=True,exist_ok=True)
    target=out/f'PTCG-A-{config["version_name"]}.apk';shutil.copyfile(apk,target)
    bundle=out/f'game-assets-v{config["version_name"]}.zip'
    with zipfile.ZipFile(bundle,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
        for folder in ['assets','print_art']:
            for p in sorted((project/folder).rglob('*')):
                if p.is_file() and not p.name.endswith(('.import','.uid')):
                    if p.is_symlink():raise ValueError('Asset symlink is not allowed')
                    archive.write(p,p.relative_to(project))
    manifest=create_manifest(target,config,'v'+config['version_name'])
    if (project/'ApkDelta.gd').is_file():manifest['delta_capable']=True
    if notes_file:manifest['notes']=Path(notes_file).read_text()
    files=[target,bundle,out/'update.json',out/'asset-provenance.json']
    content_source=ROOT/'docs/releases'/f'{config["version_name"]}-content.json'
    if content_source.is_file():
        payload=json.loads(content_source.read_text())
        revision=payload.get('revision')
        if payload.get('schema')!=1 or payload.get('client_version_code')!=config['version_code'] or type(revision) is not int or not 1<=revision<=1000000:
            raise ValueError('Content patch does not match the built version')
        content_file=out/f'runtime-content-{config["version_code"]}-{revision}.json'
        shutil.copyfile(content_source,content_file)
        if not 1<=content_file.stat().st_size<=65536:raise ValueError('Content patch size exceeds bounds')
        manifest['content']=dict(name=content_file.name,client_version_code=config['version_code'],
            revision=revision,size=content_file.stat().st_size,sha256=sha256(content_file))
        files.append(content_file)
    if len(json.dumps(manifest,ensure_ascii=False).encode())>65536:raise ValueError('Update manifest too large')
    (out/'update.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    shutil.copyfile(project/'asset-provenance.json',out/'asset-provenance.json')
    (out/'SHA256SUMS').write_text(''.join(sha256(p)+'  '+p.name+'\n' for p in files))
    game=source_repo/'game';game.mkdir(exist_ok=True)
    copied={}
    for p in sorted(project.rglob('*')):
        relative=p.relative_to(project)
        if not p.is_file() or p.is_symlink() or relative.parts[0] in ['assets','print_art','.godot']:continue
        if p.suffix not in ['.gd','.tscn','.gdshaderinc','.gdshader','.json','.uid'] and p.name!='project.godot':continue
        if p.name in ('export_presets.cfg','native-battle-rules.json','ptcg.gdextension.uid'):continue
        destination=game/relative;destination.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,destination)
        copied[str(relative)]=sha256(destination)
    portable='''[preset.0]
name="Android"
platform="Android"
runnable=true
export_filter="all_resources"
include_filter="*.json,print_art/*.bin,assets/font-license.txt,assets/pack-effects-license.txt,contracts/ptcgdap/*.json"
exclude_filter=""
export_path="../build/PTCG-A.apk"
[preset.0.options]
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code={version_code}
version/name="{version_name}"
package/unique_name="{package_name}"
package/name="PTCG A卡池对战"
package/signed=true
screen/immersive_mode=true
permissions/internet=true
permissions/access_network_state=true
permissions/custom_permissions=PackedStringArray("android.permission.REQUEST_INSTALL_PACKAGES")
'''.format(**config)
    (game/'export_presets.cfg').write_text(portable)
    tool_dest=source_repo/'tools/release';tool_dest.mkdir(parents=True,exist_ok=True)
    for name in ['release.py','prepare_bundle.py','fetch_assets.py','public_assets.py','finalize_apk.py','verify_android_release.py','apk_delta.py']:
        shutil.copyfile(ROOT/'tools/release'/name,tool_dest/name)
    shutil.copytree(ROOT/'tools/release/tests',tool_dest/'tests',dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__'))
    for name in ('rust','tools/rust-engine'):
        if (ROOT/name).is_dir():
            shutil.copytree(ROOT/name,source_repo/name,dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__','target'))
    skill=ROOT/'.agents/skills/yf-ptcg-release'
    if skill.exists():shutil.copytree(skill,source_repo/'.agents/skills/yf-ptcg-release',dirs_exist_ok=True)
    tests=source_repo/'tools/pocket/tests';tests.mkdir(parents=True,exist_ok=True)
    for p in (ROOT/'tools/pocket/tests').glob('*.gd'):shutil.copyfile(p,tests/p.name)
    docs=source_repo/'docs';docs.mkdir(exist_ok=True)
    for name in ['ROADMAP.md','RELEASING.md','ASSET-PROVENANCE.md']:shutil.copyfile(ROOT/'docs'/name,docs/name)
    if content_source.is_file():
        (docs/'releases').mkdir(exist_ok=True)
        shutil.copyfile(content_source,docs/'releases'/content_source.name)
    collection_notes=ROOT/'docs/notes/collection-ui.md'
    if collection_notes.exists():
        (docs/'notes').mkdir(exist_ok=True)
        shutil.copyfile(collection_notes,docs/'notes/collection-ui.md')
    pack_notes=ROOT/'docs/research/pack-opening.md'
    if pack_notes.exists():
        (docs/'research').mkdir(exist_ok=True)
        shutil.copyfile(pack_notes,docs/'research/pack-opening.md')
    art_notes=ROOT/'docs/research/a-pool-artwork.md'
    if art_notes.exists():
        (docs/'research').mkdir(exist_ok=True)
        shutil.copyfile(art_notes,docs/'research/a-pool-artwork.md')
    (docs/'PLAN.md').write_text('# 当前进度\n\n已发布 '+config['version_name']+'：固定首发 A 池 461 个卡号、22 套预组、自由对战、图鉴组牌、存档恢复及游戏内更新。\n\n0.18 重做牌组列表、总览和编辑，支持卡牌区域滑动，并修正支援者排版和全图卡构图。继续保留经确认的美工资源；来源更正见 [ASSET-PROVENANCE.md](ASSET-PROVENANCE.md)。设计见 [手机图鉴与牌组](notes/collection-ui.md)。\n\n0.19 加入开包、收藏与按持有量组牌。0.19.5 开放训练家冒险前四关。0.19.6 接续到首座道馆，开放劲敌再战、山麓补给站和岩峰徽章。0.19.7 增加训练家开场、对战属性特效、逐段命中和简中原卡对照。0.19.8 支持冒险重开，全图采用简中原版，完整素材统计见[图源盘点](research/a-pool-artwork.md)。0.19.9 将冒险持有卡牌与个人收藏分开，每局独立组牌和领奖。0.19.10 加入金币商店、熔卡和三套冒险牌组，击败尼比道馆的小刚后可从其实战牌组选一张加入本局。Android 实机验收随版本试玩继续。产品路线见 [ROADMAP.md](ROADMAP.md)，验证记录见 Releases 的更新说明。\n')
    readme=ROOT/'README.md'
    if not readme.exists():readme=ROOT/'docs/README-public.md'
    text=readme.read_text()
    text=re.sub(r'当前版本：\*\*[^*]+\*\*', '当前版本：**'+config['version_name']+'**',text)
    text=re.sub(r'PTCG-A-[0-9]+\.[0-9]+\.[0-9]+\.apk',target.name,text)
    (source_repo/'README.md').write_text(text)
    license_path=ROOT/'LICENSE'
    if not license_path.exists():license_path=ROOT/'PtcgDeckAgent-Windows/source/LICENSE'
    shutil.copyfile(license_path,source_repo/'LICENSE')
    (source_repo/'NOTICE').write_text('''yf-ptcg
Based on PtcgDeckAgent by beralee and contributors:
https://github.com/beralee/PtcgDeckAgent
Upstream code: Apache License 2.0; see LICENSE.
The bundled Godot rules dependency closure retains the upstream implementation.
Local additions cover the A-era effects, mobile board, deck library and updater.
Generated copies of GameStateMachine, PokemonSlot, BenchLimitHelper and
EffectRareCandy include A-era type, bench-limit and evolution hooks.
Noto Sans SC is distributed under SIL OFL-1.1 in the asset bundle.
Pokémon card names, card imagery, symbols and the card back belong to their
respective owners and are not licensed by the Apache code license.
The original coin, energy motifs, fire, element patterns and standalone
illustrations were supplied by the project art team, as confirmed by the
maintainer on 2026-11-30. Prior Pocket extraction attribution was incorrect.
Procedural fire from 0.17.1 is retained as a disabled reserve effect.
See docs/ASSET-PROVENANCE.md and game/asset-provenance.json.
This is an unofficial, noncommercial fan project.
''')
    if not (source_repo/'AGENTS.md').exists():
        (source_repo/'AGENTS.md').write_text('''# yf-ptcg 工作约定

- 游戏内原版硬币、能量动效、火焰、属性底纹及独立插画由项目美工提供，维护者于 2026-11-30 确认。此前 Pocket 提取来源记录有误，详见 docs/ASSET-PROVENANCE.md。
- 0.17.2 的视觉基线为 0.16；0.17.1 程序火焰作为储备默认不启用。不得因历史路径、文件名或外观相似而替换视觉资源。
- 素材通过同版本 Release 资源包获取，来源与校验值保存在 game/asset-provenance.json。Apache 代码许可不覆盖第三方宝可梦图像。
- 保留既有规则、AI 和本地存档，修复与发布适配避免顺带改动样式。
- 发版递增版本码，沿用包名及签名，检查最终 APK、存档恢复和首页更新流程；真机未测须明确写出。
- 发布、查询和恢复任务优先使用 `.agents/skills/yf-ptcg-release/SKILL.md` 与 `python3 tools/release/release.py`；后台任务无需持续轮询。
- 密钥、存档、Godot 缓存和临时产物不进入源码提交。
''')
    if not (source_repo/'.gitignore').exists():
        (source_repo/'.gitignore').write_text('''game/.godot/
game/native-battle-rules.json
game/ptcg.gdextension
game/ptcg.gdextension.uid
game/lib/libptcg_godot.dylib
game/lib/libptcg_godot.so
rust/target
game/assets/
game/print_art/
.local/
build/
__pycache__/
*.py[cod]
*.keystore
*.jks
*.save
*.tmp
.DS_Store
''')
    (source_repo/'source-manifest.json').write_text(json.dumps(dict(version=config['version_name'],apk_sha256=manifest['sha256'],
        asset_bundle=bundle.name,asset_bundle_sha256=sha256(bundle),upstream='https://github.com/beralee/PtcgDeckAgent',game_sources=copied),indent=2)+'\n')
    return manifest

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project',type=Path,required=True);parser.add_argument('--apk',type=Path,required=True)
    parser.add_argument('--aapt',default='aapt');parser.add_argument('--notes-file',type=Path);parser.add_argument('--out',type=Path,required=True);parser.add_argument('--source-repo',type=Path,required=True)
    a=parser.parse_args();print(json.dumps(prepare(a.project,a.apk,a.out,a.source_repo,a.aapt,a.notes_file),indent=2))
