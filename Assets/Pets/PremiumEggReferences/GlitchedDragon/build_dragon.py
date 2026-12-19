"""Run in Blender background mode. Reuse BALL's premium pet shapes and vertex colour packer."""
import sys
from pathlib import Path
from math import sin, cos, pi
import bpy

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "concepts-2026-12-13"))
import build as art
from build import ball, sweep, skin, paint, sides, G, A

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
art.root = bpy.data.objects.new("Glitched Dragon", None)
bpy.context.scene.collection.objects.link(art.root)
art.groups = {k: [] for k in ("Body", G, A, "Tip", "Edge1", "Edge2", "Edge3")}
art.mats = {k: art.material(k) for k in art.groups}
violet = "1B0D49 361580 5224B8 6938E8"
lime, cyan, pink = "65FF08", "15F6FF", "FF34DC"


def plate(name, outline, y, thickness, color, layer=G):
    rows = [[(x, y + d, z) for x, z in outline] for d in (-thickness/2, thickness/2)]
    skin(name, rows, [color]*len(outline)*2, layer, False)


def pixel(x, y, z, w, h, color, layer=A):
    plate("Signal", [(x-w,z-h),(x+w,z-h),(x+w,z+h),(x-w,z+h)], y, .045, color, layer)


art.face(violet, None, "8D87FC BDBAFF D4CBFF", smile=False)
for s in sides:
    for front in sides:
        ball((s*.55,front*.694,.121),(.184,.193,.158),violet,label="Paw")
    x = s*.399
    iris = "0BF6FF 008ABC 121236" if s < 0 else "FF40DE C400BA 300F52"
    ball((x,-.953,1.04),(.249,.052,.269),"200F39",n=18,label="Lash")
    ball((x,-.98,1.04),(.235,.062,.254),iris,n=18,label="Iris")
    ball((x,-1.013,1.08),(.205,.063,.199),"13112B 07051C 211339",n=18,label="Pupil")
    ball((x-.068,-1.074,1.161),(.058,.016,.06),"FFFFFF",n=10,label="Catchlight")
    ball((s*.631,-.951,.797),(.101,.014,.06),"F58BDA FF53B5 F58BDA",label="Blush")
    sweep([(s*.14*j/8,-.965,.821-.048*sin(pi*j/8)) for j in range(9)],.017,art.ink,n=7)
    def horn(t):
        return (s*(.405+.105*t*t),-.21+.45*t*t,1.90+.88*t)
    times = [0,.16,.34,.49,.62,.72]
    sweep([horn(t) for t in times],[.228,.228,.207,.178,.14,.118],
          "220F58 421892 692EE3",n=16,label="Swept horn")
    if s > 0:
        sweep([horn(.715),horn(.727)],[.12,.114],lime,G,n=16)
        sweep([horn(.961),horn(1.035),horn(1.113)],[.105,.075,.013],lime,"Tip",n=16,label="Dropped frame")
    else:
        sweep([horn(.715),horn(.84),horn(.95),horn(1)],[.12,.088,.048,.01],
              "2076FF 18F8FF A6FFFF",G,n=16)
plate("Bolt", [(-.038,1.851),(.113,1.851),(.047,1.697),(.148,1.697),
               (-.075,1.438),(-.015,1.628),(-.14,1.628)],-.917,.05,lime)

# The wing plane sweeps back as it spreads. The stair steps are real cutouts.
for s in sides:
    def wing(x, z, d=0):
        return (s*x, .33+.56*(x-.81)+d, z)
    top = [(.805,1.83),(.97,2.046),(1.116,2.171),(1.27,2.193),
           (1.45,2.14),(1.65,2.02),(1.85,1.87),(2.07,1.652)]
    stairs = [(.81,1.184),(1.218,1.184),(1.218,1.34),(1.52,1.34),
              (1.52,1.499),(1.81,1.499),(1.81,1.652),(2.07,1.652)]
    outline = top + stairs[-2::-1]
    skin("Starfield",[[wing(x,z,d) for x,z in outline] for d in (-.049,.049)],
         [paint("026FEE 4333E4 3611B4 201055",z-1.17) for x,z in outline]*2,"Body",False)
    sweep([wing(x,z) for x,z in top],[.1,.101,.097,.092,.084,.07,.055,.022],
          "311361 9847FF 5225D9",n=10,label="Wing spar")
    for j,((x,z),(u,v)) in enumerate(zip(stairs,stairs[1:])):
        layer = "Edge" + str(1 if j<2 else 2 if j<5 else 3)
        w=.031
        rect=[(x-w,z-w),(u+w,z-w),(u+w,v+w),(x-w,v+w)]
        skin("RGB step",[[wing(a,b,d) for a,b in rect] for d in (-.066,.066)],
             ["FFFFFF"]*8,layer,False)
    for x,z,r in [(1.224,1.822,.095),(1.126,1.52,.053),(1.54,1.746,.038)]:
        star=[(x+cos(i*pi/4)*r*(.27 if i%2 else 1),z+sin(i*pi/4)*r*(.27 if i%2 else 1.16)) for i in range(8)]
        skin("Starlight",[[wing(a,b,d) for a,b in star] for d in (-.059,.059)],
             ["FFF3FF"]*16,G,False)
    for x,z,w,h,col in [(1.32,2.34,.21,.014,pink),(1.6,2.25,.25,.016,cyan),
                        (1.88,2.11,.14,.016,lime),(2.06,1.97,.04,.04,pink),
                        (2.16,1.79,.059,.059,cyan),(1.89,1.38,.05,.05,pink),
                        (1.67,1.27,.138,.012,cyan),(1.45,1.14,.043,.043,lime)]:
        pixel(s*x,1.12,z+(.062 if s>0 else 0),w,h,col)

sweep([(.54,.65,.638),(.77,1.01,.578),(1.02,1.23,.58),(1.21,1.41,.648),
       (1.37,1.53,.677),(1.48,1.61,.803)], [.21,.192,.172,.143,.115,.084],
       "201050 42218B 6E36E0",n=14,label="Tail")
arrow=[(1.29,1.002),(1.29,1.09),(1.72,1.19),(1.69,.815),(1.603,.815),
       (1.603,.892),(1.51,.892),(1.51,.945),(1.405,.945),(1.405,1.002)]
skin("Cursor", [[(x,1.64+(x-1.5)*.81+d,z-.155) for x,z in arrow] for d in (-.081,.081)],
     [lime]*len(arrow)*2,G,False)
pixel(1.826,1.948,.991,.047,.047,lime,G)
for layer, parts in art.groups.items():
    art.pack("AdminDragon"+layer,parts,art.axis,art.axis,color_layer="Glaze")
    for part in parts:
        part["Layer"]=layer
        if layer.startswith("Edge"):
            part.color=(*(v/255 for v in art.rgb([cyan,lime,pink][int(layer[-1])-1])),1)
bpy.ops.wm.save_as_mainfile(filepath=str(HERE/"GlitchedDragon.blend"),compress=True)
