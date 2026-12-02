"""Restore approved art-team visuals and retain procedural fire as a reserve effect."""
import hashlib
import json
import math
from pathlib import Path
from PIL import Image, ImageDraw


def trainer_source(name):
    if name=='leaf.png': return 'https://play.pokemonshowdown.com/sprites/trainers/leaf-gen3.png'
    kanto = {'blue.png': 'rival_early', 'brock.png': 'leader_brock'}
    if name in kanto:
        return 'https://raw.githubusercontent.com/pret/pokefirered/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/graphics/trainers/front_pics/' + kanto[name] + '_front_pic.png'
    return 'https://play.pokemonshowdown.com/sprites/trainers/' + name


def generate_reserve_fire(assets: Path):
    assets.mkdir(parents=True, exist_ok=True)
    # Each frame is drawn from geometry. Black is transparent under additive blending.
    sheet=Image.new('RGB',(256,1024))
    for frame in range(16):
        tile=Image.new('RGB',(128,128)); draw=ImageDraw.Draw(tile)
        t=frame/15
        for layer,color in [(0,(170,40,4)),(1,(255,125,15)),(2,(255,235,125))]:
            radius=(52-layer*12)*math.sin(math.pi*(.1+.8*t))
            cx=64+math.sin(frame*.7+layer)*5
            cy=78-t*18
            points=[]
            for n in range(9):
                angle=n*math.tau/9
                r=radius*(.75+.25*math.sin(n*2+frame*.45))
                points.append((cx+math.cos(angle)*r,cy+math.sin(angle)*r-(22 if n in (5,6) else 0)))
            draw.polygon(points,fill=color)
        sheet.paste(tile,((frame%2)*128,(frame//2)*128))
    target=assets/'reserve/yf-fire-v1.png'
    target.parent.mkdir(parents=True,exist_ok=True)
    sheet.save(target)
    return {'reserve/yf-fire-v1.png': hashlib.sha256(target.read_bytes()).hexdigest()}


def restore_authored(assets: Path, source: Path):
    """Use the approved art-team delivery, never infer origin from legacy names."""
    import shutil
    names=['coin.obj','coin-heads.png','coin-tails.png','effect.png','energy-motifs.png']
    names += [f'pattern_{c}.png' for c in 'CDFGLMNPRW']
    for name in names:
        shutil.copyfile(source/name,assets/name)
    shutil.copytree(source/'reserve',assets/'reserve',dirs_exist_ok=True)
    return {name:hashlib.sha256((assets/name).read_bytes()).hexdigest() for name in names}


def booster_fronts(assets: Path):
    result={}
    for code,color in [('CSM1aC','red'),('CSM1bC','green'),('CSM1cC','blue')]:
        for size,suffix,image in [(5,'',1),(25,'-25',2)]:
            name=f'packs/{code}{suffix}.png'
            result[name]=dict(source=f'https://image.pokemon.com.cn/wp-content/uploads/2025/11/special-tcg-Sun_Moon-img-img_{color}_card{image}.png',
                              product='https://www.pokemon.cn/special-tcg-sun_moon',
                              usage=f'Official {size}-card product front, trimmed to pouch bounds',
                              sha256=hashlib.sha256((assets/name).read_bytes()).hexdigest())
    return result


def write_provenance(project: Path, authored: dict, gallery: list, art_index: dict, prints: dict):
    illustrations={}
    for card in gallery:
        key=card['artwork']
        if key not in art_index['sources']:
            illustrations[key]={'source':'Project art team; confirmed by maintainer on 2026-11-30',
                                'sha256':hashlib.sha256((project/'print_art'/(key+'-art.bin')).read_bytes()).hexdigest()}
    record={'profile':'public','pocket_extracted_assets':False,
            'provenance_correction':{'confirmed_by':'Project maintainer','date':'2026-11-30',
                'statement':'Original coin, energy motifs, fire, element patterns and standalone illustrations were supplied by the project art team. Prior Pocket extraction attribution was incorrect; legacy filenames and index keys are retained for compatibility.'},
            'booster_fronts':booster_fronts(project/'assets'),
            'trainer_sprites':{f'trainers/{p.name}':{'source':trainer_source(p.name),
                'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in sorted((project/'assets/trainers').glob('*.png'))},
            'visual_baseline':'0.16', 'authored_assets':authored, 'generated_assets':{},
            'reserve_effects':{'yf_fire_v1':{'file':'assets/reserve/yf-fire-v1.png','enabled':False,
                'cols':2,'rows':8,'fps':30,'source':'Project procedural fire from 0.17.1',
                'sha256':hashlib.sha256((project/'assets/reserve/yf-fire-v1.png').read_bytes()).hexdigest()}},
            'card_images':{'source':'Printed card references plus standalone illustrations supplied by the project art team.',
                           'derived_layout':'GX prints preserve their complete Simplified Chinese composition with live foil. Ordinary non-GX cards use native Chinese templates and standalone illustrations. Original references remain separately available.',
                           'complete_chinese_prints':prints, 'sources':art_index['sources'], 'authored_illustrations':illustrations},
            'other_assets':{'font':'Upstream Noto Sans SC, SIL OFL-1.1; see assets/font-license.txt',
                            'rarity_icons':'Microsoft Fluent Emoji 3D Gem stone and Star (MIT), see assets/pack-effects-license.txt',
                            'pack_effects':'gl-transitions: Hewlett-Packard InvertedPageCurl (BSD-3-Clause), hjm1fb GlowDissolve (MIT); see assets/pack-effects-license.txt',
                            'symbols_and_card_back':'PtcgDeckAgent upstream card UI assets; third-party Pokémon imagery is not covered by the code license.'},
            'printing_records':len(gallery)}
    generated=project/'generated-art.json'
    if generated.exists():
        entries=json.loads(generated.read_text())['artworks']
        printings=sum(len(entry['printing_ids']) for entry in entries.values())
        record['card_images']['derived_layout']=f'{len(entries)} generated full-composition illustrations supply native Chinese templates for {printings} matching printings. Other GX prints retain their complete Simplified Chinese composition. Original Chinese and English references remain separately available.'
        record['card_images']['generated_illustrations']={
            'manifest':'generated-art.json','manifest_sha256':hashlib.sha256(generated.read_bytes()).hexdigest(),
            'artworks':len(entries),'source':'Personal image generation and local FLUX candidates; repaired artworks selected by maintainer, other candidates retained',
            'rights':'Derived Pokémon card imagery; excluded from Apache code license'}
    (project/'asset-provenance.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
