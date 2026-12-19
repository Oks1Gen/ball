"""Editable geometry for the Orbital Station egg set."""
import math

import bpy
from mathutils import Matrix, Vector


TAU = math.tau
NAMES = ("Probe", "Comet", "Saturn", "Jovian Storm", "Helios", "Eclipse")
SPACING = 4.65
FRONT = -math.pi / 2
Z = 2.46


def color(hex_color):
    channels = [int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4 for c in channels)


def material(name, hex_color, metallic=.18, roughness=.35, glow=0):
    mat = bpy.data.materials.new(name)
    rgba = (*color(hex_color), 1)
    mat.diffuse_color = rgba
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = rgba
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = roughness
    if glow:
        shader.inputs["Emission Color"].default_value = rgba
        shader.inputs["Emission Strength"].default_value = glow
    return mat


class Mesh:
    def __init__(self):
        self.vertices, self.faces, self.slots, self.ids, self.smooth = [], [], [], [], []

    def add(self, vertices, faces, mat, smooth=False):
        offset = len(self.vertices)
        if mat not in self.slots:
            self.slots.append(mat)
        slot = self.slots.index(mat)
        self.vertices.extend(vertices)
        self.faces.extend(tuple(offset + i for i in face) for face in faces)
        self.ids.extend([slot] * len(faces))
        self.smooth.extend([smooth] * len(faces))

    def grid(self, point, mat, rows, cols, closed=False, smooth=False, reverse=True):
        stride = cols if closed else cols + 1
        vertices = [point(i / rows, j / cols) for i in range(rows + 1) for j in range(stride)]
        faces = [(i * stride + j, i * stride + (j + 1) % stride,
                  (i + 1) * stride + (j + 1) % stride, (i + 1) * stride + j)
                 for i in range(rows) for j in range(cols)]
        self.add(vertices, [face[::-1] for face in faces] if reverse else faces, mat, smooth)

    def tube(self, points, width, mat, sides=5):
        vertices = []
        for i, point in enumerate(points):
            point = Vector(point)
            tangent = (Vector(points[min(i + 1, len(points) - 1)]) -
                       Vector(points[max(0, i - 1)])).normalized()
            axis = Vector((0, 0, 1)) if abs(tangent.z) < .92 else Vector((0, 1, 0))
            right = tangent.cross(axis).normalized()
            up = right.cross(tangent)
            radius = width(i / (len(points) - 1)) if callable(width) else width
            vertices.extend(point + radius * (right * math.cos(j * TAU / sides) +
                                               up * math.sin(j * TAU / sides)) for j in range(sides))
        faces = [(i*sides+j, (i+1)*sides+j, (i+1)*sides+(j+1)%sides, i*sides+(j+1)%sides)
                 for i in range(len(points)-1) for j in range(sides)]
        faces.extend([tuple(reversed(range(sides))), tuple(range(len(vertices)-sides, len(vertices)))])
        self.add(vertices, faces, mat, True)

    def radial(self, center, radii, mat, n=24, normal=None):
        direction = Vector(normal or (0, 0, 1)).normalized()
        axis = Vector((0, 0, 1)) if abs(direction.z) < .92 else Vector((0, 1, 0))
        right = direction.cross(axis).normalized()
        up = right.cross(direction)
        vertices = [Vector(center) + direction * height +
                    right * (rx * math.cos(i*TAU/n)) + up * (ry * math.sin(i*TAU/n))
                    for rx, ry, height in radii for i in range(n)]
        faces = [(k*n+i, k*n+(i+1)%n, (k+1)*n+(i+1)%n, (k+1)*n+i)
                 for k in range(len(radii)-1) for i in range(n)]
        faces.append(tuple(reversed(range(n))))
        faces.append(tuple(range(len(vertices)-n, len(vertices))))
        self.add(vertices, [face[::-1] for face in faces], mat)

    def shard(self, base, tip, width, mat, edge):
        base, tip = Vector(base), Vector(tip)
        axis = (tip-base).normalized()
        right = axis.cross(Vector((0, 0, 1))).normalized()
        up = right.cross(axis)
        rings = [(-.08, .68), (.26, 1), (.56, .53)]
        vertices = [base+(tip-base)*t+scale*width*(math.cos(i*TAU/5)*right+
                    math.sin(i*TAU/5)*up) for t,scale in rings for i in range(5)]
        vertices.append(tip)
        for j in range(5):
            faces = [(k*5+j, k*5+(j+1)%5, (k+1)*5+(j+1)%5, (k+1)*5+j) for k in range(2)]
            faces.append((10+j, 10+(j+1)%5, 15))
            self.add(vertices, [face[::-1] for face in faces], edge if j in (0, 3) else mat)
        self.add(vertices[:5], [tuple(range(5))], mat)

    def finish(self, name, collection, origin):
        if not self.faces:
            return None
        data = bpy.data.meshes.new(name)
        data.from_pydata(self.vertices, [], self.faces)
        data.update()
        for mat in self.slots:
            data.materials.append(mat)
        for face, slot, smooth in zip(data.polygons, self.ids, self.smooth):
            face.material_index, face.use_smooth = slot, smooth
        obj = bpy.data.objects.new(name, data)
        obj.location = origin
        collection.objects.link(obj)
        return obj


def egg(angle, t, offset=0, taper=1):
    radial = 1.47 * (1 - .20 * math.cos(t) * taper) * math.sin(t) + offset
    return Vector((radial * math.cos(angle), radial * math.sin(angle), Z + 2.19 * math.cos(t)))


def shell(mesh, mat, radius=0, low=.018, high=math.pi-.018):
    mesh.grid(lambda u, v: egg(v*TAU, low+(high-low)*u, radius), mat, 28, 48, True, True)
    for t, invert in ((low, False), (high, True)):
        points = [egg(j*TAU/48, t, radius) for j in range(48)]
        indices = tuple(range(48))
        mesh.add(points, [tuple(reversed(indices)) if invert else indices], mat)


def seam(mesh, mat, angle_t, margin=.025, width=.026, count=24):
    mesh.tube([egg(*angle_t(i/count), margin) for i in range(count+1)], width, mat)


def band(mesh, mat, low, high, offset=.018, segments=48):
    mesh.grid(lambda u,v: egg(v*TAU, low(v)+(high(v)-low(v))*u, offset), mat, 2, segments, True, True)


def sectors(mesh, left, right, low, high, mid, trim, depth=.10):
    mesh.grid(lambda u,v: egg(left(u)+(right(u)-left(u))*v, low+(high-low)*u,
                             depth * (.38+.62*math.sin(math.pi*v)**.44)),
              mid, 10, 7, False, True)
    for boundary in (left, right):
        seam(mesh, trim, lambda q: (boundary(q),low+(high-low)*q), depth*.45, .029, 16)


def mapped_star(mesh, a, t, span, mat, offset=.09):
    angles = [(0,1),(.26,.26),(1,0),(.26,-.26),(0,-1),(-.26,-.26),(-1,0),(-.26,.26)]
    ring = [egg(a+x*span,t+y*span*.68,offset) for x,y in angles]
    center = egg(a,t,offset+.014)
    mesh.add([center,*ring], [(0,i+1,(i+1)%8+1) for i in range(8)],mat)


def constellation(mesh, points, line, star, offset=.072):
    for (a0,t0),(a1,t1) in zip(points,points[1:]):
        seam(mesh,line,lambda q:(a0+(a1-a0)*q,t0+(t1-t0)*q),offset,.013,8)
    for i,(a,t) in enumerate(points):
        mapped_star(mesh,a,t,.080 if i in (0,len(points)-1) else .050,star,offset+.014)


def probe(m, fx):
    hull=material("Probe · cobalt ceramic","2459A7",.42)
    plates=material("Probe · pearl alloy","D8E9FC",.48)
    gunmetal=material("Probe · recessed metal","152944",.56)
    blue=material("Probe · cobalt vents","3769A6",.45)
    glass=material("Probe · lens glass","166977",.55,.18)
    mint=material("Probe · ion mint","53F4D6",.24,.24,1.05)
    shell(m,hull)
    for i in range(4):
        a = FRONT + TAU*i/4
        for lo,hi in ((.33,1.04),(1.94,2.77)):
            spread=lambda q: .38 + .17*math.sin(math.pi*q)
            sectors(m,lambda q:a-spread(q),lambda q:a+spread(q),lo,hi,plates,blue,.11)
        for sign in (-1,1):
            for h in (1.13,1.20,1.27):
                seam(m,gunmetal,lambda q:(a+sign*(.39+.12*q),h),.068,.022,6)
            seam(m,mint,lambda q:(a+sign*.52,1.79+.15*q),.077,.032,8)
        constellation(m,[(a-.16,.52),(a+.05,.62),(a-.06,.75),(a+.13,.84)],
                      blue,glass,.128)
    for a in (FRONT, FRONT + math.pi):
        p=egg(a,1.54)
        n=(math.cos(a),math.sin(a),0)
        m.radial(p,[(.81,.81,-.15),(.81,.81,.04),(.71,.71,.22)],gunmetal,32,n)
        m.radial(p,[(.70,.70,.18),(.66,.66,.28),(.56,.56,.31)],plates,32,n)
        m.radial(p,[(.554,.554,.302),(.49,.49,.31),(.49,.49,.33)],mint,32,n)
        m.radial(p,[(.48,.48,.335),(.42,.42,.43),(.23,.23,.49)],glass,32,n)
        for i in range(3):
            angle=2.1+i*.36
            start=p+Vector((.32*math.cos(angle),0,.32*math.sin(angle)))+Vector(n)*.491
            end=p+Vector((.35*math.cos(angle+.19),0,.35*math.sin(angle+.19)))+Vector(n)*.491
            m.tube([start,end],.018,mint,5)
        for j in range(8):
            phase=j*TAU/8
            pin=p+Vector((.632*math.cos(phase),0,.632*math.sin(phase)))
            m.radial(pin,[(.045,.045,.244),(.035,.035,.267)],gunmetal,6,n)
    for a in (0,math.pi):
        for step in range(3):
            t=1.38+step*.18
            p=egg(a,t,.04)
            n=(math.cos(a),math.sin(a),0)
            m.radial(p,[(.38,.235,-.10),(.36,.22,.21),(.28,.155,.33)],gunmetal,8,n)
            m.radial(p,[(.24,.12,.333),(.20,.095,.35)],mint if step==1 else plates,8,n)


def comet(m, fx):
    ice=material("Comet · glacier blue","287FBB",.36)
    frost=material("Comet · cut frost","5CC0E5",.31,.27)
    pale=material("Comet · white ice edges","C4F6F9",.22,.25,.26)
    slate=material("Comet · meteorite","1E3156",.22,.49)
    seam_glow=material("Comet · cyan stress fractures","2DE9FF",.2,.27,2.4)
    shell(m,ice)
    for i in range(6):
        a=FRONT+i*TAU/6
        left=lambda q:a-.30-.21*math.sin(math.pi*q)+.38*q
        right=lambda q:a+.27+.16*math.sin(math.pi*q)+.38*q
        sectors(m,left,right,.44,2.62,frost,ice,.07)
        path=[(a-.20,.63),(a+.07,.99),(a-.11,1.24),(a+.18,1.47),(a+.02,1.80),(a+.23,2.09)]
        for (u,s),(v,t) in zip(path,path[1:]):
            seam(m,slate,lambda q:(u+(v-u)*q,s+(t-s)*q),.058,.039,8)
            seam(m,seam_glow,lambda q:(u+(v-u)*q,s+(t-s)*q),.092,.025,8)
    for a,t,tip,width in [
        (-.75,1.25,(2.43,-.65,4.52),.45),(-.43,.93,(1.98,-.10,5.06),.52),
        (.14,1.44,(2.32,.68,4.27),.37),(.88,.77,(1.51,1.21,4.78),.39),
        (2.12,1.51,(-1.04,1.86,3.8),.24)
    ]:
        m.shard(egg(a,t,-.18),tip,width,frost,pale)
    for a in (FRONT-.42, FRONT+math.pi-.42):
        p=egg(a,2.04,-.24)
        n=Vector((math.cos(a),math.sin(a),-.2))
        m.radial(p,[(.81,.63,-.18),(.82,.66,.11),(.65,.55,.31),(.42,.38,.38)],slate,9,n)
        for q in range(3):
            m.shard(p+n*.13+Vector((0,0,(q-1)*.19)),p+n*(.50-q*.04)+Vector((.14,0,q*.18-.05)),.14,frost,seam_glow)


def saturn(m, fx):
    pearl=material("Saturn · champagne stone","E9C898",.34)
    gold=material("Saturn · spun gold","BE793D",.53)
    dark=material("Saturn · ring division","653E35",.48)
    light=material("Saturn · champagne fire","FFD38A",.31,.30,1.15)
    pale=material("Saturn · silvery sand","FFE2B4",.38)
    shell(m,pearl)
    for j,(at,thick,mat) in enumerate(((.70,.17,pale),(.97,.10,gold),(1.22,.21,pale),
                                      (1.59,.18,gold),(1.93,.11,dark),(2.12,.22,gold),(2.48,.09,pale))):
        phase = lambda v: .030*math.sin(TAU*v*3+j*.8)+.035*math.cos(TAU*v+j*.35)
        band(m,mat,lambda v:at+phase(v),lambda v:at+phase(v)+thick,.027+j*.003)
    tilt=Matrix.Rotation(math.radians(-18),3,"Y") @ Matrix.Rotation(math.radians(12),3,"X")
    def ring(a,r,z):
        return tilt @ Vector((r*math.cos(a),r*math.sin(a),z)) + Vector((0,0,Z))
    profile=[(1.72,1.81,-.025,dark),(1.81,1.98,.005,pale),(1.98,2.07,.037,dark),
             (2.07,2.32,.070,gold),(2.32,2.41,.054,light),(2.41,2.52,.012,pale)]
    for r0,r1,h,mat in profile:
        for sign in (1,-1):
            m.grid(lambda u,v:ring(v*TAU,r0+(r1-r0)*u,h+sign*.035),mat,1,80,True,reverse=sign>0)
    for r,mat,w in ((1.73,dark,.034),(2.07,gold,.024),(2.514,gold,.052)):
        m.tube([ring(i*TAU/80,r,.021) for i in range(81)],w,mat,6)
    for i in range(16):
        a=i*TAU/16
        m.tube([ring(a+d,2.26,.117) for d in (-.023,0,.023)],.022,pale)
    for i in range(4):
        a=FRONT+i*TAU/4
        constellation(m,[(a-.22,.48),(a+.03,.61),(a+.24,.76)],gold,light)
    for a,r,scale in ((-.36,2.82,.21),(2.78,2.67,.147)):
        p=ring(a,r,.34)
        fx.radial(p,[(.015,.015,-scale),(scale*.78,scale*.78,-scale*.59),(scale,scale,0),
                     (scale*.73,scale*.73,scale*.67),(.018,.018,scale)],pale,10)


def jovian(m, fx):
    cream=material("Jovian Storm · cream cloud","E8B28B",.22,.39)
    ivory=material("Jovian Storm · high cloud","FFD8A8",.22,.32)
    clay=material("Jovian Storm · copper cloud","B9614F",.27)
    red=material("Jovian Storm · cyclones","EA694E",.26)
    maroon=material("Jovian Storm · deep atmosphere","662B42",.31)
    spark=material("Jovian Storm · storm eye","FF9C65",.22,.27,1.32)
    shell(m,cream)
    for j,(at,width,mat) in enumerate(((.47,.16,ivory),(.69,.17,clay),(.91,.17,ivory),
                                       (1.13,.30,clay),(1.46,.22,maroon),(1.72,.24,red),
                                       (1.98,.16,ivory),(2.21,.16,clay),(2.38,.13,maroon),(2.53,.1,ivory))):
        phase=lambda v:.050*math.sin(v*TAU*3+j*.65)+.035*math.cos(v*TAU*5+j)
        band(m,mat,lambda v:at+phase(v),lambda v:at+phase(v)+width,.028+j*.003)
    for a in (FRONT, FRONT+math.pi):
        def vortex(q,scale):
            return egg(a+.60*scale*math.cos(q),1.52+.245*scale*math.sin(q)-.10*scale*math.cos(q),
                       .090+(1-scale)*.038)
        for s,w,mat in ((1.06,.068,maroon),(.91,.059,spark),(.75,.053,red),(.58,.051,clay)):
            m.tube([vortex(i*TAU/40,s) for i in range(41)],w,mat)
        for s0,s1,mat in ((.0,.62,red),(.62,.85,maroon),(.85,1.02,clay)):
            m.grid(lambda u,v:vortex(v*TAU,max(.009,s0+(s1-s0)*u)),mat,4,36,True,True,reverse=False)
        m.tube([vortex(i*.185,.81-i*.018) for i in range(32)],.037,spark)
        m.tube([vortex(1.86+i*.131,.80-i*.019) for i in range(23)],.024,ivory)
    for j in range(9):
        start=j*TAU/9
        seam(m,ivory,lambda q:(start+.31*q,1.95+.045*math.sin(start+q*3)),.105,
             lambda q:.012+.028*math.sin(q*math.pi),14)


def helios(m, fx):
    core=material("Helios · honey plasma","D86121",.30,.31,.52)
    bright=material("Helios · plasma edge","FF9838",.26,.25,2.60)
    bronze=material("Helios · scorched bronze","A7562D",.63,.37)
    dark=material("Helios · graphite iridium","242946",.63,.32)
    black=material("Helios · blue-black channels","13152C",.52,.36)
    shell(m,core,-.13,.19,math.pi-.19)
    for i in range(6):
        a=FRONT-.51+i*TAU/6
        center=lambda q: a+.27*math.sin((q-.10)*math.pi)
        width=lambda q: .13+.17*math.sin(q*math.pi)
        sectors(m,lambda q:center(q)-width(q),lambda q:center(q)+width(q),.24,2.89,dark,bronze,.33)
        seam(m,black,lambda q:(center(q),.24+2.65*q),.349,.072,28)
        for lo,hi in ((.39,.90),(2.19,2.78)):
            seam(m,bright,lambda q:(center((lo+(hi-lo)*q-.24)/2.65),lo+(hi-lo)*q),.368,
                 lambda q:.016+.019*math.sin(q*math.pi),15)
        for h in (1.23,1.46,1.69,1.92):
            c=h/2.65-.24/2.65
            seam(m,bronze,lambda q:(center(c)-width(c)*.67 + 1.34*width(c)*q,h+.028*math.sin(q*math.pi)),.305,.044,8)
        for j in range(2):
            t0=1.04+j*.88
            start=center(.4)+.17
            def arc_height(q):
                return t0+(.20 if j else -.24)*math.sin(q*math.pi)+.025*math.sin(q*math.pi*4+.4*i)
            seam(fx,bright,lambda q:(start+.66*q,arc_height(q)),.018,
                 lambda q:.012+.025*math.sin(q*math.pi),20)
            seam(fx,bright,lambda q:(start+.29+.26*q,arc_height(.29/.66)+(.15 if j else -.17)*q),
                 .012,lambda q:.006+.011*(1-q),8)
    for z,sign in ((Z+1.93,1),(Z-1.93,-1)):
        p=(0,0,z)
        n=(0,0,sign)
        m.radial(p,[(.65,.65,-.08),(.61,.61,.12),(.45,.45,.25),(.35,.35,.27)],bronze,12,n)
        m.radial(p,[(.32,.32,.271),(.25,.25,.30),(.21,.21,.33)],dark,12,n)
        m.radial(p,[(.16,.16,.333),(.11,.11,.375)],bright,12,n)


def eclipse(m, fx):
    shade=material("Eclipse · shadow enamel","22274C",.52,.31)
    rim=material("Eclipse · twilight alloy","4E5AA3",.51)
    backing=material("Eclipse · deep seam","12152A",.4)
    gold=material("Eclipse · hidden star","FFDCAD",.23,.29,2.20)
    violet=material("Eclipse · lavender inlay","979DFF",.28,.29,.94)
    blue=material("Eclipse · dim constellation","5563AD",.39,.38,.14)
    def boundary(a):
        return 1.55+.47*math.cos(a)+.11*math.sin(a*2)
    def shell_half(u,v,top):
        a = v*TAU
        seam_t = boundary(a) + (-.045 if top else .047)
        t = .015+(seam_t-.015)*u if top else seam_t+(math.pi-.018-seam_t)*u
        p=egg(a,t,.05 if top else -.005)
        return p+Vector((.062,0,.028)) if top else p
    for top,mat in ((True,shade),(False,rim)):
        m.grid(lambda u,v:shell_half(u,v,top),mat,23,56,True,True)
        m.tube([shell_half(1 if top else 0,i/64,top) for i in range(65)],.029,backing)
        pole=[shell_half(0 if top else 1,i/56,top) for i in range(56)]
        indices=tuple(range(56))
        m.add(pole,[indices if top else indices[::-1]],mat)
    band(m,backing,lambda v:boundary(v*TAU)-.08,lambda v:boundary(v*TAU)+.09,-.035,64)
    for i in range(2):
        a0=FRONT-.87+i*math.pi
        seam(m,gold,lambda q:(a0+1.74*q,boundary(a0+1.74*q)),.025,
             lambda q:.014+.070*math.sin(q*math.pi)**.64,38)
    for i in range(4):
        a=FRONT+.46+i*TAU/4
        pts=[(a-.28,.52),(a+.05,.69),(a-.07,.88),(a+.26,1.0)]
        first=len(m.vertices)
        constellation(m,pts,blue,violet,.063)
        mapped_star(m,a+.04,.67,.113,violet,.081)
        for j in range(first,len(m.vertices)):
            m.vertices[j]+=Vector((.062,0,.028))
        pts=[(a-.27,2.26),(a+.03,2.43),(a+.28,2.62)]
        constellation(m,pts,blue,violet,.016)
    p=Vector((1.13,-1.23,2.77))
    fx.radial(p,[(.03,.03,-.52),(.42,.42,-.34),(.57,.57,-.07),(.55,.55,.12),(.32,.32,.42),
                 (.022,.022,.51)],shade,18,(.42,-.91,0))
    fx.tube([p+Vector((.49*math.cos(.36+i*.077),.29,.49*math.sin(.36+i*.077)))
             for i in range(23)],.024,rim)


def build():
    if bpy.data.scenes.get("Orbital Eggs · Detail") is not None:
        raise RuntimeError("The Orbital Eggs detail scene already exists.")
    scene=bpy.data.scenes.new("Orbital Eggs · Detail")
    scenes=[]
    for i, (name, builder) in enumerate(zip(NAMES, (probe,comet,saturn,jovian,helios,eclipse))):
        collection=bpy.data.collections.new(name)
        scene.collection.children.link(collection)
        model, fx = Mesh(), Mesh()
        builder(model,fx)
        origin=((i-2.5)*SPACING,0,0)
        model.finish(name+" · Shell",collection,origin)
        fx.finish(name+" · Effect accents",collection,origin)
        scenes.append(collection)
    return scene,scenes


if __name__ == "__main__":
    scene, collections = build()
    bpy.context.window.scene = scene
