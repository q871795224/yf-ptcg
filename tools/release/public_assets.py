"""Generate this project's coin, motifs and effect textures without extracted game assets."""
import hashlib
import json
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont


def star(cx, cy, outer, inner, points=5, phase=-math.pi/2):
    return [(cx+math.cos(phase+i*math.pi/points)*(outer if i%2==0 else inner),
             cy+math.sin(phase+i*math.pi/points)*(outer if i%2==0 else inner)) for i in range(points*2)]


def generate(assets: Path, font_path: Path):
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
    sheet.save(assets/'effect.png')
    motifs=Image.new('L',(512,256)); draw=ImageDraw.Draw(motifs)
    for i in range(8):
        x=(i%4)*128; y=(i//4)*128
        if i==0:
            draw.ellipse((x+25,y+25,x+103,y+103),outline=240,width=8);draw.line((x+30,y+98,x+95,y+32),fill=255,width=7)
        elif i==1: draw.ellipse((x+25,y+25,x+103,y+103),outline=255,width=8)
        elif i==2: draw.polygon([(x+72,y+8),(x+30,y+72),(x+60,y+72),(x+48,y+120),(x+104,y+48),(x+72,y+48)],fill=255)
        elif i==3:
            pts=[(x+64+math.cos(a*.14)*a*.7,y+64+math.sin(a*.14)*a*.7) for a in range(65)]
            draw.line(pts,fill=240,width=7)
        elif i==4: draw.polygon([(x+26,y+42),(x+74,y+20),(x+109,y+66),(x+83,y+105),(x+25,y+93)],outline=255,width=8)
        elif i==5: draw.polygon(star(x+64,y+64,52,25,4),fill=255)
        elif i==6: draw.regular_polygon((x+64,y+64,46),n_sides=6,outline=255,width=8)
        else: draw.polygon(star(x+64,y+64,50,20),fill=255)
    motifs.save(assets/'energy-motifs.png')
    codes='GRWLPFDMNC'
    for i,code in enumerate(codes):
        image=Image.new('RGB',(256,256),(55,55,55)); d=ImageDraw.Draw(image)
        for row in range(-1,5):
            for col in range(-1,5):
                x=col*72+(row%2)*36; y=row*72
                if i%2: d.polygon(star(x,y,23,11,4+i%3),outline=(105,105,105))
                else: d.ellipse((x-21,y-21,x+21,y+21),outline=(100,100,100),width=3)
        image.save(assets/f'pattern_{code}.png')
    font=ImageFont.truetype(str(font_path),190)
    for label,filename,base in [('正','coin-heads.png',(213,167,69)),('反','coin-tails.png',(123,150,170))]:
        image=Image.new('RGB',(512,512),base);d=ImageDraw.Draw(image)
        for inset in [15,28,51]:d.ellipse((inset,inset,512-inset,512-inset),outline=(246,231,183),width=7)
        d.text((256,246),label,font=font,anchor='mm',fill=(49,57,60),stroke_width=2)
        image.save(assets/filename)
    vertices=[];uvs=[];faces=[]
    def vertex(x,y,z,u,v):
        vertices.append((x,y,z));uvs.append((u,v));return len(vertices)
    for side in [1,-1]:
        center=vertex(0,side*.008,0,.5,.5)
        ring=[vertex(.22*math.cos(n*math.tau/64),side*.008,.22*math.sin(n*math.tau/64),.5+.5*math.cos(n*math.tau/64),.5+.5*math.sin(n*math.tau/64)) for n in range(64)]
        for n in range(64):
            face=(center,ring[n],ring[(n+1)%64]);faces.append(face if side==1 else tuple(reversed(face)))
    for n in range(64):
        a=2+n;b=2+(n+1)%64;c=67+n;d=67+(n+1)%64
        faces.extend([(a,c,b),(b,c,d)])
    lines=['# yf-ptcg procedural coin v1']
    lines += ['v %.7f %.7f %.7f'%v for v in vertices]
    lines += ['vt %.7f %.7f'%v for v in uvs]
    lines += ['f '+' '.join(f'{i}/{i}' for i in f) for f in faces]
    (assets/'coin.obj').write_text('\n'.join(lines)+'\n')
    files=['effect.png','energy-motifs.png','coin-heads.png','coin-tails.png','coin.obj']+[f'pattern_{c}.png' for c in codes]
    return {name:hashlib.sha256((assets/name).read_bytes()).hexdigest() for name in files}


def write_provenance(project: Path, generated: dict, gallery: list, art_index: dict):
    record={'profile':'public','pocket_extracted_assets':False,
            'generated_assets':generated,
            'card_images':{'source':'Existing print scan reference index; artwork cropped from printed cards, no Pocket illustration overrides.',
                           'sources':art_index['sources']},
            'other_assets':{'font':'Upstream Noto Sans SC, SIL OFL-1.1; see assets/font-license.txt',
                            'symbols_and_card_back':'PtcgDeckAgent upstream card UI assets; third-party Pokémon imagery is not covered by the code license.'},
            'printing_records':len(gallery)}
    (project/'asset-provenance.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
