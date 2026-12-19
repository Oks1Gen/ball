"""Model and pack the seven approved Ocean Depths lane decorations."""

import base64
import json
import math
import struct
import subprocess
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))

from geometry import assembly, ball, beam, box, lathe, material, mesh, normals, rock, solidify, surface, tube
from lanes import STRIP_LENGTHS, GOAL_DISTANCE_RATIO, badge, coral_branch

ROOT = Path(__file__).resolve().parents[4]
DEST = ROOT / "RojoTest" / "src" / "server" / "OceanTrainingMeshes"
UP = (0, 0, 1)
FORWARD = (0, -1, 0)
SIDES = (-1, 1)


def pigment(name, rgb, **kwargs):
    return material(name, rgb, **kwargs)


def cap(name, at, size, mat, edge=.048):
    return box(name, at, size, mat, edge)


def jewel(name, at, wide, tall, deep, colors):
    x, y, z = at
    points = [(x, y, z+tall), (x+wide, y, z), (x, y+deep, z),
              (x-wide, y, z), (x, y-deep, z), (x, y, z-tall)]
    faces = [(pole, a, 1+a%4) for pole in (0, 5) for a in range(1, 5)]
    obj = mesh(name, points, faces, colors, [i%len(colors) for i in range(8)])
    normals(obj)
    return obj


def shell(name, at, wide, tall, sweep, mats, rim=None, cup=False):
    x, y, z = at

    def point(t, u):
        a = (2*u-1)*sweep
        scallop = .5+.5*math.cos(u*math.tau*8)
        r = .045+.955*t*(1+.04*scallop*t)
        height = (.12+tall*abs(math.sin(a))**1.25)*r + .08*r*r if cup else tall*math.cos(a)*r
        return (x + wide*math.sin(a)*r,
                y + (-.82*r if cup else .40*r*r) - (.19+.13*t)*scallop*r,
                z + height)

    obj = surface(name, point, 7, 48, mats[0])
    for mat in mats[1:]:
        obj.data.materials.append(mat)
    for p in obj.data.polygons:
        col = p.index % 48
        p.material_index = (col // 6 + (col % 6 in (0, 5))) % len(mats)
    solidify(obj, .12, flip=obj.data.polygons[22].normal.y > 0)
    if cup:
        obj.modifiers["Shell thickness"].use_even_offset = False
    if rim:
        tube(name+" rim", [point(1, i/48) for i in range(49)], .067, rim, 6)
    return obj


def coil(name, at, scale, mat, on_wall=False):
    x, y, z = at
    points, thickness = [], []
    for i in range(15):
        t = i/14
        a = t*math.tau*1.42
        r = scale*(.09+.91*t)
        u, v = r*math.cos(a), r*math.sin(a)
        points.append((x+u, y-.04*scale*t, z+v) if on_wall else (x+u, y+v, z+.04*scale*t))
        thickness.append(scale*(.060+.19*t))
    tube(name, points, thickness, mat, 5)


def circular(name, at, radius, depth, mat, axis=FORWARD, sides=18):
    return lathe(name, at, axis, [(0, radius), (depth, radius*.96)], mat, sides)


def window(at, wide, frame, glass):
    lathe("Beveled brass porthole", at, FORWARD,
          [(0, wide), (.09, wide), (.13, wide*.88), (.13, wide*.68),
           (.01, wide*.68), (0, wide*.72)], frame, 18, closed=True)
    circular("Recessed blue glass", at, wide*.72, .07, glass)


def wall_piers(y, rock_mat, band, inset=None):
    for side in SIDES:
        x = side*3.42
        cap("Broad pier footing", (x,y+.77,.17), (1.64,1.81,.34), band)
        cap("Setback footing course", (x,y+.76,.43), (1.42,1.53,.20), rock_mat)
        for i in range(4):
            cap("Jointed pier block", (x,y+.82,.76+.535*i),
                (1.13+(.12 if i%2 else 0),1.26,.51), rock_mat)
        cap("Weight-bearing capital", (x,y+.82,2.77), (1.47,1.50,.26), band)
        if inset:
            cap("Splayed architectural panel", (x,y+.135,1.71), (.57,.13,1.67), inset)


def reef(y, stone, seam, accent):
    pink = pigment("Salmon fan coral", "EA665D")
    blush = pigment("Coral lit ribs", "F58D83")
    cream = pigment("Reef ivory", "FFE2B8")
    teal = pigment("Cut reef limestone", "308980")
    ochre = pigment("Reef tube sponges", "F1AD46")
    wall_piers(y, stone, cream, teal)
    cap("Reef grotto wall", (0,y+1.53,1.64), (5.70,.57,3.28), teal)
    shell("Large pink fan", (-.89,y+.44,3.98), 2.58,2.15,1.24,(pink,blush,accent),cream)
    shell("Smaller pink fan", (-2.32,y+.21,3.60), 1.07,1.28,1.20,(blush,pink),cream)
    shell("Limestone shelf crest", (.95,y+.48,3.49), 1.58,.78,1.32,(cream,stone))
    arch = [(x,y+.27+.06*math.cos(i),3.29+.70*(1-(x/3.5)**2)) for i,x in
            enumerate(-3.5+j*7/14 for j in range(15))]
    for i,(a,b) in enumerate(zip(arch,arch[1:])):
        beam("Overlapping rounded reef arch blocks", a,b,.50,.70,cream if i%3 else stone,.07)
    for s in SIDES:
        coral_branch(s*3.43,y-.16,1.00,-s,pink,1.12)
        coral_branch(s*3.77,y-.19,.34,-s,blush,.70)
        for j in range(4):
            x = s*(3.25+j*.24)
            height, radius = .28+(j%3)*.14,.11+(j%2)*.036
            lathe("Open reef tube sponge",(x,y-.05+j*.13,.42),UP,
                  [(0,radius*.7),(height,radius),(height,radius*.65),(.06,radius*.38)],ochre,8)
        for i in range(3):
            height=1.30 + .55*i
            x=s*(3.46+.16*(i%2))
            lathe("Layered reef shelf",(x,y+.55,height),UP,
                  [(0,.25),(.10,.51-i*.055),(.16,.53-i*.055),(.21,.40-i*.045)],stone,9)
        coil("Pale reef shell",(s*3.90,y-.22,.48),.25,cream)


def kelp(y, stone, seam, accent):
    moss = pigment("Light moss stone", "849241")
    jade = pigment("Dark jade rock", "334F33")
    greens = [pigment("Folded kelp "+str(i), color) for i,color in
              enumerate(("859F33","ABC33D","4A852C","578D30"))]
    amber = pigment("Amber float", "F6AF30", emission=.20, coat=.25)
    wall_piers(y, stone, accent, jade)
    cap("Kelp cove back", (0,y+1.60,1.72), (5.72,.58,3.42), jade)
    tube("Amber arc around goal", [(-3.5+i*7/20,y+.53,2.81+1.17*math.sin(i*math.pi/20))
                                  for i in range(21)], .15, accent, 7)
    for s in SIDES:
        for i in range(4):
            rock("Mossy shoulder stone",(s*(3.33+.045*i),y+.76,.64+i*.48),
                 (.72,.72,.64),moss if i%2 else stone,i*.43)
        for i in range(4):
            h = (6.14,5.05,4.12,3.37)[i] - (1.14 if s>0 else 0)

            def leaf(t, u):
                w = (1.51-.13*i)*(.02+.98*math.sin(math.pi*t)**.67)*(1-.19*t)
                sweep = (4.25 if s < 0 else 2.11) - i*.25
                cx = s*(3.66-.18*i - sweep*t*t + .65*math.sin(t*math.tau+i)*t)
                return (cx + (u-.5)*w,
                        y+.69+i*.16+.32*math.sin(t*math.pi*1.4+i)*t-.23*math.sin(math.pi*u)*math.sin(math.pi*t),
                        .43+h*t)

            obj = surface("Wide curling ribbed kelp blade",leaf,13,4,greens[i])
            obj.data.materials.append(greens[(i+1)%4])
            for p in obj.data.polygons:
                p.material_index = 1 if p.index%4 == 1 else 0
            solidify(obj,.075,flip=obj.data.polygons[10].normal.y>0)
            spine=[leaf(k/12,.51) for k in range(2,12)]
            tube("Sculpted kelp midrib",[(x,depth-.037,z) for x,depth,z in spine],.028,greens[(i+2)%4],5)
        vine = [(s*(3.54-.25*i),y+.20+.038*i,.78+i*.56) for i in range(8)]
        tube("Amber frond stem",vine,.035,accent,5)
        for i,p in enumerate(vine[1:]):
            ball("Polished amber air bladder",(p[0]+s*(.12 if i%2 else -.12),p[1]-.06,p[2]),
                 (.23,.18,.36),amber,9,6)


def fleet(y, stone, seam, accent):
    woods = [pigment("Oak plank "+str(i), color) for i,color in
             enumerate(("885035","A5673B","75472F","B67A48","9A5E38"))]
    dark = pigment("Dark hull seam", "573531")
    glass = pigment("Stern porthole blue", "4B8CAF", coat=.22)
    lamp = pigment("Lantern amber glass", "FBC059", emission=.45)
    wall_piers(y, stone, accent, woods[0])
    for j in range(10):
        f = j/9
        w = 5.85+2.10*f
        height = .46+j*.43
        points = [(w*(i/8-.5),y+1.03+.58*(2*i/8-1)**2,
                   height + (.36+.46*f)*(1-(2*i/8-1)**2)) for i in range(9)]
        for i,(a,b) in enumerate(zip(points,points[1:])):
            beam("Stern strake with staggered plank joints",a,b,.40,.34,woods[(j+(i+j%3)//3)%5], 0)
    for s in SIDES:
        for i in range(3):
            x = s*(2.76+i*.40)
            rib = [(x-.31*s,y+.65,.28),(x,y+.48,1.36),(x+.19*s,y+.41,3.05),(x+.35*s,y+.37,4.97-.23*i)]
            for a,b in zip(rib,rib[1:]):
                beam("Overlapping curved stern rib",a,b,.24,.31,woods[(i+1)%5],.043)
            for k in range(4):
                circular("Brass hull rivet",(x+s*.09,y+.19,1.09+k*.59),.075,.061,accent,sides=8)
        x=s*3.22
        tube("Curved cast lantern bracket",
             [(x+s*.52,y+.68,4.33),(x+s*.43,y+.50,5.08),(x+s*.14,y+.25,5.49),(x,y+.07,5.22)],.10,woods[4],8)
        for z, dia in ((4.26,.29),(4.36,.40),(4.99,.40),(5.09,.24)):
            circular("Lantern cap",(x,y+.07,z),dia,.10,accent,UP,12)
        circular("Warm lantern pane",(x,y+.07,4.40),.28,.61,lamp,UP,8)["MeshGroup"] = "Glow"
        for k in range(6):
            a=k*math.tau/6
            pos=(x+.30*math.cos(a),y+.07+.30*math.sin(a))
            beam("Lantern cage upright",(*pos,4.38),(*pos,5.00),.055,.052,dark,.008)
    for level in (4.04,4.64):
        keel=[(i*.47,y+.88+.55*(i/8)**2,level+.78*(1-(i/8)**2)) for i in range(-8,9)]
        tube("Curved brass cap along the stern",keel,.077,accent,6)
        for i in range(-6,7,2):
            x,py,z=keel[i+8]
            circular("Gunwale stud",(x,py-.07,z+.13),.082,.071,accent,sides=8)
    for x,z,w in ((-1.11,4.03,.32),(0,4.13,.39),(1.11,4.03,.32)):
        window((x,y+.78,z),w,accent,glass)
    hub=Vector((.12,y+.58,5.61))
    circular("Wheel boss",hub,.27,.25,accent)
    points=[hub+Vector((.78*math.cos(i*math.tau/24),-.11,.78*math.sin(i*math.tau/24))) for i in range(25)]
    tube("Captain's wheel brass rim",points,.09,accent,7)
    for i in range(8):
        end=points[i*3]
        beam("Wheel spoke",hub,end,.10,.10,woods[4],.027)
        ball("Wheel hand grip",hub+(end-hub)*1.20,(.19,.16,.19),accent,10,6)


def city(y, stone, seam, accent):
    blue = pigment("Weathered blue masonry", "457A84")
    dark = pigment("Inlaid jade shadow", "225F57")
    ivory = pigment("City worn limestone edges", "F2D097")
    greens = [pigment("Overgrowth green "+str(i),c) for i,c in
              enumerate(("568446","78A849","9CB757"))]
    wall_piers(y, stone, ivory, dark)
    cap("Inset temple wall",(0,y+1.54,2.36),(5.63,.65,4.72),dark)
    for i in range(7):
        wide=7.65-.79*max(0,i-1)
        cap("Stepped temple roof course",(0,y+.87+i*.075,3.28+i*.38),
            (wide,1.53-i*.10,.365),blue if i in (0,2,4) else stone,.045)
    for i in range(9):
        cap("Carved teeth along the limestone cornice",((i-4)*.68,y+.11,4.63),
            (.30,.17,.19),ivory,.027)
    for s in SIDES:
        x=s*3.42
        for off in (-.35,.35):
            cap("Inlaid pilaster fillet",(x+off,y+.04,1.69),(.10,.09,1.88),ivory,.015)
        for off in (-.16,.16):
            cap("Muted jade fluting",(x+off,y+.029,1.68),(.07,.059,1.55),accent,.012)
        for split in (-.19,.19):
            tube("Trident wing relief",[(x+split,y-.023,2.45),(x+split,y-.023,2.13),(x,y-.023,1.99)],
                 .039,ivory,5)
        tube("Trident staff relief",[(x,y-.031,2.53),(x,y-.031,1.58)],.045,ivory,5)
        branch=[(x-s*i*.11,y+.08+.06*i,4.48-i*.16) for i in range(9)]
        tube("Temple vine",branch,.038,greens[0],5)
        for i,p in enumerate(branch):
            o=ball("Resting temple leaves",(p[0]+(-1)**i*.14,p[1]-.04,p[2]),(.34,.18,.12),greens[i%3],8,5)
            o.rotation_euler[2]=(-1)**i*.70
    for row in (3.67,4.36):
        cap("Recessed lintel band",(0,y+.22,row),(6.46,.17,.27),dark,.03)
        for i in range(9):
            x=-2.83+i*.67
            p=[(x+u,y+.119,row+z) for u,z in
               ((-.29,-.06),(-.29,.072),(.23,.072),(.23,-.063),(-.10,-.063),(-.10,.018),(.09,.018))]
            tube("Carved turquoise meander",p,.030,accent,4)
    jewel("Temple diamond bezel",(0,y+.025,4.81),.83,.84,.27,[ivory,stone])
    jewel("Temple diamond", (0,y-.229,4.81),.55,.60,.25,[accent,greens[2],dark])
    jade=pigment("Bright carved jade", "46E1AA",coat=.29)
    tube("Hanger under the upper temple seal",[(0,y+.031,4.55),(0,y+.031,4.27),(0,y+.031,4.13)],.042,ivory,6)
    jewel("Suspended temple jade", (0,y+.028,3.70),.26,.45,.12,[jade,accent,dark])


def jelly(x, y, z, s, colors):
    violet, pale, pink = colors
    def bell(t,u):
        angle=u*math.tau
        shape=math.sin(t*math.pi*.55)*(1+.054*math.cos(angle*8)*t*t)
        return (x+s*1.27*shape*math.cos(angle), y+s*.86*shape*math.sin(angle),
                z+s*(.94*math.cos(t*math.pi*.52)-.06*math.cos(angle*8)*t*t))
    obj=surface("Translucent moon jelly bell",bell,7,32,violet)
    for m in (pale,pink):
        obj.data.materials.append(m)
    for p in obj.data.polygons:
        p.material_index = (0 if p.index%8<3 else 1) if p.index<153 else 2
    normals(obj)
    solidify(obj,.055*s)
    tube("Scalloped lit mantle rim",[bell(1,t/40) for t in range(41)],.038*s,pale,6)
    for i in range(7):
        off=(i-3)*.31
        points=[(x+s*(off*(.90+.24*t)+.165*math.sin(t*8.+i)*t+.12*t),
                 y-s*(.30+.17*math.cos(i))+.06*s*math.cos(t*6+i),
                 z+s*(.03-t*(1.60+.25*math.cos(i)))) for t in (j/14 for j in range(15))]
        tube("Tapered jelly tendril",points,[s*(.050+.045*(1-j/14))* (1-.67*j/14)
                                           for j in range(15)],pink if i%2 else pale,6)


def canyon(y, stone, seam, accent):
    blues=[pigment("Canyon rock "+str(i),c) for i,c in
           enumerate(("3F54A0","5666B9","354681","273769"))]
    purples=[pigment("Moon jelly "+str(i),c,emission=.13+i*.08,coat=.20) for i,c in
             enumerate(("AB7DE8","F3C4F9","D791F7"))]
    wall_piers(y,blues[2],blues[1])
    cap("Layered canyon back",(0,y+1.63,2.56),(5.74,.61,5.12),blues[3])
    for s in SIDES:
        for i in range(5):
            h=3.79+(i%4)*.62
            x=s*(2.48+(i%3)*.47)
            z=h*.47
            rock("Fractured vertical canyon fin",(x,y+1.00+(i//3)*.55,z),
                 (.72,.54,z+.08),blues[i%4],i*.31)
            if i<3:
                jewel("Indigo crystal cap",(x,y+.89,z+h*.43),.26,.60,.23,[blues[1],accent,blues[2]])
        for i in range(3):
            x=s*(3.27+i*.21)
            base=.70+.32*i
            lathe("Anemone colony beneath the alcove",(x,y-.08+.12*i,base),UP,
                  [(0,.083),(.31,.125),(.36,.14),(.38,.095),(.21,.071)],purples[2],8)
        # Clear alcove arch frames the smaller creature.
        center=(s*3.26,y+.24,3.41)
        arch=[(center[0]+.59*math.cos(i*math.pi/8),center[1],
               center[2]+.59*math.sin(i*math.pi/8)) for i in range(9)]
        for a,b in zip(arch,arch[1:]):
            beam("Cut indigo alcove arch",a,b,.26,.26,blues[0],.025)
        for side in SIDES:
            cap("Alcove jamb",(center[0]+.59*side,center[1],3.07),(.26,.26,.74),blues[0])
        jelly_objects = set(bpy.data.objects)
        jelly(center[0],y+.15,3.48,.37,purples)
        for obj in set(bpy.data.objects)-jelly_objects:
            obj["MeshGroup"] = "JellyLeft" if s < 0 else "JellyRight"
    jelly_objects = set(bpy.data.objects)
    jelly(0,y+.70,5.71,1.38,purples)
    for obj in set(bpy.data.objects)-jelly_objects:
        obj["MeshGroup"] = "JellyCenter"


def vents(y, stone, seam, accent):
    stones=[pigment("Chimney basalt "+str(i),c) for i,c in
            enumerate(("434252","363746","555266","3D4057","49475E"))]
    dark=pigment("Basalt crevice", "242532")
    hot=pigment("Hot mineral glow", "EB702D", emission=.45)
    dim=pigment("Mineral stripe in the basalt shadow", "A85A3F")
    lip=pigment("Sulfur crystals", "FFC24A", emission=.23)
    cap("Solid basalt footing",(0,y+1.52,.15),(8.64,1.77,.30),dark)
    for index,(x,h,r,d) in enumerate(((-2.87,5.36,.87,1.35),(.13,7.23,1.12,1.66),(2.87,4.81,.87,1.42))):
        old_x=x
        for j in range(9):
            a,b=j*h/9,(j+1)*h/9
            size=r*(1.30-.38*j/8)
            x=old_x + .13*math.sin(j*.73+index)
            chimney = lathe("Layered hexagonal basalt chimney",(x,y+d,0),UP,
                  [(a-.04,size*.93),(a+.07,size),(b-.07,size*.89),(b,size*.83),
                   (b,size*.56),(b-.055,size*.53)],stones[(j+index)%5],8,closed=True,smooth=False)
            for v in chimney.data.vertices:
                v.co.y = y+d + (v.co.y-y-d)*.61
        mouth = circular("Amber vent mouth",(x,y+d,h-.11),r*.57,.04,hot,UP,12)
        mouth["MeshGroup"] = "Glow"
        lathe("Mineral encrusted lip",(x,y+d,h),UP,[(0,r*.66),(.06,r*.62),(.05,r*.53),(-.04,r*.52)],
              lip,12,closed=True)
        points=[(old_x+r*(.11+.17*math.sin(j*1.46+index)),y+d-r*(.78-.26*j/12),.44+(h-.48)*j/12)
                for j in range(13)]
        # Keep the orange vein set into the player's side of the stack.
        tube("Mineral seam behind the goal",points[:5],.047,dim,5)
        tube("Hot basalt fissure",points[4:],.07,hot,5)["MeshGroup"] = "Glow"
        for joint in (4,8):
            x,depth,z=points[joint]
            tube("Branching amber fault",[(x,depth-.014,z),(x+.12,depth-.025,z+.19),
                                         (x+.26,depth+.019,z+.26)],.034,hot,5)["MeshGroup"] = "Glow"
        for j in range(7):
            dx=(j%3-1)*.52
            w=.45+(j%3)*.16
            sh=1.09+((j*7+index)%5)*.24
            near_opening=abs(old_x+dx)-w<2.77
            pos=(old_x+dx,y+(1.45 if near_opening else .37)+(j//3)*.47,0)
            lathe("Clustered basalt flanking column",pos,UP,
                  [(0,w),(.09,w*1.04),(sh-.18,w*.86),(sh,w*.69)],stones[(j+index)%5],6,smooth=False)
            if j%2==0:
                for k in range(3):
                    rock("Warm mineral nodule",(pos[0]+(.14*k-.13),pos[1],sh+.07),(.20,.20,.16),lip,j+k)


def grotto(y, stone, seam, accent):
    gold=pigment("Pearl Grotto champagne gold", "E6B45A",metal=.23,coat=.23)
    ivory=pigment("Pearl Grotto cream glaze", "FFE7C5",coat=.30)
    mint=pigment("Grotto mint glass", "78CFBF",coat=.28)
    opal=[pigment("Scallop opal band "+str(i),c,coat=.32) for i,c in
          enumerate(("F5C3BA","F4D2B9","FADBCF","EBB6CE","DDE5DA","F1D1AC"))]
    wall_piers(y,stone,ivory,mint)
    cap("Grotto shell cradle podium",(0,y+1.14,3.16),(6.45,1.63,.48),stone)
    cap("Raised gold inlay",(0,y+1.08,3.35),(6.10,1.64,.11),gold)
    cap("Mint limestone back",(0,y+1.77,1.72),(5.85,.61,3.44),mint)
    shell("Monumental open scallop",(0,y+1.13,3.75),3.18,4.10,1.41,opal,gold)
    shell("Projecting lower scallop bowl",(0,y+.59,3.69),2.71,.89,1.48,opal,gold,cup=True)
    pearl=pigment("Light pink trophy pearl","FFE5D4",coat=.52)
    ball("Trophy pearl",(0,y+.49,4.62),(1.05,1.02,1.05),pearl,24,14)["MeshGroup"] = "Pearl"
    for s in SIDES:
        coil("Mounted nautilus medallion",(s*3.43,y+.081,1.32),.58,gold,True)
        cap("Pier enamel and gold band",(s*3.42,y+.106,2.35),(.83,.075,.11),gold,.025)
        for j in range(3):
            x=s*(3.05+j*.37)
            jewel("Scalloped inset on cream plinth",(x,y+.026,.72),.12,.16,.070,[mint,gold,ivory])
        for i in range(3):
            x=s*(2.86+i*.37)
            points=[(x+s*(.72*math.sin(t*math.pi*.62)+.30*t), y+.21+i*.25+.62*t,
                     2.49+t*(2.75-i*.40)) for t in (k/15 for k in range(16))]
            tube("Curved cream shell buttress",points,
                 [.23-.17*i/15 for i in range(16)],ivory,7)
            tube("Champagne inlay on shell rib",[(x,y-.115,z) for x,y,z in points],.061,gold,6)
        for i in range(3):
            jewel("Mint crystal outgrowth",(s*(3.51+.21*i),y+.71,1.83+i*.24),.22,.55,.18,[mint,ivory,stone])


def meander(x,y,z,mat):
    return tube("Etched rail scroll",[(x+dx,y+dy,z) for dx,dy in
                ((-.08,-.28),(.08,-.28),(.08,.27),(-.07,.27),(-.07,-.04),(.010,-.04),(.010,.09))],.020,mat,4)


def engraved_panel(index,s,y,length,stone,seam,accent,glass):
    wall_x=s*4.05
    axis=(s,0,0)
    if index==1:
        # Curving five-way fan reliefs in each recessed exterior panel.
        for offset in (-length*.25,length*.25):
            root=(wall_x,y+offset,.294)
            for i in (-2,-1,0,1,2):
                tube("Fluted coral relief",[root,(wall_x,y+offset+i*.075,.39),
                      (wall_x,y+offset+i*.12,.51-abs(i)*.035)],.028,glass,4)
    elif index==2:
        for d in (-1,1):
            for i in (-1,0,1):
                tip=(wall_x,y+d*.54+i*.12,.524)
                tube("Bronze kelp-leaf relief",[(wall_x,y+d*.45+i*.08,.32),
                      (wall_x,y+d*.65+i*.12,.438),tip],.034,glass,5)
        circular("Amber drop bezel",(wall_x,y,.42),.14,.033,accent,axis,10)
        circular("Amber drop lens",(s*4.075,y,.42),.105,.032,glass,axis,10)
    elif index==3:
        for d in (-1,1):
            circular("Porthole flange",(wall_x,y+d*length*.30,.436),.154,.039,accent,axis,12)
            circular("Blue porthole glass",(s*4.088,y+d*length*.30,.437),.111,.025,glass,axis,10)
        anchors=[(s*4.09,y+length*.60*(t-.5),.51-.22*math.sin(math.pi*t))
                 for t in (i/10 for i in range(11))]
        tube("Hawser strung between brass eyes",anchors,.050,pigment("Rail hemp rope","B88855"),6)
    elif index==4:
        for repeat in (-1,0,1):
            cy=y+repeat*length*.29
            tube("Carved square jade scroll",[(wall_x,cy+d,.40+h)
                 for d,h in ((-.23,-.09),(-.23,.10),(.19,.10),(.19,-.09),(-.074,-.09),(-.074,.020),(.072,.020))],
                 .026,glass,4)
    elif index in (5,7):
        for d in (-1,0,1):
            jewel("Beveled amethyst window" if index==5 else "Mint nacre pane",
                  (s*4.061,y+d*length*.28,.427),.054,.129,.19,[glass,accent,stone])
    else:
        tube("Recessed molten side seam",[(wall_x,y+length*d,.42+h)
             for d,h in ((-.47,-.03),(-.28,-.056),(-.07,.05),(.14,-.03),(.31,.052),(.47,.007))],
             .039,glass,5)


def rail_crown(index,s,y,stone,seam,accent,glass,terminal):
    x=s*3.76
    rise=.22 if terminal else 0
    cap("Carved post base",(x,y,.19),(.76,.67,.29),seam)
    cap("Recessed post socket",(x,y,.46+rise*.42),(.63,.53,.42+rise),stone)
    cap("Beveled post shoulder",(x,y,.676+rise),(.74,.61,.12),accent)
    cap("Tapered top course",(x,y,.759+rise),(.60,.50,.083),stone)
    z=.80+rise
    if index==1:
        spiral=[(x+.22*math.cos(i*math.tau/10)*(i/10),y+.22*math.sin(i*math.tau/10)*(i/10),z+.11*i/10)
                for i in range(11)]
        tube("Coral pink nautilus finial",spiral,[.035+.057*i/10 for i in range(11)],glass,5)
    elif index==2:
        jewel("Amber bead in leaf crown",(x,y,z+.13),.125,.19,.16,[glass,accent,stone])
        for d in SIDES:
            tube("Kelp clasp leaf",[(x,y,z),(x+d*.16,y+.11,z+.13),(x+d*.20,y+.21,z+.28)],
                 [.081,.074,.022],stone,5)
    elif index==3:
        circular("Brass hawser bollard",(x,y,z),.155,.145,accent,UP,10)
        for side in (-1,1):
            circular("Forged knot",(s*4.087,y+side*.13,z-.13),.077,.033,glass,(s,0,0),8)
    elif index==4:
        cap("Jade tablet in stone bezel",(x,y,z+.064),(.33,.31,.12),seam,.046)
        meander(x,y,z+.128,glass)
    elif index==5:
        for d in (-1,1):
            jewel("Purple crystal rail crown",(x+d*.115,y+d*.095,z+.16),.103,.21,.115,[glass,accent,seam])
    elif index==6:
        nodule=cap("Broken basalt cap",(x,y,z+.082),(.46,.35,.17),seam,.063)
        nodule.rotation_euler[2]=s*.18
        tube("Hot split in basalt cap",[(x-.13,y-.07,z+.165),(x+.043,y,z+.169),(x+.10,y+.09,z+.168)],.034,glass,5)
    else:
        jewel("Mint crystal inside gold rail crown",(x,y,z+.13),.134,.17,.165,[glass,stone,accent])
        for d in SIDES:
            tube("Gilded crown scallop",[(x+d*.19,y-.17,z),(x+d*.205,y,z+.10),
                                        (x+d*.19,y+.17,z)],.038,accent,6)


def rails(index,length,stone,seam,accent):
    start=-length*.5
    count=int((length-1.26)/4.3)
    distance=(length-1.26)/count
    color=("F79B91","FFBD4A","77B7E2","53DBAB","D38AFF","FF8433","7DF1CF")[index-1]
    glass=pigment("Colored rail enamel "+str(index),color)
    lamp=pigment("Rail illuminated core "+str(index),color,emission=.8)
    for s in SIDES:
        x=s*3.75
        cap("Full-width rail footing",(x,.015,.151),(.82,length-.07,.206),seam,.045)
        cap("Raised rail wall",(x,.02,.355),(.63,length-.095,.258),stone,.043)
        for j in range(count+1):
            y=start+.63+j*distance
            previous=set(bpy.data.objects)
            rail_crown(index,s,y,stone,seam,accent,glass,j in (0,count))
            for obj in set(bpy.data.objects)-previous:
                obj["MeshGroup"]="RailOrnaments"
            if j==count:
                continue
            p=y+distance*.5
            span=distance-.61
            cap("Inset shadow on outer face",(s*4.02,p,.415),(.06,span-.04,.255),seam,.027)
            cap("Lower rolled fascia",(s*4.057,p,.294),(.104,span,.065),accent,.018)
            cap("Beveled rail coping",(x,p,.548),(.68,span,.158),accent,.044)
            cap("Inset atop the coping",(x,p,.634),(.455,span-.11,.048),seam,.017)
            for d in (-1,1):
                cap("Inlaid coping edge",(x+d*.223,p,.655),(.039,span-.18,.039),stone,.009)
            previous=set(bpy.data.objects)
            engraved_panel(index,s,p,span,stone,seam,accent,glass)
            for d in (-1,1):
                lens_y=p+d*span*.31
                cap("Dark glazing rebate",(x,lens_y,.665),(.32,.44,.066),stone,.020)
                box("Visible colored glass tile",(x,lens_y,.709),(.23,.33,.043),glass,.012)
                box("Lit glass tile core",(x,lens_y,.736),(.154,.246,.027),lamp,.010)["MeshGroup"]="RailGlow"
            if index in (4,5,6,7):
                box("Luminous seam under coping",(s*4.107,p,.486),(.025,span-.33,.042),lamp,.009)["MeshGroup"]="RailGlow"
            for obj in set(bpy.data.objects)-previous:
                if "MeshGroup" not in obj:
                    obj["MeshGroup"]="RailOrnaments"
    y=start+.78
    cap("Flush framed entrance inlay",(0,y,.077),(5.54,1.46,.048),seam)
    cap("Themed start plate",(0,y,.102),(5.46,1.37,.038),stone)
    for x in (-2.69,2.69):
        cap("Brass start tile line",(x,y,.126),(.051,1.37,.022),accent,.007)
    kind=("Coral","Kelp","Anchor","Seal","Jelly","Fault","Pearl")[index-1]
    before=list(bpy.data.objects)
    badge(kind,y,glass if index in (4,5,6) else accent)
    for obj in set(bpy.data.objects)-set(before):
        obj.location.z+=.082


PALETTES = [
    ("E7C5A3","B36959","DE7D76"), ("6A7953","3E5137","BA923E"),
    ("9E6C45","5E433C","D3A054"), ("DCBB86","397780","86DAC2"),
    ("5467A5","333E7A","B586DC"), ("4B485B","30313D","A96548"),
    ("F3DFBF","418F8E","D8A85C"),
]


def srgb(n):
    return round(max(0,min(1, n*12.92 if n <= .0031308 else 1.055*n**(1/2.4)-.055))*255)


def pack_objects(objects):
    vertices, normal_ids, faces, colors = [], {}, [], {}
    bpy.context.view_layer.update()
    depsgraph=bpy.context.evaluated_depsgraph_get()
    for obj in objects:
        if obj.type!="MESH":
            continue
        for mod in obj.modifiers:
            if mod.type=="BEVEL":
                mod.segments=1
        evaluated=obj.evaluated_get(depsgraph)
        data=evaluated.to_mesh()
        data.calc_loop_triangles()
        transform=obj.matrix_world
        turn=transform.to_3x3().inverted_safe().transposed()
        offset=len(vertices)
        for v in data.vertices:
            p=transform@v.co
            vertices.append((p.x,p.z,p.y))
        for tri in data.loop_triangles:
            color=tuple(srgb(v) for v in data.materials[tri.material_index].diffuse_color[:3])
            cid=colors.setdefault(color,len(colors))
            ids=[]
            for loop in reversed(tri.loops):
                n=(turn@data.corner_normals[loop].vector).normalized()
                key=tuple(round(max(-1,min(1,v))*127) for v in (n.x,n.z,n.y))
                ids.append(normal_ids.setdefault(key,len(normal_ids)))
            indices=tuple(offset+v for v in reversed(tri.vertices))
            if len(set(indices))==3:
                faces.append((*indices,*ids,cid))
        evaluated.to_mesh_clear()
    assert 0<len(faces)<20000 and len(vertices)<65535 and len(colors)<256, (
        len(faces),len(vertices),len(colors))
    minimum=tuple(min(v[i] for v in vertices) for i in range(3))
    maximum=tuple(max(v[i] for v in vertices) for i in range(3))
    assert minimum[0] >= -4.96 and maximum[0] <= 4.96, (minimum,maximum)
    center=tuple(round((a+b)*.5,4) for a,b in zip(minimum,maximum))
    chunks=[struct.pack("<HHHH",len(vertices),len(normal_ids),len(colors),len(faces))]
    chunks.extend(struct.pack("<hhh",*(round((coord-center[i])*1000) for i,coord in enumerate(v))) for v in vertices)
    chunks.extend(struct.pack("<bbb",*n) for n in normal_ids)
    chunks.extend(struct.pack("<BBB",*c) for c in colors)
    chunks.extend(struct.pack("<HHHHHHB",*row) for row in faces)
    packed=subprocess.run(["node","-e","process.stdout.write(require('node:zlib').zstdCompressSync(require('node:fs').readFileSync(0)))"],
                          input=b"".join(chunks), capture_output=True, check=True).stdout
    return center,base64.b64encode(packed).decode("ascii"),len(faces),minimum,maximum


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene=bpy.context.scene
    scene.name="Ocean Depths — training lane sculptural details"
    DEST.mkdir(parents=True,exist_ok=True)
    entries=[]
    themes=(reef,kelp,fleet,city,canyon,vents,grotto)
    for index,(theme,length,palette) in enumerate(zip(themes,STRIP_LENGTHS,PALETTES),1):
        collection,pivot=assembly(scene, f"{index:02} · {theme.__name__.title()}",(0,0,0))
        colors=[pigment(f"{theme.__name__} finish {i}",c) for i,c in enumerate(palette)]
        theme(length*GOAL_DISTANCE_RATIO,*colors)
        sculpture=list(collection.objects)
        rails(index,length,*colors)
        groups={}
        for obj in collection.objects:
            if obj.type=="MESH":
                label=obj.get("MeshGroup","Sculpture" if obj in sculpture else "Railwork")
                groups.setdefault(label,[]).append(obj)
        for label,objects in groups.items():
            center,encoded,triangles,minimum,maximum=pack_objects(objects)
            (DEST/f"Lane{index}{label}.model.json").write_text(json.dumps({
                "className":"StringValue","properties":{"Value":encoded},
                "attributes":{"Center":{"Vector3":center}}},
                separators=(",",":"))+"\n",encoding="utf-8")
            entries.append((index,label,round(maximum[1],3),triangles))
            print(f"{index}: {theme.__name__} {label} | {triangles} triangles | {minimum} to {maximum}",flush=True)
        pivot.location.x=(index-1)*10.2
        pivot.location.y=(index-1)*1.2
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(__file__).resolve().parent.parent/"model"/"Ocean-Training-Reference-Details.blend"))
    print(entries,flush=True)


if __name__=="__main__":
    main()
