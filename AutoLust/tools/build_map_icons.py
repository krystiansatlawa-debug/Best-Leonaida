"""Generate high-contrast, distinct AutoLust map pins. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

root = Path(__file__).resolve().parents[1]
out = root / 'scripts/autolust/icons'
out.mkdir(parents=True, exist_ok=True)
pins = {
    'status': ('#35d9dd','diamond'), 'marlin': ('#fa518f','car'),
    'sunrise': ('#ffad43','sun'), 'leonida': ('#a189ff','flag'),
    'ubermacht': ('#4ca7ff','crown'), 'southside': ('#fa518f','steering'),
    'ocean_beach': ('#35d9dd','wave'), 'little_haiti': ('#ffad43','garage'),
    'vice_point': ('#a189ff','bolt'), 'key_largo': ('#76d96a','mountain'),
    'port_boat': ('#4ca7ff','boat'), 'island_motors': ('#f67abb','wheel'),
}
for key, (color, symbol) in pins.items():
    S = 4
    im = Image.new('RGBA',(128*S,128*S))
    d = ImageDraw.Draw(im)
    def pts(a): return [(round(x*S),round(y*S)) for x,y in a]
    def box(a): return tuple(round(x*S) for x in a)
    def poly(a,c='#ffffff'): d.polygon(pts(a),fill=c)
    def line(a,c='#ffffff',w=5): d.line(pts(a),fill=c,width=w*S,joint='curve')
    def oval(a,c='#ffffff'): d.ellipse(box(a),fill=c)
    def rect(a,c='#ffffff',r=3): d.rounded_rectangle(box(a),radius=r*S,fill=c)
    dark='#202039'
    if symbol=='diamond':
        poly([(36,43),(48,30),(80,30),(92,43),(64,73)])
        line([(36,43),(92,43)],dark,3);line([(48,30),(58,43),(64,73),(70,43),(80,30)],dark,3)
    elif symbol=='car':
        poly([(34,53),(41,42),(49,34),(79,34),(88,43),(95,53),(95,65),(33,65)])
        poly([(45,45),(51,38),(77,38),(84,45)],dark)
        oval((39,57,51,69),color);oval((77,57,89,69),color)
    elif symbol=='sun':
        oval((47,34,81,68));line([(32,69),(96,69)])
        for a,b in [((64,23),(64,30)),((39,30),(45,36)),((89,30),(83,36)),((32,51),(41,51)),((87,51),(96,51))]: line([a,b])
    elif symbol=='flag':
        line([(45,73),(45,29)]);poly([(48,30),(65,27),(82,33),(92,30),(92,51),(80,55),(64,48),(48,51)])
    elif symbol=='crown':
        poly([(34,37),(50,49),(64,28),(78,49),(94,37),(87,68),(41,68)])
        line([(42,73),(86,73)],color,4)
    elif symbol in ('steering','wheel'):
        oval((38,25,90,77));oval((44,31,84,71),dark);oval((58,45,70,57))
        line([(43,47),(60,51),(64,70)]);line([(85,47),(68,51)])
        if symbol=='wheel': oval((59,46,69,56),color)
    elif symbol=='wave':
        for y in (38,51,64): line([(33,y),(45,y-5),(57,y),(69,y+5),(81,y),(94,y-5)])
    elif symbol=='garage':
        poly([(32,44),(64,26),(96,44),(96,72),(32,72)])
        rect((43,46,85,72),dark)
        for y in (51,58,65): line([(47,y),(81,y)],color,3)
    elif symbol=='bolt':
        poly([(67,24),(41,54),(61,54),(55,78),(88,43),(69,43),(76,24)])
    elif symbol=='mountain':
        poly([(30,70),(52,35),(65,52),(77,29),(99,70)])
        poly([(45,47),(52,35),(60,46),(54,43)],color)
        poly([(69,43),(77,29),(85,44),(77,40)],color)
    elif symbol=='boat':
        poly([(31,56),(97,56),(85,69),(45,69)])
        poly([(61,29),(61,52),(39,52)])
        poly([(67,31),(87,52),(67,52)])
    # Cut out the dark fill used for details. Keep the artwork transparent.
    pixels=im.load()
    for yy in range(im.height):
        for xx in range(im.width):
            if pixels[xx,yy][:3]==(32,32,57):
                pixels[xx,yy]=(0,0,0,0)
    icon=im.resize((128,128),Image.Resampling.LANCZOS)
    # Outline the glyph itself, leaving the surrounding canvas transparent.
    alpha=icon.getchannel('A')
    outline=Image.new('RGBA',icon.size,(0,0,0,0))
    outline.putalpha(alpha.filter(ImageFilter.MaxFilter(7)))
    Image.alpha_composite(outline,icon).save(out/(key+'.png'))
