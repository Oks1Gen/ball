"""Blender background build: editable glazed figures, per-vertex textures and BALL mesh payloads."""
from pathlib import Path
import math
from math import sin, cos, pi, tau
import sys
import bpy
import bmesh
from mathutils import Vector as V, Euler

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "PremiumOffers"))
from pack_models import pack

G, A = "Glow", "Aura"
gold = "A84A0A FF9D06 FFE666 FFF6AB E68109"
ice = "5941ED 25CBFF D9C9FF FF6AC8 FFEABD"
fire = "FF6000 FFC400 FFFDA1 FFA600"
violet = "4A299B 9163FF EFB8FF"
ink = "22122F"
sides = (-1, 1)


def rgb(code):
    return tuple(bytes.fromhex(code)) if isinstance(code, str) else code


def paint(palette, t):
    if ' ' not in palette:
        return rgb(palette)
    colors = palette.split()
    f = min(.99999, max(0, t)) * (len(colors)-1)
    i = int(f)
    return tuple(round(a+(b-a)*(f-i)) for a,b in zip(rgb(colors[i]),rgb(colors[i+1])))


def surface(label, verts, faces, colors, layer="Body", smooth=True):
    data = bpy.data.meshes.new(label)
    data.from_pydata(verts, [], faces)
    bm = bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(data)
    bm.free()
    data.update()
    data.polygons.foreach_set('use_smooth', [smooth]*len(data.polygons))
    attr = data.color_attributes.new(name="Glaze", type="BYTE_COLOR", domain="POINT")
    for e, c in zip(attr.data, colors):
        e.color_srgb = (*(x/255 for x in rgb(c)),1)
    obj = bpy.data.objects.new(label, data)
    groups[layer].append(obj)
    bpy.context.scene.collection.objects.link(obj)
    data.materials.append(mats[layer])
    obj.parent = root


def skin(label, rows, colors, layer="Body", smooth=True):
    n = len(rows[0])
    faces = [tuple(reversed(range(n))),tuple(range((len(rows)-1)*n,len(rows)*n))]
    for j in range(len(rows)-1):
        for i in range(n):
            a,b = j*n+i, j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    surface(label, sum(rows,[]), faces, colors, layer, smooth)


def ball(center, size, palette, layer="Body", tilt=0, n=12, label="Bead"):
    rows, colors = [], []
    rot = Euler((0,tilt,0)).to_matrix()
    rings = 9 if n>=16 else 6
    for j in range(rings+1):
        a = (j/rings-.5)*3.02
        row = []
        for i in range(n):
            b = i*tau/n
            p = V((size[0]*cos(a)*cos(b),size[1]*cos(a)*sin(b),size[2]*sin(a)))
            row.append(V(center)+rot@p)
            colors.append(paint(palette,.5+.48*sin(a)+.11*cos(b)))
        rows.append(row)
    skin(label,rows,colors,layer)


def box(center, half, bevel, palette, label="Porcelain"):
    vertices, faces, colors, indices = [], [], [], {}
    for axis in range(3):
        for s in sides:
            grid=[]
            us, vs = (axis+1)%3, (axis+2)%3
            def coords(i):
                w=half[i]
                return [-w,-w+bevel*.46,-w+bevel,-w*.44,0,w*.44,w-bevel,w-bevel*.46,w]
            for u in coords(us):
                row=[]
                for v in coords(vs):
                    p = [0]*3
                    p[axis],p[us],p[vs] = s*half[axis],u,v
                    key = tuple(p)
                    if key not in indices:
                        indices[key]=len(vertices)
                        q = V([max(-w+bevel,min(w-bevel,x)) for x,w in zip(p,half)])
                        x,y,z = q + (V(p)-q).normalized()*bevel
                        vertices.append(V(center)+V((x,y,z)))
                        colors.append(paint(palette,.5+.42*z/half[2]+.095*sin(4*x-3*y+4*z)))
                    row.append(indices[key])
                grid.append(row)
            for i in range(8):
                for j in range(8):
                    faces.append((grid[i][j],grid[i+1][j],grid[i+1][j+1],grid[i][j+1]))
    surface(label,vertices,faces,colors)


def sweep(path, radii, palette, layer="Body", n=8, depth=1, label="Inlay", sharp=False):
    points=list(map(V,path))
    rows,colors=[],[]
    up=V((0,1,0))
    for j,p in enumerate(points):
        tangent=(points[min(j+1,len(points)-1)]-points[max(0,j-1)]).normalized()
        if abs(tangent.dot(up))>.98:
            up=V((1,0,0)) if abs(tangent.x)<.9 else V((0,0,1))
        side=tangent.cross(up).normalized()
        up=side.cross(tangent)
        r=radii[j] if isinstance(radii,list) else radii
        row=[]
        for i in range(n):
            a=tau*i/n
            row.append(p+(side*cos(a)+up*sin(a)*depth)*r)
            colors.append(paint(palette,j/(len(points)-1)+.09*cos(a)))
        rows.append(row)
    skin(label,rows,colors,layer,not sharp)


def ribbon(a,b,c,r,palette,layer="Body",depth=.45,n=8,sharp=False):
    path=[]; widths=[]
    for j in range(10):
        t=j/9
        path.append(V(a)*(1-t)**2+V(b)*2*t*(1-t)+V(c)*t*t)
        widths.append(max(.007,r*(sin(pi*t)**.65)))
    sweep(path,widths,palette,layer,n,depth,"Tapered plume",sharp)


def gem(x,y,z,w,h,palette=gold,layer="Body"):
    sweep([(x,y,z-h),(x,y,z+.13*h),(x,y,z+h)],[.006,w,.006],palette,layer,4,.63,"Cut jewel",True)


def mask(palette,point=False):
    half=[(0,1.30),(.18,1.47),(.39,1.54),(.56,1.52),(.70,1.41),(.76,1.26),(.76,.71),(.71,.55),(.6,.47),(.39,.46),(0,.22 if point else .46)]
    outline=half+[(-x,z) for x,z in half[-2:0:-1]]
    rows=[];colors=[]
    for scale,y in [(1,-.882),(1,-.916),(.96,-.945),(.83,-.949)]:
        rows.append([(x*scale,y,1+(z-1)*scale) for x,z in outline])
        colors.extend([paint(palette, (z-.2)/1.4) for x,z in outline])
    skin("Heart bib",rows,colors,"Body",False)


def eyes(iris, x=.415, z=1.04, y=-.962, rim="331637"):
    for s in sides:
        ball((s*x,y,z),(.277,.059,.298),rim,n=20,label="Lash")
        ball((s*x,y-.026,z),(.256,.071,.277),iris,n=20,label="Iris gradient")
        ball((s*x,y-.064,z+.043),(.225,.064,.21),"220E34 0C071A 160E2A",n=20,label="Pupil")
        ball((s*x-.074,y-.129,z+.122),(.065,.023,.066),"FFFFFF","Body",n=10,label="Softbox")
        ball((s*x+.092,y-.126,z+.027),(.032,.016,.034),"FFFFFF",n=8)


def face(body, iris, bib=None, feet=None, smile=True, pointed=False):
    box((0,0,1.05),(.9,.9,.9),.145,body)
    if bib: mask(bib,pointed)
    if iris: eyes(iris,y=-.962 if bib else -.916)
    if feet:
        for x in sides:
            for y in sides:
                ball((x*.55,y*.54,.17),(.178,.206,.17),feet,label="Paw")
    if smile:
        y=-.974 if bib else -.981
        for s in sides:
            sweep([(0,y,.865),(s*.047,y,.827),(s*.095,y,.822),(s*.144,y,.86)],.014,ink,n=6)
        ball((0,y-.014,.88),(.063,.036,.044),ink)


def orbit(rx,rz,z,palette,tilt=0,depth=.32,start=0,span=tau):
    path=[]
    for i in range(41):
        a=start+span*i/40
        path.append((rx*cos(a),depth*sin(a),z+rz*sin(a)+tilt*cos(a)))
    sweep(path,[.005+.019*sin(i*pi/40) for i in range(41)],palette,A,6)


def crest(palette):
    for i in range(-2,3):
        ribbon((0,-.925,1.68),(i*.104,-.976,1.91),(i*.154,-.855,2.18-abs(i)*.093),.104,palette)
    ball((0,-.997,1.72),(.102,.079,.102),"FFA27F FFF5B3 FFFFFF",G)


def lunar():
    face("7275FF 9DADFF DBDEFF D2A0FF 93EAFF","A66FFF 462097 150B44","C2C5FF FFFFFF","805BD1 FFB1FF 4AC9FF")
    for s in sides:
        for i in range(3):
            ribbon((s*.78,-.84,.85),(s*(.86-.12*i),-1.11,.63),(s*(.76-.12*i),-1.05,.405),.085,ice)
        for i in range(3):
            sweep([(s*.46,-.96,.724),(s*.79,-.978,.71+.09*(i-1))],.012,"C392F7",n=5)
        ball((s*.63,-.957,.737),(.077,.024,.044),"FFABD5")
        ribbon((1.17,.54,1.05),(1.4+.22*s,.49,1.24),(1.42+.37*s,.53,1.81-.16*s),.153,ice)
    sweep([(.62,.54,.42),(1.03,.54,.76),(1.24,.54,1.13)],[.23,.18,.079],ice)
    for i in range(5):
        ball((.24*(i-2),-.901,1.721+.057*cos(i*2)),(.061+.009*i,.014,.041),"A16CE3")
    for i in range(8):
        ball((.65*sin(i*2.7),.53*cos(i*2.1),1.95),(.085+.01*i,.083,.012),"B385FC")
    for s in sides:
        ribbon((s*.78,-.943,.837),(s*.757,-1.099,.599),(s*.635,-1.083,.424),.016,ice,G)
    orbit(1.48,.11,.43,ice,.13,1.35)
    orbit(1.37,.15,.42,"00CEFF FFFFA2 FF87FB",-.09,1.31,2,3.8)
    for s in sides:
        gem(s*1.35,-.3,.77,.037,.081,ice,A)


def betta():
    sea="1426D2 1480FF 9941FC FF61D0 FFC893"
    face("121290 243FED 1440DD 36ACFF","FF9470 C0154F 590841",feet=sea,smile=False)
    crest(sea)
    ribbon((-.077,-.933,.85),(0,-.96,.77),(.077,-.933,.85),.022,"FFD881")
    for i in range(10):
        a=-1.24+i*.272
        dx,dz=cos(a),sin(a)
        end=(.91+1.24*dx,.61,1.11+1.17*dz)
        ribbon((.66,.59,1.05),(1.21+.53*dx,.40,1+.96*dz),end,.225,sea)
        if i%2==0:
            ribbon((.91,.488,1.03),(1.22+.56*dx,.30,1+.93*dz),end,.014,ice,G)
    for i in range(6):
        ribbon((-.28+.14*i,.05,1.79),(-.39+.22*i,.12,2.79-.047*i),(.39+.137*i,.32,2.49-.094*i),.171,sea)
    for s in sides:
        ribbon((0,-.959,1.631),(s*.45,-.955,1.91),(s*.807,-.864,1.912),.023,ice,G)
        for i in range(3):
            ribbon((s*.71,-.92,.76),(s*(1.09-.13*i),-1.05,.51),(s*(1.0-.12*i),-.992,.33),.10,sea)
    for i in range(3):
        ribbon((1.2,.26,.88+i*.35),(2.58,.35,1.24+i*.57),(1.98,.51,1.53+i*.48),.016,"FF47AC FFF8CA 6EFFFF",A)


def bloom():
    pink="E71E81 FF3ABD FF81CD FF488A"
    face(pink,"73FFD9 019F95 003F61","FF9CCA FFD6EB",pink,False)
    ribbon((-.109,-.974,.83),(0,-.964,.70),(.109,-.974,.83),.034,"541341")
    for i in range(10):
        a=i*tau/10
        x,y=cos(a),sin(a)
        h=2.24+.15*sin(i*4)+.19*(1+y)
        tip=(x*1.01,y*.75,h)
        path=[]
        for j in range(9):
            t=j/8
            path.append(V((.43*x,.42*y,1.89))*(1-t)**2+V((.55*x,.55*y,h+.42))*2*t*(1-t)+V(tip)*t*t)
        sweep(path,.111,"D81674 EF54F2 FF49B5 FFAC88",n=10)
        ball(tip,(.156,.156,.156),"FF559B FFC04D FFDC99",G)
    for s in sides:
        for i in range(6):
            if i:
                ball((s*(i-.5)*.177,-.874,.355),(.152,.136,.14),ice,tilt=.37*s,n=10)
            ball((s*.869,-.61+i*.29,.355),(.134,.159,.131),ice,n=10)
        for i in range(2):
            x=s*(1.27+.11*i)
            z=.665+.63*i+.24*s
            r=.139+.061*((i+s+1)%3)/2
            sweep([(x+r*cos(a*tau/18),-.15,z+r*sin(a*tau/18)) for a in range(19)],.013,ice,A,5)
            ball((x-.06,-.158,z+.081),(.037,.022,.038),"FFF4FF",A,n=8)


def shark():
    aqua="004A81 008CAC 005878 16E2F3"
    face(aqua,None,feet="ACEFFF FEFEFF",smile=False)
    box((0,-.81,.735),(.598,.119,.563),.111,"A8DBFF FFFFFF")
    box((0,-.48,1.501),(1.428,.474,.38),.207,aqua,"Hammer")
    eyes("8E6AF8 372895 121230",1.046,1.488,-.967,"E0EDFF")
    ball((0,-.946,.912),(.346,.051,.184),"FF6393 680D3B 1F112C")
    for s in sides:
        for i in range(2):
            x=s*(.22-.114*i)
            sweep([(x,-1.00,1.039-.263*i),(x,-1.00,.933-.088*i)],[.061,.006],"FFFFFF")
        for i in range(3):
            ribbon((s*.687,-.935,.58+i*.117),(s*.781,-.946,.61+i*.12),(s*.862,-.917,.68+i*.126),.024,"5DFBFF E8FFFF",G)
        ribbon((s*.82,-.26,.89),(s*1.14,-.38,.67),(s*1.369,-.356,.291),.164,aqua)
        ribbon((1.17,.54,1.06),(1.54,.6,1.10+.246*s),(1.821,.54,1.09+.63*s),.153,aqua)
        for i in range(3):
            x=s*(1.27+.21*i)
            z=1.77-.383*i
            sweep([(x-.26,.35,z-.182),(x,.35,z),(x-.058,.35,z+.017),(x+.23,.35,z+.21)],[.003,.045,.04,.003],"01ABFF 46FFFF",A,4)
    sweep([(.681,.54,1.05),(1.31,.54,1.06)],[.279,.152],aqua)
    sweep([(0,0,1.84),(0,0,2.117),(.134,0,2.418),(.379,0,2.618)],[.38,.29,.15,.012],aqua,depth=.61)
    ribbon((-.34,-.057,1.93),(-.23,-.145,2.4),(.38,-.005,2.63),.028,"67FFFF",G)


def angel():
    face("5F12BD 9321EB BC59FF 884CFF","EE73FF 801BCC 290451","DA88FF F0D6FF",ice,False)
    crest(ice)
    ribbon((-.102,-.971,.826),(0,-.977,.707),(.102,-.971,.826),.028,ink)
    for s in sides:
        sweep([(s*.52,-.55,1.886),(s*.524,-.55,2.056),(s*.477,-.55,2.271)],[.116,.104,.007],"FC375E FF77AA FFDAF9")
        for i in range(5):
            ribbon((s*.79,.133,.76+i*.105),(s*(1.37+.17*i),.005,.34+i*.31),(s*(1.35+.143*i),.145,.53+i*.443),.243,ice)
            ribbon((s*.86,-.009,.76+i*.105),(s*(1.29+.17*i),-.08,.37+i*.31),(s*(1.33+.143*i),.081,.51+i*.443),.019,"55FFFF FFFEFE FF8CFB",G)
        ribbon((s*.91,.78,.203),(s*2.39,.581,.53),(s*2.08,.472,1.79),.048,"16E4FF FD6FFF FFF8ED",A)
        for i in range(3):
            ball((s*(.113+.20*i),-.897,.39),(.15,.16,.17-i*.019),ice,tilt=s*.36)
    ball((0,-.21,2.51),(.221,.221,.221),ice,G,n=18)
    ribbon((-.48,-.215,2.57),(0,-.222,1.936),(.48,-.215,2.57),.048,ice,A)
    gem(0,-.981,.36,.15,.236,ice)


def panda():
    red="8E2017 D33713 F95629 FF9961"
    face(red,"FFCF64 EC5009 410C09",feet="261328 5D2626 431628")
    for s in sides:
        ball((s*.622,-.59,2.008),(.329,.197,.344),red)
        ball((s*.622,-.755,2.032),(.236,.063,.251),"75261D 70142B")
        for i in range(3):
            ribbon((s*.646,-.821,1.974),(s*(.48+.165*i),-.832,2.067),(s*(.49+.162*i),-.803,2.117+.092*(i%2)),.081,fire,G)
            ribbon((s*.66,-.83,.75),(s*.867,-.964,.759-.035*i),(s*1.102,-.823,.83-.161*i),.092,"F5A459 FFF9B1 FFFADE")
        ball((s*.259,-.918,1.496),(.072,.048,.161),"FFDDA4",tilt=-s*1.057)
        ball((s*.105,-.917,.804),(.174,.051,.119),"FFE7B3")
    gem(0,-.897,1.918,.22,.337)
    points=[(.72,.668,.389),(1.15,.608,.563),(1.47,.574,.841),(1.624,.536,1.182),(1.627,.502,1.522),(1.52,.47,1.79),(1.41,.462,1.882)]
    radii=[.22,.286,.31,.324,.30,.191,.031]
    for i in range(6):
        p,q=V(points[i]),V(points[i+1])
        mid=(p+q)*.5
        a,b=radii[i],radii[i+1]
        sweep([p.lerp(q,-.08),mid,p.lerp(q,1.08)],[a,(a+b)*.56,b],red if i%2==0 else fire,
              "Body" if i%2==0 else G,n=16,label="Ringed tail")
    for i in range(5):
        a=.31+i*.66
        x,z=1.877*cos(a)+.21,1.32+1.23*sin(a)
        ribbon((x-.14,.13,z-.071),(x,.133,z+.112),(x+.147,.13,z+.074),.06,fire,A)
    ribbon((1.75,.385,1.21),(2.47,.33,2.249),(.481,.182,2.42),.012,fire,A)


def stag():
    face("8C421D C56A2F F1AA57","79FF7A 0BA461 002A2E","FFD691 FFFFDC","CF7622 FFF1B1")
    for s in sides:
        ball((s*.969,-.361,1.643),(.404,.165,.22),gold,tilt=s*-.53)
        ball((s*1.01,-.489,1.663),(.314,.075,.148),"FFCC96 9D3924",tilt=s*-.53)
        for j in range(3):
            ball((s*.894,.131+.307*j,1.36+.134*(j%2)),(.022,.065,.09),"FFF3CF")
        branches=[
            [(0.48,1.83),(.78,2.11),(.95,2.42),(.91,2.67),(.73,2.88)],
            [(.62,2.06),(.56,2.31),(.49,2.47),(.35,2.58)],
            [(.82,2.13),(1.143,2.29),(1.25,2.48),(1.19,2.65)]]
        for j,branch in enumerate(branches):
            sweep([(s*x,-.29,z) for x,z in branch],[.13,.136,.112,.069,.006] if j==0 else [.111,.089,.059,.006],gold,n=12)
        ribbon((s*.78,-.392,2.15),(s*1.092,-.403,2.474),(s*.748,-.32,2.845),.013,fire,G)
        ribbon((s*.182,-.931,.211),(s*.683,-.96,.28),(s*.873,-.833,.79),.098,gold)
    gem(0,-.884,1.749,.309,.274)
    ball((0,-.248,2.475),(.287,.287,.287),"FF6400 FFE624 FF8F00 FFF783 FFBD08",G,n=20)
    for i in range(7):
        a=.18+i*(pi-.36)/6
        sweep([(.349*cos(a),-.248,2.475+.349*sin(a)),(.525*cos(a),-.248,2.475+.525*sin(a))],[.021,.009],fire,A,6)


def rhino():
    face("211B37 38314C 655776","FFE743 FA6F00 401329",feet=gold,smile=False)
    ball((0,-.973,.666),(.412,.134,.291),"76567A B698B1")
    for s in sides:
        ball((s*.174,-1.10,.728),(.041,.02,.062),ink,tilt=-s*.317)
        sweep([(0,-1.11,.598),(s*.074,-1.118,.565),(s*.13,-1.105,.607)],.016,ink)
        ribbon((s*.644,-.46,1.81),(s*.627,-.505,2.199),(s*.895,-.44,2.402),.174,"15122A 52425E 383042")
        ribbon((s*.674,-.543,1.943),(s*.703,-.616,2.113),(s*.826,-.544,2.312),.074,fire,G)
        for j in range(3):
            y=-.636+.524*j
            sweep([(s*.542,y,1.854),(s*.867,y,1.86),(s*.999,y,1.576),(s*.956,y,1.257)],[.103,.169,.138,.064],gold,n=6,depth=1.61,sharp=True)
            z=.342+j*.24
            gem(s*(1.261+.171*(j%2)),0,z,.062,.157,fire,A)
        sweep([(s*.382,-.93,.386),(s*.759,-.92,.563),(s*.931,-.779,.572),(s*.926,-.236,.852),(s*.926,.623,1.057)],.026,fire,G)
    gem(0,-.965,1.722,.338,.604,"643947 90704F 463B53")
    sweep([(0,-1.076,1.362),(0,-1.088,1.736),(0,-1.044,2.403)],[.072,.313,.006],"FF4800 FFFF65 FF6C00 FFFFCE",G,n=6,depth=.73,sharp=True)
    orbit(1.43,.051,.081,fire,0,1.32)


def cobra():
    green="004535 007F54 00BA7F 00906A"
    face(green,"FFFC7E B7DF04 303E1E","FFB958 FFFBDD",gold,False,True)
    for s in sides:
        def hood(t):
            return .84+.69*sin(2.62*t),.55+1.556*t
        for j in range(6):
            row=[]
            for k in range(5):
                x,z=hood((j+k/4)/6)
                row.append([(s*.67,.13,z-.13),(s*.76,-.123,z-.128),(s*x,-.196,z),
                            (s*(x+.032),-.14,z+.017),(s*(x+.015),.15,z+.015),(s*.69,.28,z-.126)])
            shades=gold if j%2==1 else green
            skin("Vault lamella",row,[paint(shades,k/4) for k in range(5) for _ in range(6)])
        edge=[(s*hood(i/24)[0],-.195,hood(i/24)[1]) for i in range(25)]
        sweep(edge,.049,gold,n=8)
        ribbon((s*.98,-.31,1.32),(s*1.176,-.27,1.53),(s*1.464,-.23,1.548),.021,"5EFFBD",G)
        sweep([(s*1.188,-.196,2.088),(s*.974,-.24,2.195),(s*.744,-.421,2.203),(s*.164,-.855,1.909)],[.083,.116,.147,.079],gold,n=10)
        ribbon((0,-.961,1.414),(s*.27,-.951,1.721),(s*.701,-.921,1.816),.065,gold)
        sweep([(0,-1.007,.856),(0,-1.015,.716),(s*.068,-1.025,.62)],[.032,.024,.004],"FF2144")
    gem(0,-.937,1.895,.26,.374)
    gem(0,-1.054,1.913,.126,.20,fire,G)
    sweep([(.426,.622,.416),(1.092,.566,.365),(1.28,-.43,.334),(1.123,-.859,.314),(.586,-.976,.361)],[.161,.214,.203,.17,.011],green,n=12)
    orbit(1.61,.14,1.21,"00FFA6 FFF457 25FFD2",.46,1.42,.02,3.8)
    orbit(.632,.128,2.531,"00FFA6 FFF457 25FFD2",-.11,.63)


def peacock():
    blue="191478 073EBC 0E60EF 4744BB"
    face(blue,"FC96FF 6B13D4 28084A","FFCF84 FFF6DB",gold,False,True)
    for j in range(-3,4):
        a=j*.42
        def pos(r,y):
            # Keep the fan inside the width of Prism Manta without shrinking the cube.
            return (sin(a)*r*.80,y,.66+cos(a)*r*.94)
        sweep([pos(.422,.60),pos(1.491,.60),pos(1.954,.60),pos(2.241,.60),pos(2.538,.60)],[.117,.35,.406,.302,.008],gold,n=10,depth=.455,sharp=True)
        sweep([pos(.68,.442),pos(1.861,.437),pos(2.182,.452),pos(2.445,.479)],[.046,.347,.288,.007],"008AFF 1643DE 3517A4 410986",n=10,depth=.287)
        ball(pos(1.942,.347),(.226,.06,.244),fire,G,tilt=a)
        ball(pos(1.893,.302),(.153,.038,.171),"FFAA00 D81A00 490A75",tilt=a)
        ball(pos(1.814,.265),(.061,.036,.061),"84FFFF",G)
        sweep([pos(.901,.248),pos(1.81,.248)],[.008,.016],"0E64FF 3CFBFF",G,5)
    for j in [-1,0,1]:
        ribbon((0,-.644,1.862),(.144*j,-.674,2.167),(.336*j,-.665,2.53-.186*abs(j)),.122,"930EED 0796FF 91FFFF")
    gem(0,-.886,1.851,.213,.233)
    gem(0,-1.037,.842,.127,.172)
    for s in sides:
        ribbon((s*.294,-.92,.223),(s*.65,-.953,.259),(s*.853,-.90,.557),.061,gold)
        for i in range(2):
            gem(s*(1.71+.339*i),.668,2.22-.75*i,.046,.129,fire,A)
    orbit(2.09,2.47,.661,fire,0,.36,.146,2.85)


def axis(p):
    return -p.x,p.z,p.y


def material(layer):
    m=bpy.data.materials.new(layer)
    m.use_nodes=True
    tree=m.node_tree
    shader=tree.nodes.get("Principled BSDF")
    shader.inputs["Roughness"].default_value=.31
    attr=tree.nodes.new("ShaderNodeVertexColor")
    attr.layer_name="Glaze"
    tree.links.new(attr.outputs["Color"],shader.inputs["Base Color"])
    if layer!="Body":
        tree.links.new(attr.outputs["Color"],shader.inputs["Emission Color"])
        shader.inputs["Emission Strength"].default_value=1.5
    return m


for name,build in dict(LunarSeal=lunar,PrismBetta=betta,BloomAnemone=bloom,GlacierHammerhead=shark,
                       OpalSeaAngel=angel,EmberPanda=panda,DawnStag=stag,ForgeRhino=rhino,
                       SolarCobra=cobra,ZenithPeacock=peacock).items():
    if __name__ != "__main__" or ("--" in sys.argv and name not in sys.argv[sys.argv.index("--")+1:]):
        continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    root=bpy.data.objects.new(name,None)
    bpy.context.scene.collection.objects.link(root)
    groups={"Body":[],G:[],A:[]}
    mats={k:material(k) for k in groups}
    build()
    for layer,parts in groups.items():
        pack(name+layer,parts,axis,axis,color_layer="Glaze")
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/(name+".blend")),compress=True)
