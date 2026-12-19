"""The ten designs, in the order on the approved Ocean Depths reference."""
from math import cos, pi, sin

from mathutils import Matrix, Vector
import geometry as g

from meshkit import (TAU, FRONT, Z, band, catmull, contour, direction, facets,
                     geo, oval, paint, plaque, remove_caps, rim, soccer_cells, surf, tile, tube)


def facial_dome(name, axis, x, y, r, width, height, bulge, paint_mat, depth=2):
    normal=g.cap_point(axis,x,y)
    obj=geo(name,paint_mat,1,depth,normal*r,(width,height,bulge),False)
    _,u,v=g.basis(normal)
    obj.rotation_euler=Matrix((-u,v,normal)).transposed().to_euler()
    return obj


def claw_shell(axis, outline, main, highlight):
    """A bevelled single pincer, with a curved top fan and a real notch."""
    shape=[Vector(p) for p in outline]
    center=Vector((.016,-.108))
    n=len(shape)
    rings=[]
    for scale,radial in ((1,.955),(1,.993),(.925,1.039),(.58,1.065)):
        points=[center+(p-center)*scale for p in shape]
        rings.append([g.cap_point(axis,p.x,p.y,radial) for p in points])
    verts=[p for row in rings for p in row]
    verts.append(g.cap_point(axis,center.x,center.y,1.074))
    faces=[]
    ids=[]
    for row in range(3):
        for i in range(n):
            j=(i+1)%n
            faces.append((row*n+i,row*n+j,(row+1)*n+j,(row+1)*n+i))
            ids.append(int(row==1 and i<4))
    for i in range(n):
        faces.append((3*n+i,3*n+(i+1)%n,4*n))
        ids.append(0)
    faces.append(tuple(reversed(range(n))))
    ids.append(0)
    obj=g.mesh("Broad faceted crab pincer",verts,faces,[main,highlight],ids)
    g.normals(obj)


def buoy():
    red = paint("Buoy • signal red", "E64428")
    ivory = paint("Buoy • chalk rubber", "F4E9D9")
    seams = paint("Buoy • red seal", "972E29")
    geo("Rubber substrate", seams, .933)
    # Like the first world's beach ball, wide wedge-shaped panels form the skin.
    for i in range(8):
        tile("Molded polar wedge", i*TAU/8, (i+1)*TAU/8, -1.39, 1.39,
             red if i%2==0 else ivory, r=.977, steps=8,lateral=3,margin=.012,swell=.013)
    for axis in (Z,-Z):
        rim("Octagonal docking recess",axis,
            [(.927,.231),(.964,.226),(.988,.177),(.982,.113),
             (.943,.105),(.922,.128),(.920,.218)],red,8)
        oval("Docking socket inner bed", axis,0,0,.120,.120,seams,.944,8)


def puffer():
    yellow=paint("Puffer • apricot", "FBB64C", .54)
    cream=paint("Puffer • pale underside", "FFE3AD", .55)
    ochre=paint("Puffer • molded mouth rim", "CF8024")
    dark=paint("Puffer • ink eyes", "231D2B",.38)
    white=paint("Puffer • ivory catchlight", "FFF6E8")
    geo("Faceted inflated body",yellow,.966)
    seam=lambda l:-.21+.050*cos(5*l)+.032*sin(2*l)
    band("Cream scalloped belly", -1.57, seam, cream, .971, rings=32, rows=8)
    for lat, count, phase in ((-.73,7,.43),(.11,9,.5),(.63,9,0),(1.12,5,.4)):
        for i in range(count):
            l=(i+phase)*TAU/count
            if sin(l)<-.68 and lat in (.11,.63):
                continue
            normal=direction(l,lat)
            pad=geo("Low polygon inflation bump",cream if lat<-.4 else yellow,.093,2,
                    normal*.950,(1,1,.39),False)
            pad.rotation_euler=normal.to_track_quat("Z","Y").to_euler()
    for x in (-.351,.351):
        facial_dome("Ochre eye socket",FRONT,x,.254,.961,.161,.219,.035,ochre)
        facial_dome("Dark oval eye",FRONT,x,.254,.987,.139,.186,.040,dark)
        facial_dome("Ivory eye glint",FRONT,x-.039,.326,1.023,.035,.048,.012,white)
    face=g.cap_point(FRONT,0,-.079)
    rim("Molded mouth lip",face,[(.962,.115),(.999,.112),(1.016,.091),
        (1.012,.069),(.980,.064),(.961,.091)],ochre,12)
    facial_dome("Small round open mouth",FRONT,0,-.079,.981,.075,.075,.024,dark)


def shark():
    slate=[paint("Shark • slate blue", "405A73", .58),
           paint("Shark • back blue", "314960", .60)]
    dark=paint("Shark • navy mouth", "172338", .61)
    teeth=paint("Shark • ivory teeth", "F9E6C7", .43)
    orange=paint("Shark • bubble gum", "FF7726", .46)
    light=paint("Shark • gum highlight edge", "FFA742", .49)
    axis=Matrix.Rotation(-.44,3,"Y")
    geo("Faceted navy mouth core",dark,.947)
    for sign in (-1,1):
        low,high=sorted((sign*.326,sign*1.57))
        for i in range(10):
            a=TAU/10*i
            tile("Deep slate shell cell",a,a+TAU/10,low,high,slate[(i+int(sign>0))%2],
                 r=.979,rot=axis,steps=5,lateral=3)
        for i in range(12):
            center=(i+.4*(sign<0))*TAU/12
            def tooth(t,u):
                width=.221*(1-.95*t)
                l=center+(2*u-1)*width+.052*t
                lat=sign*(.34-.283*t)
                return direction(l,lat,.967+.034*sin(pi*t*.72)+.003*sin(pi*u),axis)
            surf("Beveled tapered ivory tooth",tooth,3,3,teeth,.049,True)
    wiggle=lambda l:.035*sin(4*l+.41)+.033*cos(l*2)
    band("Orange chewing gum ribbon",lambda l:wiggle(l)-.069,lambda l:wiggle(l)+.069,
         orange,lambda t,l:.964+.030*sin(pi*t),axis,52,5)
    band("Warm crest of bubblegum",lambda l:wiggle(l)+.037,lambda l:wiggle(l)+.049,
         light,.994,axis,52,1,False)


def crab():
    colors=[paint("Crab • shell red", "EA492E"),paint("Crab • red highlights", "F35F37"),
            paint("Crab • apricot belly", "F7B76A"),paint("Crab • golden belly shade","E79142")]
    gasket=paint("Crab • border between plates", "A94032")
    orange=paint("Crab • orange claws", "F88130")
    edge=paint("Crab • claw edge", "FFAD57")
    eyes=paint("Crab • black eyes", "2C1E2B", .37)
    white=paint("Crab • catchlights", "FFF1E2")
    geo("Whole faceted crab body",gasket,.938)
    soccer_cells("Five and six sided shell plates",colors,
                 lambda c,n: (2 if n==6 else 3) if c.z<-.27 and c.y<.42 else int(n==5),
                 top=.982,gap=.039)
    claw=[(-.18,.205),(-.05,.284),(.124,.276),(.26,.180),(.313,.027),(.279,-.145),
          (.158,-.257),(-.006,-.280),(-.179,-.212),(-.272,-.086),
          (-.269,.040),(-.144,.117),(.006,.079),(-.034,.163)]
    for s in (-1,1):
        for j,(x,y,h) in enumerate(((.72,-.46,.13),(.61,-.61,.123),(.53,-.73,.095))):
            facial_dome("Small faceted crab leg",FRONT,s*x,y,.964,h*1.03,h*.82,.059,orange)
        claw_axis=g.cap_point(FRONT,s*.53,-.125)
        claw_shell(claw_axis,[(s*x,y) for x,y in claw],orange,edge)
        facial_dome("Round orange eyecup",FRONT,s*.286,.253,.978,.141,.146,.049,orange)
        facial_dome("Round dark eye",FRONT,s*.286,.253,1.018,.108,.110,.035,eyes)
        facial_dome("Small bright catchlight",FRONT,s*.286-.029,.285,1.051,.032,.033,.009,white)
    smile=catmull([(-.132,-.006),(-.100,-.082),(0,-.116),(.100,-.082),(.132,-.006)],2)
    contour("Dark mouth curve",FRONT,smile,1.017,.019,eyes)


def shell():
    cream=paint("Spiral • ivory shell", "F3DFC3",.43)
    honey=paint("Spiral • baked orange ceramic", "CD642A",.43)
    lip=paint("Spiral • polished copper lip", "E6A164",.35,.26)
    groove=paint("Spiral • caramel grooves", "753624",.52)
    geo("Coarse radial shell backing",groove,.93)
    axis=Vector((.189,-1,.17)).normalized()
    for sign in (-1,1):
        a,u,v=g.basis(axis*sign)
        for k in range(10):
            def fn(t,s):
                angle=.097+t*(pi/2-.098)
                heading=TAU*(k+s)/10+.017*(1-2*s)+2.82*(1-t)**1.47
                return (a*cos(angle)+(u*cos(heading)+v*sin(heading))*sin(angle))*(
                    .978+.021*sin(pi*s)*sin(angle+.24))
            surf("Paneled shell spiral chamber",fn,14,4,cream if k%2==0 else honey,.028,True)
            if k%2==0:
                tube("Narrow raised chamber edge",[fn(i/17,.074) for i in range(18)],.009,lip,5)
        oval("Dark shell spiral throat",a,0,0,.114,.114,groove,.985,12)
        curl=[(.081*t*cos(t*5.1),.081*t*sin(t*5.1)) for t in (j/14 for j in range(15))]
        contour("Curved shell heart",a,curl,.994,.013,honey)


def bathyscope():
    navy=paint("Scope • deep blue enamel", "243F80",.41,.17)
    blue=paint("Scope • royal hull panel", "2C529A",.41,.16)
    shadow=paint("Scope • indigo seam", "152342",.50)
    bronze=paint("Scope • antique brass", "BD7A28",.43,.32)
    gold=paint("Scope • honey brass", "E5A13A",.42,.32)
    mint=paint("Scope • mint convex facets", "57E2AC",.30,.15)
    glass=[paint("Scope • deep teal facet", "157590",.32,.21),
           paint("Scope • pool-blue facet", "2F9CB2",.31,.18),
           mint,paint("Scope • pale aqua highlight", "8BEBDF",.30,.16)]
    pressure=geo("Navy pressure vessel",shadow,.923)
    remove_caps(pressure,FRONT,.743)
    soccer_cells("Faceted enamel pressure plating",[blue,navy],lambda c,n:int(n==6),
                 top=.976,include=lambda c:abs(c.y)<.76)
    # Wrap meridian brass bands all the way from one view port to the other.
    rot=Matrix.Rotation(pi/2,3,"X")
    for i in range(8):
        center=i*TAU/8
        tile("Brass meridian strap",center-.070,center+.070,-.899,.899,
             gold,r=.989,rot=rot,steps=9,lateral=2,margin=.004,swell=.009)
    for axis in (FRONT,-FRONT):
        rim("Thick bronze optical frame",axis,[(.72,.661),(.760,.648),(.812,.590),(.812,.477),
            (.762,.46),(.705,.52),(.70,.602)],bronze,16)
        rim("Faceted golden iris",axis,[(.796,.598),(.830,.555),(.853,.509),
            (.827,.471),(.794,.477),(.775,.551)],gold,16)
        rim("Deep teal lens gasket",axis,[(.778,.478),(.817,.472),(.833,.442),(.805,.421),
            (.767,.437)],shadow,14)
        a,u,v=g.basis(axis)
        profile=[(.811,.446),(.890,.378),(.957,.207),(.976,.105)]
        n=8
        rings=[[a*h+u*(r*cos(j*TAU/n))+v*(r*sin(j*TAU/n)) for j in range(n)]
               for h,r in profile]
        verts=[p for r in rings for p in r]+[a*.984]
        faces=[]
        indices=[]
        for level in range(len(profile)-1):
            for j in range(n):
                k=(j+1)%n
                base=level*n
                faces.append((base+j,base+k,base+n+k,base+n+j))
                z=(rings[level][j]+rings[level][k]).z
                indices.append((0 if z>.30 else 1) if level==0 else (1 if z>=.0 else 2))
        for j in range(n):
            faces.append((3*n+j,3*n+(j+1)%n,4*n))
            indices.append(2 if j in (4,5,6) else 1)
        lens=g.mesh("Mint optical lens • wide cut facets",verts,faces,glass,indices)
        for p in lens.data.polygons:
            if p.normal.dot(a)<0:
                p.flip()
        facets(lens,.16)


def disco():
    metal=paint("Disco • silver tiles", "C8CEDF",.32,.38)
    violet=paint("Disco • cobalt tiles", "3668D1",.36,.31)
    fuchsia=paint("Disco • magenta tiles", "EA3D93",.37,.30)
    grout=paint("Disco • ink between tiles", "283146",.6)
    geo("Disco base beneath tile gaps",grout,.949)
    cuts=(-1.569,-1.187,-.799,-.404,-.030,.349,.742,1.153,1.569)
    swatches=(metal,violet,metal,fuchsia,metal,violet,metal,metal)
    counts=(6,9,12,12,12,12,9,6)
    for row,(low,high) in enumerate(zip(cuts,cuts[1:])):
        count=counts[row]
        for col in range(count):
            a=(col+.50)*TAU/count
            b=a+TAU/count
            tile("Bevelled disco mirror cell",a,b,low+.014,high-.014,swatches[row],
                 r=.978,steps=2,lateral=2,margin=.014,swell=.019)


def configure_jelly_glass(window):
    color=(*g.rgb("9687C8"),1)
    opacity=.24
    node=next(n for n in window.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    node.inputs["Base Color"].default_value=color
    node.inputs["Roughness"].default_value=.22
    node.inputs["Alpha"].default_value=opacity
    window.diffuse_color=(*color[:3],opacity)
    # Only the front surface should tint the jellyfish and the background.
    window.surface_render_method="BLENDED"
    window.use_transparency_overlap=False
    window.use_backface_culling=True
    window.use_transparent_shadow=True


def jelly():
    frame=paint("Jelly • violet cage", "544694",.44,.14)
    scallop=paint("Jelly • lilac polar cup", "A36FDE",.46,.14)
    bell=paint("Jelly • orchid bell", "C377E9",.43,.0,.19)
    pink=paint("Jelly • pink arms", "EF78CF",.42,0,.23)
    pale=paint("Jelly • luminous bell seam", "FFD0F2",.43,0,.20)
    window=paint("Jelly • translucent sea glass", "9687C8",.22)
    configure_jelly_glass(window)
    geo("Flat shaded amethyst window hull",window,.983,3,shade=False)
    for i in range(4):
        center=pi/4+i*TAU/4
        tile("Curved orbital guard",center-.109,center+.109,-1.135,1.135,frame,
             r=.992,steps=11,lateral=3)
    for s in (-1,1):
        edge=lambda l:s*(1.04+.074*cos(l*8))
        band("Scalloped translucent polar cup",lambda l:min(edge(l),s*1.569),
             lambda l:max(edge(l),s*1.569),scallop,1.003,rings=48,rows=4)
    def jelly_bell(t,u):
        a=u*TAU
        h=.13+.51*sin(t*pi/2)+.035*cos(8*a)*(1-t)
        r=(.515+.029*cos(8*a))*cos(t*pi/2)
        return Vector((r*cos(a),r*sin(a),h))
    dome=g.surface("Jellyfish • coarse faceted bell",jelly_bell,7,32,bell,smooth=False)
    for p in dome.data.polygons:
        p.flip()
    g.solidify(dome,.032)
    facets(dome,.085)
    tube("Jellyfish • thick scalloped hem",[jelly_bell(.0,j/48) for j in range(49)],.030,pale)
    geo("Jellyfish • mantle underneath",pale,1,2,(0,0,.118),(.34,.34,.097),False)
    for j in range(8):
        arc=[]
        a=j*TAU/8
        for k in range(15):
            t=k/14
            p=a+.61*sin(t*5.7+.49*j)*(t+.18)
            r=.355+.105*sin(pi*t)-.138*t
            arc.append((r*cos(p),r*sin(p),.13-.725*t+.064*(j%3)*t))
        tube("Jellyfish • curved fuchsia arm",arc,[.037-.019*k/14 for k in range(15)],pink,6)


def kraken():
    charcoal=paint("Kraken • charcoal", "323041",.62)
    basalt=paint("Kraken • purple-black panels", "40344F",.58)
    seam=paint("Kraken • dark panel joins", "211E2C",.64)
    raspberry=paint("Kraken • raspberry mantle", "D82E78",.47)
    bright=paint("Kraken • coral suction cup", "F68FAF",.53)
    deep=paint("Kraken • suction cup depression", "A8356B",.55)
    geo("Inky spherical foundation",seam,.921)
    soccer_cells("Five and six sided basalt cells",[charcoal,basalt],
                 lambda c,n:int(n==5),top=.969,gap=.053)
    path=[(-1.58,.41),(-1.30,.70),(-.83,.88),(-.18,.89),(.40,.78),
          (.68,.57),(.52,.35),(.30,.41),(.37,.58)]
    for axis in (FRONT,-FRONT):
        for sign in (-1,1):
            centers=catmull([(sign*x,sign*y) for x,y in path],3)
            count=len(centers)
            def arm(t,u):
                j=round(t*(count-1))
                c=centers[j]
                d=centers[min(j+1,count-1)]-centers[max(j-1,0)]
                perpendicular=Vector((d.y,-d.x)).normalized()
                broad=(.10+.304*sin(pi*t)**.75)*(1-.54*t**3)
                p=c+perpendicular*((2*u-1)*broad)
                r=.973+(.027*cos((u-.5)*pi))*(.38+.62*sin(pi*t)**.5)
                return g.cap_point(axis,p.x,p.y,r)
            surf("Curving kraken grip arm",arm,count-1,5,raspberry,.035,True)
            for k,j in enumerate((4,7,10,13)):
                c=centers[j]
                n=g.cap_point(axis,c.x,c.y)
                radius=(.127-.011*k)
                rim("Faceted suction cup lip",n,[(.974,radius),(.995,radius),
                    (1.014,radius*.75),(1.013,radius*.51),(.995,radius*.37),
                    (.983,radius*.55)],bright,10)
                facial_dome("Dark inset suction center",n,0,0,.991,
                            radius*.415,radius*.415,.011,deep)


def crown():
    porcelain=paint("Crown • warm porcelain", "F1E0CD",.39)
    ivory=paint("Crown • opaque ivory panel", "FFF0DB",.41)
    soft=paint("Crown • porcelain seams", "D9C0B2",.49)
    gold=paint("Crown • golden belt", "E7A42E",.42,.35)
    warm=paint("Crown • honey bevel", "F7BE48",.37,.34)
    gold_edge=paint("Crown • gold groove", "AC691F",.49,.24)
    lapis=paint("Crown • lapis bottom panel", "233F9A",.40,.16)
    gems=[paint("Crown • dark gem bevel", "1268B1",.35,.21),
          paint("Crown • turquoise cut", "29CDEB",.33,.16),
          paint("Crown • azure cut", "0789DB",.32,.17)]
    geo("Warm ivory faceted inner body",soft,.925)
    soccer_cells("Premium porcelain cells",[porcelain,ivory],lambda c,n:int(n==5),top=.979)
    def phase(l):
        return abs(((l+pi/4)%(pi/2))-pi/4)/(pi/4)
    lower=lambda l:-.345-.109*(1-phase(l))**2
    upper=lambda l:.215+.714*(1-phase(l))**2.8 + .315*max(0,1-abs(phase(l)-.76)/.24)**1.7
    band("Full golden crown belt",lower,upper,gold,
         lambda t,l:.990+.011*sin(pi*t),rings=80,rows=6)
    band("Crown • wide lower gold fascia",lower,lambda l:lower(l)+.094,
         warm,1.007,rings=80,rows=2)
    band("Crown • low engraved belt line",lambda l:lower(l)+.045,lambda l:lower(l)+.061,
         gold_edge,1.009,rings=80,rows=1,shade=False)
    band("Blue porcelain base cap",-1.569,-.851,lapis,.988,rings=42,rows=5)
    band("Gold edge of lapis base cap",-.871,-.805,gold,1.003,rings=44,rows=2)
    outline=[(0,.58),(.249,.33),(.188,.073),(0,-.088),(-.188,.073),(-.249,.33)]
    for j in range(4):
        a=direction(-pi/2+j*pi/2,0)
        plaque("Recessed golden gem bed",a,[(x*1.19,.22+(y-.22)*1.14) for x,y in outline],
               gold_edge,1.015,.035,.91,warm)
        coords=[g.cap_point(a,x,y,1.027) for x,y in outline]
        coords += [g.cap_point(a,x*.68,.237+(y-.237)*.69,1.034) for x,y in outline]
        coords.append(g.cap_point(a,0,.237,1.037))
        shape=[]
        ids=[]
        for i in range(6):
            k=(i+1)%6
            shape += [(i,k,6+k,6+i),(6+i,6+k,12)]
            ids += [0,1+(i%3==0)]
        obj=g.mesh("Faceted opaque azure crown stone",coords,shape,gems,ids)
        for p in obj.data.polygons:
            if p.normal.dot(a)<0:
                p.flip()


MODELS=(
    ("Buoy Ball",buoy),("Puffer Ball",puffer),("Shark Gum",shark),("Crab Ball",crab),
    ("Shell Spiral",shell),("Bathyscope",bathyscope),("Reef Disco",disco),("Jelly Core",jelly),
    ("Kraken Grip",kraken),("Tide Crown",crown),
)
