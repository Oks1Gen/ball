"""Seven World2 lane designs with the existing gameplay strip and goal dimensions."""
from math import cos, pi, sin

from mathutils import Vector

from geometry import (STUD_STEP, TAU, Z, assembly, ball, beam, box, empty, lathe,
                      material, mesh, normals, ribbon, rock, solidify, surface, tube)

LANES = (
    ("Coral Reef", "4DA99B", "429488", "DAAD78", "E68169", "EBD0A4"),
    ("Kelp Forest", "39795D", "32634F", "6C6B41", "DEA944", "BEA06B"),
    ("Sunken Fleet", "497BA7", "3A6086", "61677C", "AD794E", "C39569"),
    ("Lost City", "559379", "447D66", "D8B784", "3E7761", "F1D7AC"),
    ("Jellyfish Canyon", "557CD1", "4D65B4", "968BCC", "9876CB", "C5BFED"),
    ("Abyssal Vents", "433B61", "352D4A", "905136", "D97D41", "664E5C"),
    ("Pearl Grotto", "55B1AE", "409E9C", "C89854", "DDB66B", "F3E4D3"),
)
PITCH_WIDTH = 7.8
STRIP_LENGTHS = (20.4,22.8,25.2,27.6,30.0,32.4,34.8)
SPACING = 10.2
GOAL_WIDTH = 5.35275
GOAL_HEIGHT = 2.84308
GOAL_BOTTOM = .08484
GOAL_DISTANCE_RATIO = .460879


def path(name, points, thickness, mat, square=False):
    if square:
        for a,b in zip(points,points[1:]):
            beam(name,a,b,thickness,thickness,mat,corner(thickness))
    else:
        tube(name,points,thickness/2,mat,8)


def corner(width):
    return min(.026, width*.2)


def stripe(name, a, b, mat, thickness=.065):
    a,b=Vector(a),Vector(b)
    mid=(a+b)*.5
    obj=box(name,mid,(thickness,(b-a).length,.013), mat,0)
    d=b-a
    from math import atan2
    obj.rotation_euler.z=atan2(-d.x,d.y)
    return obj


def fan(name, origin, width, height, sweep, main, rim=None, cap_start=.025):
    origin=Vector(origin)
    def shell(t,u):
        t=cap_start+(1-cap_start)*t
        a=(2*u-1)*sweep
        flutes=(.5+.5*cos(u*TAU*8))
        r=t*(1+.055*flutes*t)
        return origin+Vector((width*sin(a)*r,-(.22*sin(t*pi*.92)+.13*flutes*t),
                              height*cos(a)*r))
    obj = surface(name,shell,15,64,main)
    # Outer surface faces the playing strip.
    mid=obj.data.polygons[len(obj.data.polygons)//2]
    solidify(obj,.15,flip=mid.normal.y>0)
    if rim is not None:
        tube(name+" · Rounded rim", [shell(1,i/64) for i in range(65)],
             .067,rim,8)
    return obj


def floor(x, y):
    return (x, y, .025)


def net_plane(name, origin, across, up, mat):
    origin, across, up=Vector(origin),Vector(across),Vector(up)
    w,h=across.length,up.length
    vertices,faces=[],[]
    # 45-degree woven strands clipped to the rectangle and merged as one mesh.
    for sign in (-1,1):
        lo,hi=(-w,h) if sign>0 else (0,h+w)
        row=lo+.06
        while row<hi:
            minimum=max(0,(0-row)/sign if sign>0 else (h-row)/sign)
            maximum=min(w,(h-row)/sign if sign>0 else (0-row)/sign)
            if maximum>minimum+.025:
                a=origin+across*(minimum/w)+up*((sign*minimum+row)/h)
                b=origin+across*(maximum/w)+up*((sign*maximum+row)/h)
                normal=across.cross(up).normalized()
                sideways=(b-a).normalized().cross(normal).normalized()*.011
                n=len(vertices)
                vertices.extend((a-sideways,a+sideways,b+sideways,b-sideways))
                faces.append((n,n+1,n+2,n+3))
            row+=.25
    mesh(name,vertices,faces,mat)


def football_goal(y, white, net):
    a=GOAL_WIDTH/2
    b=GOAL_BOTTOM
    h=GOAL_HEIGHT+b
    depth=.78
    for side in (-1,1):
        x=a*side
        box("Goal · white front upright",(x,y,(h+b)/2),(.18,.18,h-b+.12),white,.035)
        path("Goal · ground return",[(x,y,.06),(x,y+depth,.06)],.095,white,True)
        path("Goal · side support",[(x,y,h),(x,y+depth,.12)],.084,white,True)
        # Triangle side: shorten the upper point to the diagonal end.
        for i in range(1,12):
            v=i/12
            path("Net · side return strand",[(x,y,b+(h-b)*v),
                 (x,y+depth*(1-v),b+(h-b)*v)],.019,net)
            path("Net · side tension strand",[(x,y+depth*v,b),
                 (x,y+depth*v,b+(h-b)*(1-v))],.019,net)
    box("Goal · crossbar",(0,y,h),(GOAL_WIDTH+.19,.18,.18),white,.035)
    box("Goal · rear ground bar",(0,y+depth,.06),(GOAL_WIDTH+.12,.095,.095),white,.019)
    net_plane("Goal · white diamond net",(-a,y+depth,b),(GOAL_WIDTH,0,0),
              (0,-depth+.09,h-b-.055),net)
    anchor=empty("Anchor · Goal target",(0,y,(b+h)/2))
    anchor["GameNetWidth"] = GOAL_WIDTH
    anchor["GameNetHeight"] = GOAL_HEIGHT


def lane_base(idx, length, parts, studmaps):
    name, tint_a,tint_b, base, accent, pale=parts
    side = material(name+" · Side wall",base,.51)
    trim = material(name+" · Edge enamel",accent,.39, metal=.15)
    limestone = material(name+" · Plinth",pale,.52)
    badge = material(name+" · Start badge backing",base,.50)
    white = material("Shared · Chalk and goal enamel","F6F5EB",.43)
    net = material("Shared · White net cord","F1F3FE",.59)
    studbed = [studmaps.tint(f"{idx:02d} {name} Turf {key}",c)
               for key,c in zip(("A","B","Start"),(tint_a,tint_b,pale))]
    y0=-length/2
    gy=length*GOAL_DISTANCE_RATIO
    rear=max(length/2,gy+2.08)
    pedestal_depth=rear-y0
    box("Foundation · full footing", (0,(y0+rear)/2,-.332),
        (9.13,pedestal_depth,.36),side,.065)
    box("Foundation · inset band",(0,(y0+rear)/2,-.150),(9.17,pedestal_depth-.05,.12),trim,.029)
    box("Floor · continuous carrier",(0,(y0+rear)/2,-.09),(9.17,pedestal_depth-.03,.16),limestone,.042)
    # Match World2's 3.6-stud repeat. Eight square cells fit in 7.2 stud.
    # The remaining side and rear widths are smooth drainage trim.
    step=STUD_STEP
    rows=int((length+.00001)/step)
    phase = (-3.6,y0,-step)
    for side_i in (-1,1):
        x=3.75*side_i
        box("Low curb · raised base",(x,0,.107),(.26,length,.214),side,.019)
        box("Low curb · metal cap",(x,0,.225),(.23,length-.035,.081),trim,.018)
        box("Low curb · inboard trim",(x-side_i*.127,0,.03),(.055,length,.059),limestone,.009)
        for k in range(3,rows-1,4):
            box("Curb · recessed expansion band",(x,y0+k*step,.204),(.265,.072,.117),limestone,.009)
    for first in range(0,rows,3):
        count=min(3,rows-first)
        block_len=count*step
        mat=studbed[2] if first==0 else studbed[(first//3)%2]
        box("HD Studs · continuous field stripe" if first else "HD Studs · entry course",
            (0,y0+first*step+block_len/2,-.045),(7.2,block_len,.09),mat,0,phase)
        # The proper width and repeat belong to this surface, indexed left to right.
        assert abs(block_len/step-count)<1e-8
    remainder=length-rows*step
    if remainder>.00001:
        box("End drainage · smooth terminal trim",
            (0,length/2-remainder/2,-.045),(7.2,remainder,.09),side,0)
    entry_y=y0+1.20
    box("Start inlay · square frame",(0,entry_y,.014),(4.6,2.09,.028),trim,.012)
    box("Start inlay · walkable face",(0,entry_y,.028),(4.43,1.92,.026),badge,.012)
    white_y0=y0+2.72
    line_y1=gy-.43
    for s in (-1,1):
        stripe("Pitch · touchline",floor(3.24*s,white_y0),floor(3.24*s,line_y1),white)
        stripe("Pitch · goal-area side",floor(1.86*s,line_y1-2.0),floor(1.86*s,line_y1),white)
    for label,hh,lateral in (("Start line",white_y0,3.24),("End line",line_y1,3.24),
                              ("Goal box",line_y1-2.0,1.86)):
        stripe("Pitch · "+label,floor(-lateral,hh),floor(lateral,hh),white)
    lathe("Pitch · mark",(0,line_y1-2.72,0),Z,[(.018,.135),(.025,.135)],white,18)
    football_goal(gy,white,net)
    for sign in (-1,1):
        at=(sign*3.18,entry_y,.24)
        box("Entry · corner pier",at,(.65,.72,.48),limestone,.036)
        box("Entry · theme cap",(at[0],at[1],.487),(.72,.75,.11),trim,.02)
        box("Entry · enamel insert",(at[0],at[1]-.365,.23),(.43,.029,.15),side,.011)
    return gy,entry_y,side,trim,limestone


def badge(kind,y,accent):
    z=.054
    def line(points,width=.07):
        path("Starting tile · "+kind,[(x,y+j,z) for x,j in points],width,accent)
    def arc(x,yy,rx,ry,steps=32):
        line([(x+rx*cos(i*TAU/steps),yy+ry*sin(i*TAU/steps)) for i in range(steps+1)])
    if kind=="Coral":
        for k in range(-4,5):
            x=k*.26
            line([(0,-.54),(x*.59,-.05),(x,.60-abs(k)*.045)],.115)
    elif kind=="Kelp":
        for k in range(-1,2):
            x=k*.41
            line([(x-.25,-.62),(x+.10,-.37),(x+.23,-.13),(x+.13,.09),
                  (x-.05,.22),(x+.09,.43),(x+.35,.60)],.125)
    elif kind=="Anchor":
        arc(0,.54,.135,.118)
        line([(0,.42),(0,-.57)],.15)
        line([(-.40,.19),(.4,.19)],.12)
        line([(-.86,-.18),(-.70,-.42),(-.38,-.59),(0,-.62),(.38,-.59),(.70,-.42),(.86,-.18)],.15)
        line([(-.87,-.18),(-.67,-.28)],.13)
        line([(.87,-.18),(.67,-.28)],.13)
    elif kind=="Seal":
        for w,h in ((1.17,.67),(.68,.41),(.21,.15)):
            line([(-w,-h),(w,-h),(w,h),(-w,h),(-w,-h)],.105)
    elif kind=="Jelly":
        line([(-.82,-.04)]+[(.82*cos(a),.64*sin(a)) for a in
             (pi-k*pi/15 for k in range(16))]+[(.82,-.04),(-.82,-.04)],.10)
        for k in (-1,0,1):
            x=k*.34
            line([(x,-.06),(x+.09,-.26),(x-.10,-.45),(x+.04,-.62)],.092)
    elif kind=="Fault":
        for k in (-1,1):
            line([(k*.36,-.66),(k*.55,-.26),(k*.01,.03),(k*.38,.31),(k*.27,.66)],.16)
    elif kind=="Pearl":
        lathe("Starting tile · gold medallion",(0,y,0),Z,
              [(.044,.73),(.085,.70),(.092,.66),(.078,.60),(.043,.60)],accent,48,closed=True)
        lathe("Starting tile · pink pearl inlay",(0,y,0),Z,[(.043,.60),(.071,.60),(.079,.55)],
              material("Grotto · Pale pink enamel","EDAAC7",.37,coat=.27),42)


def plinth(name,x,y,mat,trim,w=1.3,depth=1.25):
    box(name+" · broad footing",(x,y,.12),(w,depth,.24),trim,.042)
    box(name+" · block",(x,y,.36),(w*.91,depth*.92,.34),mat,.035)
    box(name+" · cap",(x,y,.568),(w,depth,.14),mat,.033)
    return .63


def coral_branch(x,y,z,sign,mat,scale=1):
    def pts(data):
        return [(x+sign*i*scale,y+d*scale,z+h*scale) for i,d,h in data]
    branches=(
        ((0,0,0),(.06,.10,.64),(.22,.12,1.23),(.27,.19,1.75),(.40,.26,2.28)),
        ((.08,.1,.70),(-.33,.23,1.03),(-.42,.18,1.36),(-.71,.10,1.74)),
        ((.17,.12,1.09),(.61,.11,1.40),(.76,.18,1.83)),
        ((.27,.18,1.61),(.01,.02,1.91),(-.03,.07,2.22)),
        ((.60,.10,1.39),(.94,.03,1.54),(1.02,.04,1.77)),
    )
    for j,p in enumerate(branches):
        radius=(.226-.020*j)*scale
        tube("Reef · branching coral",pts(p),[radius*(1-.56*k/(len(p)-1)) for k in range(len(p))],
             mat,8,False)


def reef(y,entry,side,trim,pale):
    pink=material("Reef · Coral branching","EA816B",.47)
    lighter=material("Reef · Peach tips","F29D82",.47)
    teal=material("Reef · Carved turquoise","498F86",.50)
    for s in (-1,1):
        z=plinth("Reef · Sandstone base",s*3.46,y+.68,pale,trim,1.54,1.36)
        coral_branch(s*3.26,y+.47,z,s,pink,1.13)
        coral_branch(s*3.69,y+.79,z,s,lighter,.56)
        path("Reef · sculpted pier wave",[(s*3.46-.51,y-.008,.35),(s*3.46-.24,y-.014,.39),
             (s*3.46,y-.014,.29),(s*3.46+.24,y-.014,.30),(s*3.46+.51,y-.008,.37)],.10,teal)
    box("Reef · crest support",(0,y+1.22,1.68),(5.50,.43,3.36),side,.13)
    fan("Reef · fan coral crest",(0,y+1.02,2.73),2.65,1.70,1.36,pale,trim)
    fan("Reef · turquoise inlay",(0,y+.894,2.94),2.30,1.24,1.32,teal)
    badge("Coral",entry,trim)


def kelp_blade(name,x,y,z,sign,h,w,mat,phase=0):
    def fn(t,u):
        cx=sign*(.72*t+.31*sin(t*TAU+phase)*sin(pi*t))
        half=(.08+.92*sin(pi*t)**.68)*(1-.37*t)*w
        return (x+cx+(u-.5)*half,y+.18*sin(t*TAU+phase)+.17*sin(pi*u)*sin(pi*t),
                z+h*t+.12*cos(pi*u)*sin(pi*t))
    obj=surface(name,fn,21,6,mat)
    solidify(obj,.095,flip=obj.data.polygons[len(obj.data.polygons)//2].normal.y>0)


def kelp(y,entry,side,trim,pale):
    gold=material("Kelp · Amber ribbon","E7AE46",.40,metal=.12)
    lime=material("Kelp · Lemon-olive ribbon","BAA248",.43)
    bottle=material("Kelp · Dark jade crest","356651",.48)
    for s in (-1,1):
        z=plinth("Kelp · Seaweed foot",s*3.41,y+.67,side,trim,1.63,1.39)
        kelp_blade("Kelp · Rising ribbon",s*3.28,y+.40,z,s,3.92,.74,gold)
        kelp_blade("Kelp · Swaying ribbon",s*3.56,y+.58,z,s,3.00,.68,lime,1.8)
        kelp_blade("Kelp · Small outer ribbon",s*3.84,y+.81,z,s,2.07,.57,gold,2.9)
        kelp_blade("Kelp · Entry bud",s*3.20,entry,.53,s,.70,.32,gold)
    box("Kelp · Dark jade backing",(0,y+1.24,1.71),(5.49,.45,3.42),bottle,.14)
    pts=[(-2.72+i*5.44/32,y+1.02,3.26+.68*sin(pi*i/32)) for i in range(33)]
    tube("Kelp · sweeping gold crest",pts,[.13+.10*sin(pi*i/32) for i in range(33)],gold,11)
    badge("Kelp",entry,gold)


def fleet(y,entry,side,trim,pale):
    plank = [material("Fleet · Oak "+str(i),c,.60) for i,c in
             enumerate(("936341","B98659","73523F","AA744E"))]
    brass=material("Fleet · Brass","D8A64D",.37,metal=.46)
    glass=material("Fleet · Porthole blue","365C7B",.23,metal=.23,coat=.33)
    stone=material("Fleet · Slate rocks","666979",.65)
    for s in (-1,1):
        z=plinth("Fleet · Oak foot",s*3.51,y+.77,side,trim,1.33,1.46)
        for j in range(5):
            x=s*3.86
            span=1.27+j*.26
            end=(s*(3.86-span),y+1.10,.95+j*.63)
            start=(x,y+.72,.58+j*.61)
            beam("Fleet · Salvaged oak plank",start,end,.35,.33,plank[j%4],.035)
        for j in range(3):
            x=s*(3.03+j*.50)
            height=3.50+j*.33+(.36 if s<0 else 0)
            points=[(x-s*.24,y+.99,.18),(x,y+.94,1.25),
                    (x-s*.18,y+.88,2.25),(x-s*.57,y+.83,height)]
            for a,b in zip(points,points[1:]):
                beam("Fleet · Curved hull rib",a,b,.24,.41,plank[(j+1)%4],.034)
        rock("Fleet · Ballast boulder",(s*3.84,y+.13,.25),(.53,.44,.36),stone,s*.38)
        rock("Fleet · Small ballast",(s*3.35,y+.20,.17),(.33,.37,.21),stone,s*.79)
        for level in (.67,.76,.85):
            lathe("Fleet · Wrapped rope",(s*3.17,entry,0),Z,
                  [(level-.035,.30),(level,.333),(level+.035,.30)],
                  pale,14,closed=True)
    ship_y=y+.717
    port_at=(-3.42,ship_y,2.28)
    axis=(0,-1,0)
    lathe("Fleet · Brass porthole flange",port_at,axis,
          [(0,.56),(.13,.56),(.17,.49),(.16,.405),(.04,.405),(.04,.52)],brass,32,closed=True)
    lathe("Fleet · Recessed blue glass",port_at,axis,[(.03,.415),(.095,.409)],glass,32)
    for j in range(8):
        a=j*TAU/8
        ball("Fleet · Porthole rivet",(port_at[0]+.499*cos(a),ship_y-.158,2.28+.499*sin(a)),
             (.036,.030,.036),brass,12,7)
    # Three salvaged cross-spans read as ribs over the opening, behind the net.
    bridge=[(-3.47,y+1.46,3.48),(-2.25,y+1.52,4.25),(-.62,y+1.55,4.78),(.18,y+1.54,4.92)]
    for a,b in zip(bridge,bridge[1:]):
        beam("Fleet · Broken high hull brace",a,b,.27,.44,plank[0],.038)
    badge("Anchor",entry,brass)


def lost_city(y,entry,side,trim,pale):
    dark=material("City · Jade shadow","2E544B",.42)
    ivory=material("City · Porcelain symbol","F8DC9C",.44)
    front=y+.65
    for s in (-1,1):
        plinth("City · Architectural footing",s*3.41,front,pale,side,1.72,1.56)
        for j in range(4):
            z=.65+j*.72
            box("City · Limestone column course",(s*3.40,front,z+.345),
                (1.16-(.10 if j%2 else 0),1.10,.69),pale,.036)
        box("City · Recessed jade pier panel",(s*3.40,front-.568,2.1),(.53,.07,2.05),dark,.038)
        box("City · Fine jade stripe",(s*3.40,front-.613,2.1),(.19,.022,1.80),trim,.011)
        box("City · Stepped capital",(s*3.40,front,3.57),(1.58,1.25,.36),side,.032)
    for j in range(3):
        box("City · Stepped limestone lintel",(0,front,3.85+j*.36),
            (8.13-j*.48,1.21-j*.11,.34),pale,.031)
    for j,x in enumerate((-1.52,0,1.52)):
        box("City · Glazed jade glyph plaque",(x,front-.631,4.18),(1.13,.082,.75),dark,.04)
        points=(
            ((-.32,-.22),(.28,-.22),(.28,.22),(-.22,.22),(-.22,-.03),(.064,-.03),(.064,.05)),
            ((-.30,.21),(-.30,-.04),(.30,-.04),(.30,.21)),
            ((-.33,-.15),(-.12,-.004),(.09,-.14),(.30,-.025)),
        )[j]
        path("City · Carved lintel symbol",[(x+u,front-.682,4.18+v) for u,v in points],.086,ivory)
    path("City · Carved extra marks",[(-.01,front-.682,4.41),(-.01,front-.682,3.94)],.086,ivory)
    path("City · Carved extra marks",[(1.19,front-.682,4.22),(1.40,front-.682,4.34),
        (1.61,front-.682,4.26),(1.82,front-.682,4.36)],.086,ivory)
    badge("Seal",entry,ivory)


def jelly_lamp(x,y,z,scale):
    purple=material("Canyon · Purple glass","AC75DE",.25,metal=.11,coat=.38)
    light=material("Canyon · Lilac diffuser","D89BF4",.32,emission=.23,coat=.30)
    rim=material("Canyon · Lavender frame","7756A2",.34,metal=.25)
    sizes=((-.13,.76),(0,.81),(.14,.83),(.36,.77),(.54,.62),(.65,.37),(.68,.16))
    lathe("Canyon · Jelly dome",(x,y,z),Z,[(a*scale,b*scale) for a,b in sizes],purple,32)
    lathe("Canyon · Lit mantle rim",(x,y,z),Z,[(-.13*scale,.76*scale),
          (-.10*scale,.825*scale),(.025*scale,.82*scale),(.045*scale,.77*scale)],
          light,32,closed=True)
    lathe("Canyon · Top lamp cap",(x,y,z),Z,[(.65*scale,.20*scale),
          (.71*scale,.20*scale),(.73*scale,.145*scale)],rim,20)
    for i in range(5):
        a=i*TAU/5
        root=Vector((x+cos(a)*.48*scale,y+sin(a)*.48*scale,z-.11*scale))
        pts=[root+Vector((.10*sin(k*.55+i)*scale,.09*cos(k*.52)*scale,-.112*k*scale))
             for k in range(11)]
        tube("Canyon · Sculpted diffuser tendril",pts,[.064*scale*(1-k*.065)
             for k in range(11)],light,8)


def canyon(y,entry,side,trim,pale):
    rock_colors=[material("Canyon · Cleft blue "+str(i),c,.53) for i,c in
                 enumerate(("5074BC","5266A1","375497","6889CA"))]
    tube_material=material("Canyon · Amethyst sea sponge","AE87DF",.45)
    dark=material("Canyon · Sponge cavity","58447C",.49)
    for s in (-1,1):
        plinth("Canyon · Blue limestone base",s*3.53,y+.86,rock_colors[2],side,1.61,1.55)
        for j in range(4):
            x=s*(3.18+.20*j)
            z=1.25+.38*j
            rock("Canyon · Faceted limestone",(x,y+.88+j*.085,z),
                 (.84-.075*j,.66,z+.36),rock_colors[j],s*(.13+.29*j))
        for x,dy,h,rad in ((3.03,-.18,1.02,.20),(3.42,.12,1.33,.23),
                            (3.85,.11,.82,.23)):
            a=(s*x,entry+dy,.53)
            h=h*.65
            lathe("Canyon · Tube sponge",a,Z,[(0,rad*.59),(h*.8,rad),(h,rad),
                  (h,rad*.69),(h*.71,rad*.60),(h*.62,rad*.59)],tube_material,14,closed=True)
            lathe("Canyon · Tube sponge interior",a,Z,[(h*.68,rad*.60),(h*.70,rad*.60)],dark,14)
        jelly_lamp(s*3.39,y+.21,3.28,.67)
    box("Canyon · Rear central cleft",(0,y+1.50,1.70),(5.99,.60,3.4),rock_colors[2],.14)
    for x in (-1.48,0,1.48):
        rock("Canyon · High broken rock",(x,y+1.56,3.15),(.94,.34,.89),
             rock_colors[1],x*.36)
    jelly_lamp(0,y+.76,4.90,.95)
    badge("Jelly",entry,pale)


def vents(y,entry,side,trim,pale):
    basalt=material("Vents · Dark basalt","373146",.62)
    deep=material("Vents · Volcanic charcoal","2B2938",.59)
    collar=material("Vents · Oxide red collar","973D33",.54)
    lava=material("Vents · Ceramic amber aperture","F68C2D",.38,emission=.33)
    hot=material("Vents · Gold inside the aperture","FFC94B",.31,emission=.57)
    for i,(x,dy,h,r) in enumerate(((-3.16,1.39,3.45,.87),(0,1.47,5.07,1.03),
                                    (3.13,1.44,3.88,.92)),1):
        at=(x,y+dy,0)
        def chimney_part(name,profile,mat,segments=8,closed=True):
            o=lathe(name,at,Z,profile,mat,segments,closed=closed,smooth=False)
            for v in o.data.vertices:
                v.co.y=at[1]+(v.co.y-at[1])*.428
        chimney_part("Vents · Faceted basalt chimney",
                     [(0,r*1.38),(.45,r*1.27),(h*.40,r*1.05),(h*.67,r*.78),
                      (h*.85,r*.69),(h,r*.69),(h,r*.49),(h-.32,r*.45),
                      (h-.38,r*.47),(h-.40,r*.64)],basalt)
        chimney_part("Vents · Red copper collar",
                     [(h-.62,r*.77),(h-.57,r*.83),(h-.22,r*.74),(h-.18,r*.69),
                      (h-.32,r*.64),(h-.58,r*.65)],collar)
        chimney_part("Vents · Recessed warm lip",
                     [(h-.075,r*.51),(h-.073,r*.48),(h-.27,r*.46),(h-.31,r*.49)],lava)
        chimney_part("Vents · Warm base inside throat",
                     [(h-.32,r*.46),(h-.31,r*.46)],hot,16,False)
        source=empty(f"VFX_Vent_Smoke_{i:02d}",(x,y+dy,h-.035),.26)
        source["RobloxParticleDirection"]="Up"
        source["IntendedEffect"]="Hydrothermal plume"
        source["MouthRadiusX"]=round(r*.48,3)
        source["MouthRadiusY"]=round(r*.48*.428,3)
        if i!=2:
            x0=x+(.14 if i==1 else -.14)
            path("Vents · Mineral fault",[(x0,y+dy-r*.526,.58),
                 (x0-.09,y+dy-r*.488,1.07),(x0+.16,y+dy-r*.441,1.35),
                 (x0+.01,y+dy-r*.394,1.78),(x0+.07,y+dy-r*.364,2.19)],.107,lava)
    for s in (-1,1):
        rock("Vents · Basalt talus",(s*3.91,y+.01,.34),(.53,.58,.45),deep,s*.35)
        rock("Vents · Entry basalt",(s*3.19,entry,.68),(.34,.38,.26),basalt,s*.64)
    badge("Fault",entry,lava)


def grotto(y,entry,side,trim,pale):
    gold=material("Grotto · Warm antique gold","D9A344",.35,metal=.43)
    petal=material("Grotto · Opalescent ivory","F4D6CC",.32,metal=.09,coat=.31)
    blush=material("Grotto · Shell interior","F0BBBD",.37,coat=.24)
    mint=material("Grotto · Carved mint limestone","71B9AA",.49)
    pearl=material("Grotto · Rose pearl","FBC9D9",.24,metal=.13,coat=.41)
    box("Grotto · Back support",(0,y+1.39,1.76),(5.60,.82,3.52),pale,.14)
    box("Grotto · Trophy balcony",(0,y+1.16,3.12),(5.40,1.48,.31),trim,.087)
    fan("Grotto · Giant fluted scallop",(0,y+1.17,3.30),2.67,3.06,1.44,petal,gold)
    fan("Grotto · Soft pink inner shell",(0,y+1.10,3.38),2.37,2.72,1.43,blush)
    ball("Grotto · Trophy pearl",(0,y+.92,4.11),(.891,.751,.895),pearl,42,24)
    pts=[(-1.30+i*2.60/32,y+.62-.40*sin(i*pi/32),3.37+.31*abs(2*i/32-1))
         for i in range(33)]
    tube("Grotto · Gold cradle lip",pts,.112,gold,10)
    for s in (-1,1):
        z=plinth("Grotto · Mint limestone foot",s*3.48,y+.79,mint,trim,1.67,1.36)
        for j in range(3):
            x=s*(3.02+.38*j)
            h=2.54-.50*j
            pts=[(x+s*(.94*t-1.12*t*t+.34*t**3),y+.37+j*.186,z+h*t)
                 for t in (k/19 for k in range(20))]
            tube("Grotto · Swept shell frond",pts,[.205*(1-.74*k/19) for k in range(20)],petal,10)
        fan("Grotto · Entry fan shell",(s*3.18,entry,.52),.405,.75,1.22,petal,gold)
    badge("Pearl",entry,gold)


def build(scene, studmaps):
    themes=(reef,kelp,fleet,lost_city,canyon,vents,grotto)
    for i,(theme,length,parts) in enumerate(zip(themes,STRIP_LENGTHS,LANES)):
        name=f"{i+1:02d} {parts[0]}"
        collection, root=assembly(scene,name,((i-3)*SPACING,length/2,0))
        root["PitchLength"]=length
        root["PitchWidth"]=PITCH_WIDTH
        root["LaneSpacing"]=SPACING
        root["StartIsNegativeY"]=True
        root["Theme"]=parts[0]
        g,entry,side,trim,pale=lane_base(i+1,length,parts,studmaps)
        theme(g,entry,side,trim,pale)
        for obj in collection.objects:
            if obj.type=="MESH" and "Shell thickness" not in obj.modifiers and not obj.name.startswith("Goal · white diamond net"):
                normals(obj)
        print(f"{name} | {len(collection.objects)-1} lane parts",flush=True)
