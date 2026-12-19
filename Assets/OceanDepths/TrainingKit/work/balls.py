"""Ten editable, matched-diameter ball designs."""
from math import cos, pi, sin

import bpy
from mathutils import Vector

from geometry import (FRONT, TAU, Z, assembly, ball, basis, cap_point, disk, face_line,
                      globe_band, lathe, material, solidify, sphere_point, surface, tube)

BALL_NAMES = ("Buoy Ball", "Puffer Ball", "Bowling Ball", "Reef Stone", "Shell Spiral",
              "Octopus Capsule", "Arcade Pinball", "Jelly Core", "Trench Relic", "Crown Pearl")
RADIUS = .729


def patch(name, fn, rows, cols, mat, thickness=.02, smooth=True):
    obj = surface(name, fn, rows, cols, mat, smooth)
    # Spherical patches all face outward even if parametrized in reverse.
    if obj.data.polygons[len(obj.data.polygons)//2].normal.dot(
            obj.data.polygons[len(obj.data.polygons)//2].center) < 0:
        for f in obj.data.polygons:
            f.flip()
    if thickness:
        solidify(obj, thickness)
    return obj


def sector(name, index, count, lat_start, lat_end, mat, radius, twist=0, gap=.018):
    def fn(t, u):
        lat = lat_start + t*(lat_end-lat_start)
        lon = (index+u)*TAU/count + (1-2*u)*gap + twist*sin(lat*1.5)
        r = radius(t, u) if callable(radius) else radius
        return sphere_point(lon, lat, r)
    return patch(name, fn, 16, 11, mat)


def overlay_ring(name, axis, cx, cy, rad, radius, thickness, mat, steps=32):
    return face_line(name, axis, [(cx+rad*cos(i*TAU/steps),cy+rad*sin(i*TAU/steps))
                                  for i in range(steps+1)], radius, thickness, mat)


def buoy():
    rubber = material("Buoy · Vermilion rubber", "D84225", .49)
    cream = material("Buoy · Ivory rubber", "F3EADF", .48)
    seam = material("Buoy · Deep red seams", "932C22", .53)
    ball("Seam substrate", (0,0,0), (.964,)*3, seam, 40, 20)
    for i in range(8):
        sector("Moulded rubber panel", i, 8, -1.34, 1.34, rubber if i%2==0 else cream,
               lambda t,u: .979 + .012*sin(pi*u))
    for side in (-1,1):
        lathe("Moulded docking socket", (0,0,0), Z*side,
              [( .916,.252),(.955,.24),(.980,.187),(.989,.155),(.968,.125),
               (.920,.120),(.907,.126),(.907,.23)], rubber, 8, closed=True)
        cap = ball("Recessed socket bed", (0,0,side*.899), (.140,.140,.024), seam, 24, 10)
        cap.rotation_euler.z = pi/8


def puffer():
    amber = material("Puffer · Apricot", "F6AD45", .49)
    cream = material("Puffer · Cream belly", "FFE0A1", .52)
    dark = material("Puffer · Ink black", "221929", .32, coat=.24)
    glint = material("Puffer · Eye whites", "FFF7EA", .27)
    gold = material("Puffer · Soft ochre", "DB8533", .52)
    ball("Inflated apricot body", (0,0,0), (.967,)*3, amber, 48, 26)
    edge = lambda l: -.22 + .052*cos(6*l) + .035*sin(3*l)
    globe_band("Scalloped wraparound belly", lambda l:-pi/2+.001, edge, .974, cream,
               segments=96, layers=15)
    for lat, count, phase in ((-.71,8,.5),(.08,10,.5),(.59,9,0),(1.12,5,.4)):
        for j in range(count):
            lon = (j+phase)*TAU/count
            if sin(lon)<-.71 and lat in (.08,.59):
                continue
            normal = sphere_point(lon,lat)
            size = .079 if lat > .85 else .104
            bump = ball("Rounded inflation nub", tuple(normal*.953), (size,size,.049),
                        cream if lat<-.35 else amber, 16, 9)
            bump.rotation_euler = normal.to_track_quat("Z", "Y").to_euler()
    for x in (-.35,.35):
        disk("Eye socket", FRONT, x, .23, .162, .230, .982, gold)
        disk("Glassy black eye", FRONT, x, .23, .139, .203, .994, dark)
        disk("Cream eye glint", FRONT, x-.039, .304, .039, .053, .999, glint, 18)
    overlay_ring("Mouth rim", FRONT, 0, -.06, .104, .981, .027, gold)
    disk("O-shaped mouth", FRONT, 0, -.06, .081, .090, .990, dark)


def bowling():
    plum = material("Bowling · Plum resin", "552D62", .25, coat=.38)
    blue = material("Bowling · Sky blue resin", "548DCC", .24, coat=.32)
    pale = material("Bowling · Milk-blue swirl", "8CB4E1", .25, coat=.28)
    dark_blue = material("Bowling · Swirl edge", "4263A0", .31)
    hole = material("Bowling · Finger recesses", "211727", .66)
    body = ball("Cast resin sphere", (0,0,0), (.993,)*3, plum, 64, 32)
    axis = Vector((.06,-1,.19)).normalized()
    # A closed mesh boolean cuts actual finger sockets into the sphere.
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    body.data.materials.append(hole)
    for x,y,r in ((-.155,.325,.083),(.12,.34,.081),(-.02,.105,.106)):
        normal = cap_point(axis,x,y)
        cutter = lathe("Temporary bore", (0,0,0), normal,
                       [(.77,r*.64),(.82,r*.97),(.962,r),(.992,r*1.09),(1.08,r*1.09)],
                       plum, 28)
        cutter.data.materials.append(hole)
        for face in cutter.data.polygons:
            face.material_index = 1
        modifier = body.modifiers.new("Finger bore", "BOOLEAN")
        modifier.object = cutter
        modifier.operation = "DIFFERENCE"
        modifier.solver = "EXACT"
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(cutter, do_unlink=True)
    # The swash bends below the finger panel and continues through the reverse.
    def lower(l):
        return -.30 + .56*cos(l+.10) + .142*sin(2*l-.35) -.15*max(0,-sin(l))**8
    globe_band("Blue wraparound cast swirl", lambda l:lower(l)-.018, lower,
               .998, dark_blue, layers=2)
    globe_band("Sky-blue marbled ribbon", lower, lambda l:lower(l)+.43+.088*sin(l*3),
               .999, blue, layers=8)
    for shift in (.09,.25):
        globe_band("Milk-blue resin vein", lambda l:lower(l)+shift+.038*sin(l*4+shift*13),
                   lambda l:lower(l)+shift+.024+.052*sin(l*4+shift*13), 1.001, pale, layers=2)


def fossil(name, axis, x, y, scale, ivory):
    def fn(t,u):
        angle = (u-.5)*2.07
        ridges = .013*(1+cos(u*TAU*6))*sin(t*pi*.80)
        return cap_point(axis, x+scale*sin(angle)*t, y+scale*cos(angle)*t,
                         .979+(.023*sin(pi*t)+ridges)*(t**.35))
    patch(name, fn, 9, 26, ivory, .023)


def reef_stone():
    basalt = material("Reef Stone · Warm basalt", "50484B", .73)
    green = material("Reef Stone · Celadon seam", "789B8B", .67)
    edge = material("Reef Stone · Pale mineral", "A8BAA0", .63)
    bone = material("Reef Stone · Fossil ivory", "E4CAB0", .62)
    umber = material("Reef Stone · Barnacle cavity", "69534F", .71)
    body = ball("Faceted seabed pebble", (0,0,0), (.962,.962,.962), basalt, 30, 18)
    for p in body.data.polygons:
        p.use_smooth = False
    for v in body.data.vertices:
        x,y,z = v.co
        v.co *= 1 + .018*cos(8*x+6*z)*cos(5*y-7*z)
    seam = lambda l: -.12 + .115*sin(3*l) + .035*cos(8*l)
    globe_band("Unbroken celadon mineral vein", lambda l:seam(l)-.115,
               lambda l:seam(l)+.14, .981, green, segments=56, layers=4, smooth=False)
    globe_band("Light mineral edge", lambda l:seam(l)+.115, lambda l:seam(l)+.14,
               .984, edge, segments=56, layers=1, smooth=False)
    for j in range(4):
        axis = sphere_point(-pi/2+j*TAU/4, 0)
        fossil("Large radial scallop fossil", axis, .015, .27, .40, bone)
        fossil("Small scallop imprint", axis, -.26, -.55, .24, bone)
        for x,y,r0 in ((.22,-.42,.09),(.32,-.52,.068),(.12,-.60,.056)):
            direction = cap_point(axis,x,y)
            lathe("Low barnacle ring", (0,0,0), direction,
                  [(.958,r0),(.987,r0*.95),(1.001,r0*.63),(.997,r0*.46),
                   (.972,r0*.42),(.969,r0*.78)], bone, 9, closed=True)
            disk("Barnacle cavity", direction, 0,0,r0*.48,r0*.48,.974,umber,12)


def shell_spiral():
    bone = material("Spiral · Porcelain", "F4DDC2", .35, coat=.21)
    copper = material("Spiral · Tangerine ceramic", "C7642D", .35, coat=.26)
    bright = material("Spiral · Polished edge", "EAB17A", .32, metal=.24)
    brown = material("Spiral · Caramel core", "753A28", .48)
    ball("Ceramic underbody", (0,0,0), (.968,)*3, brown, 48, 28)
    polar = Vector((.18,-1,.14)).normalized()
    for side in (-1,1):
        a,u,v = basis(polar*side)
        for index in range(10):
            def fn(t,s):
                theta = .085 + t*(pi/2-.075)
                heading = TAU*(index+s)/10 + (.014*(1-2*s)) + (1-t)**1.55 * 2.9
                direction = a*cos(theta) + (u*cos(heading)+v*sin(heading))*sin(theta)
                return direction*(.975+.024*sin(pi*s)**.82*sin(theta+.25))
            patch("Spiral shell chamber", fn, 24, 8, bone if index%2==0 else copper)
            points = [fn(k/27,.05) for k in range(28)]
            tube("Narrow pearly lip", points, .008, bright if index%2==0 else copper, 6)
        disk("Inset spiral heart", a, 0,0,.103,.103,.982,brown)
        spiral = [(cos(t*4.7)*(.013+.066*t),sin(t*4.7)*(.013+.066*t))
                  for t in (i/16 for i in range(17))]
        face_line("Caramel centre curl", a, spiral, .984, .011, copper)


def octopus():
    ivory = material("Octopus · Warm capsule enamel", "EDDBBB", .37, coat=.20)
    orange = material("Octopus · Persimmon enamel", "E67130", .33, coat=.30)
    shadow = material("Octopus · Dark orange seams", "9B412E", .48)
    pad = material("Octopus · Suction cup rim", "FCE3B3", .36)
    pad2 = material("Octopus · Suction cup interior", "DDA470", .43)
    blue = material("Octopus · Navy glass", "163E70", .19, metal=.25, coat=.55)
    brass = material("Octopus · Port brass", "997151", .33, metal=.54)
    ball("Sealed warm capsule", (0,0,0), (.966,)*3, ivory, 54, 28)
    for sign in (-1,1):
        line = lambda l: sign*(.44 + .25*sin(l+.75))
        globe_band("Continuous dark tentacle seal", lambda l:line(l)-.183, lambda l:line(l)+.183,
                   .970, shadow, layers=6)
        globe_band("Raised tentacle panel", lambda l:line(l)-.175, lambda l:line(l)+.175,
                   lambda t,l: .974+.018*sin(pi*t), orange, layers=8)
        for i in range(6):
            lon = -pi/2 + i*TAU/6 + .24*sign
            direction = sphere_point(lon,line(lon))
            overlay_ring("Suction-cup raised lip",direction,0,0,.102,.999,.013,pad,22)
            disk("Suction-cup bowl",direction,0,0,.095,.095,.995,pad2,24)
    for direction in (FRONT,-FRONT):
        overlay_ring("Round brass viewport housing",direction,0,0,.146,.984,.025,brass)
        disk("Blue glass viewport",direction,0,0,.138,.138,.995,blue)
        face_line("Glass reflection edge",direction,[(-.09,.05),(-.052,.087),(.01,.093)],
                  .999,.011,material("Octopus · Glass edge highlight","4E91A8",.25))
    for direction in (Z,-Z):
        overlay_ring("Polar cap seam",direction,0,0,.33,.977,.012,brass,32)
        disk("Pressed polar hatch",direction,0,0,.31,.31,.978,orange,34)
        overlay_ring("Polar cap detail",direction,0,0,.19,.981,.010,pad2,24)


def pinball():
    red = material("Pinball · Cherry enamel", "C53A37", .29, coat=.33)
    ivory = material("Pinball · Cream panels", "F3DFC0", .34, coat=.22)
    ink = material("Pinball · Navy flippers", "233B65", .30, coat=.23)
    brass = material("Pinball · Brass inlay", "CCA474", .35, metal=.46)
    gold = material("Pinball · Amber lens", "FFAD36", .24, emission=.22, coat=.30)
    dot = material("Pinball · Lit lamp centre", "FFDB7F", .19, emission=.66)
    seam = material("Pinball · Cherry seam", "782D3C", .45)
    ball("Moulded enamel shell", (0,0,0), (.961,)*3, seam, 48, 26)
    for hemisphere in (-1,1):
        low, high = sorted((.015*hemisphere,1.563*hemisphere))
        for index in range(8):
            sector("Alternating pinball panel",index,8,low,high,
                   red if (index+(hemisphere==1))%2 else ivory,.978, twist=.36, gap=.009)
    for axis in (FRONT,-FRONT):
        for sign in (-1,1):
            def trace(t, u, padding, radius):
                at=padding+(1-2*padding)*t
                x=sign*(-.63+1.18*at)
                y=sign*(.49-.25*at-.055*sin(pi*at))
                w=(.04+.13*(1-at))*sin(t*pi)**.34
                return cap_point(axis,x,y+(u-.5)*2*w*(1-padding*3.5),radius+.003*sin(pi*u))
            patch("Inset brass flipper surround",lambda t,u:trace(t,u,.0,1.003),24,6,brass,.026)
            patch("Navy enamel flipper",lambda t,u:trace(t,u,.052,1.010),24,6,ink,.012)
            disk("Flipper rivet",axis,-.42*sign,.43*sign,.050,.050,1.015,ivory,24)
        overlay_ring("Pinball lamp bezel",axis,0,0,.218,.983,.020,brass)
        disk("Flush amber target lens",axis,0,0,.199,.199,1.001,gold,38)
        overlay_ring("Lamp lens groove",axis,0,0,.151,1.003,.009,brass)
        disk("Warm target lamp",axis,0,0,.133,.133,1.005,dot)


def jelly():
    indigo = material("Jelly · Violet casing", "54428D", .30, metal=.13, coat=.27)
    lilac = material("Jelly · Glass scallop frame", "A674DD", .30, metal=.14, coat=.27)
    glass = material("Jelly · Transparent amethyst capsule", "6652A4", .24, metal=.05, coat=.18)
    pink = material("Jelly · Living core", "F46ACD", .36, emission=.77)
    inner = material("Jelly · Bell lilac", "E189FF", .35, emission=.65, coat=.19)
    bright = material("Jelly · Bell edge", "F9BAF4", .34, emission=.79)
    nodes=glass.node_tree.nodes
    links=glass.node_tree.links
    p=next(n for n in nodes if n.type=="BSDF_PRINCIPLED")
    out=next(n for n in nodes if n.type=="OUTPUT_MATERIAL")
    blend=nodes.new("ShaderNodeMixShader")
    clear=nodes.new("ShaderNodeBsdfTransparent")
    clear.inputs[0].default_value=(.92,.84,1,1)
    blend.inputs[0].default_value=.26
    links.new(clear.outputs[0],blend.inputs[1])
    links.new(p.outputs[0],blend.inputs[2])
    links.new(blend.outputs[0],out.inputs["Surface"])
    ball("Transparent spherical pressure window",(0,0,0),(.978,)*3,glass,48,26)
    for j in range(4):
        sector("Curved amethyst window frame",j,4,-1.11,1.11,indigo,
               lambda t,u:.98+.010*sin(pi*u),twist=.28,gap=.67)
    def bell(t,u):
        angle=u*TAU
        h=.12+sin(t*pi/2)*.56+.031*cos(u*TAU*9)*(1-t)
        width=(.50+.030*cos(u*TAU*9))*cos(t*pi/2)*(.99+.045*sin(pi*t))
        return (width*cos(angle),width*sin(angle),h)
    dome=surface("Jellyfish · rounded living bell",lambda t,u:bell(t*.999,u),18,72,inner)
    solidify(dome,.048,flip=True)
    tube("Jellyfish · luminous scalloped hem",[bell(.013,i/72) for i in range(73)],.032,bright,9)
    for j in range(9):
        heading=j*TAU/9
        pts=[]
        for k in range(24):
            t=k/23
            a=heading+.62*sin(t*5.8+j*.51)*(t+.15)
            r=.358-.109*t+.098*sin(pi*t)
            pts.append((r*cos(a),r*sin(a),.13-.79*t+.073*(j%3)*t))
        tube("Jellyfish · ribbon of light",pts,[.035-.019*k/23 for k in range(24)],pink,8)
    ball("Jellyfish · lit underside",(0,0,.13),(.382,.382,.085),bright,34,17)
    for sign in (-1,1):
        def lip(l):return sign*(1.04+.075*cos(l*8))
        band=globe_band("Polar scalloped crown",lambda l:min(lip(l),sign*1.5705),
                        lambda l:max(lip(l),sign*1.5705),.993,lilac,layers=10)
        solidify(band,.025)


def trench():
    deep = material("Trench · Obsidian casing", "29283C", .45)
    armour = [material("Trench · Armour "+str(i), c, .39, metal=.18)
              for i,c in enumerate(("453955","514768","372F49"))]
    teal = material("Trench · Active fault seam", "19D7CD", .28, emission=.69)
    gold = material("Trench · Amber windows", "FF9E2E", .28, emission=.38)
    muted = material("Trench · Amber bezel", "8F5438", .35, metal=.33)
    ball("Pressure casing base", (0,0,0),(.953,)*3,deep,48,26)
    fault=lambda l:.158*sin(3*l+.5)+.046*cos(9*l)
    globe_band("Inset gasket",lambda l:fault(l)-.195,lambda l:fault(l)+.195,
               .965,deep,segments=72,layers=5,smooth=False)
    globe_band("Turquoise mineral fault",lambda l:fault(l)-.11,lambda l:fault(l)+.11,
               .971,teal,segments=72,layers=5,smooth=False)
    for side in (-1,1):
        for j in range(8):
            def plate(t,u):
                lon=(j+u)*TAU/8 + .055*(1-2*u)+side*.34*t
                lower=fault(lon)+side*(.151+.055*cos(pi*u))
                lat=lower+(side*(1.34+.14*sin(pi*u))-lower)*t
                height=.977+.024*sin(pi*u)*sin(pi*t)
                return sphere_point(lon,lat,height)
            obj=patch("Obsidian bevelled plate",plate,7,5,armour[j%3],.04,smooth=False)
            if j%2==0:
                heading=(j+.5)*TAU/8 + side*.17
                axis=sphere_point(heading,side*.65)
                disk("Triangular amber bezel",axis,0,0,.206,.163,1.012,muted,3)
                disk("Inset amber lens",axis,.002,0,.155,.119,1.019,gold,3)
    for side in (-1,1):
        disk("Faceted pressure cap", Z*side,0,0,.24,.24,1.0,armour[1],12)


def crown():
    pearl = material("Crown · Rose pearl", "FCE7DA", .24, metal=.16, emission=.10, coat=.41)
    gold = material("Crown · Sculpted gold band", "DAA13A", .32, metal=.54)
    pale_gold = material("Crown · Gold lip", "F1CD7B", .27, metal=.42)
    shell = [material("Crown · Nacre "+str(i),c,.29,metal=.14,coat=.38)
             for i,c in enumerate(("F0CDCC","DDE6CD","F4DECF","C6DFD8"))]
    inlay = material("Crown · Blush inside", "D98FA0", .39, metal=.14, coat=.27)
    ball("Central pearl", (0,0,-.018), (.598,)*3,pearl,48,30)
    lower_lip=lambda lon:.286+.115*sin(lon)**6-.04*cos(6*lon)
    for side in (-1,1):
        for j in range(12):
            def petal(t,u):
                lon=(j+u)*TAU/12+.012*(1-2*u)
                spread=(.313+.232*sin(lon)**6-.075*cos(6*lon)) if side>0 else lower_lip(lon)
                lat=side*(spread+(1.569-spread)*t)
                radius=.965+.029*sin(pi*u)*cos(t*pi/2)
                return sphere_point(lon,lat,radius)
            obj=patch("Sculpted nacre petal",petal,17,8,shell[(j+side)%4],.104)
            obj.data.materials.append(inlay)
            thick=obj.modifiers[-1]
            thick.material_offset=1
            thick.material_offset_rim=1
    wave=lambda lon:-lower_lip(lon)-.042
    globe_band("Continuous scalloped gold crown belt", lambda l:wave(l)-.047,lambda l:wave(l)+.084,
               .999,gold,segments=108,layers=6)
    globe_band("Fine polished edge of crown",lambda l:wave(l)+.067,lambda l:wave(l)+.087,
               1.002,pale_gold,segments=108,layers=2)
    for i in range(4):
        lon=i*TAU/4+pi/4
        def hinge(t,u):
            return sphere_point(lon+(u-.5)*.177,-.45+t*.91,.93+.032*sin(pi*u))
        patch("Shell hinge pillar",hinge,12,7,shell[2],.080)


def build(scene):
    designs=(buoy,puffer,bowling,reef_stone,shell_spiral,octopus,pinball,jelly,trench,crown)
    for i,(name,fn) in enumerate(zip(BALL_NAMES,designs)):
        collection,root=assembly(scene,f"{i+1:02d} {name}",((i%5-2)*1.80, (1-i//5)*1.89, RADIUS))
        root["NominalDiameter"] = RADIUS*2
        root["AssetType"] = "World2 Ball"
        fn()
        bpy.context.view_layer.update()
        deps=bpy.context.evaluated_depsgraph_get()
        distance=0.0
        for o in collection.objects:
            if o.type=="MESH":
                evaluated=o.evaluated_get(deps)
                world=evaluated.matrix_world
                distance=max(distance,max(((world@v.co)-root.location).length for v in evaluated.data.vertices))
        root.scale=(RADIUS/distance,)*3
        root.location.z=0
        bpy.context.view_layer.update()
        bottom=min((o.matrix_world@Vector(co)).z for o in collection.objects
                   if o.type=="MESH" for co in o.bound_box)
        root.location.z=-bottom+.003
        root["ModelRadius"] = RADIUS
        print(f"{i+1:02d} {name} | {len(collection.objects)-1} editable meshes",flush=True)
