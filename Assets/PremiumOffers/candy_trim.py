"""Bake the Candy Conveyor trim in lane space. Run with Blender --background."""
import sys
from math import cos, sin, tau, pi
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).parent))
from pack_models import axis, material, pack, surface


def bake(name):
    pack(name, list(bpy.context.scene.objects), axis, axis)
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mesh(name, points, faces, shades, smooth=True):
    palette = list(dict.fromkeys(shades))
    surface(name, [(x, -z, y) for x, y, z in points], faces,
            [material(col, col) for col in palette], [palette.index(c) for c in shades], smooth)


vanilla, caramel, honey = 'fff6db', 'd77724', 'ffbe43'
cherry, berry, cocoa = 'ff235c', 'a41849', '641f43'
mint, lime, orange = '14d7cc', '98f55c', 'ff832d'


def lathe(origin, profile, colors, n=20, direction=(0, 1, 0), twist=0, stripes=0):
    """Rings (height, radius), wound around the local axis, with optional twisted bands."""
    up = Vector(direction).normalized()
    right = up.orthogonal().normalized()
    front = up.cross(right)
    pts, faces, shades = [], [], []
    for j, (h, r) in enumerate(profile):
        for i in range(n):
            angle = tau*i/n + twist*(j/(len(profile)-1))
            pts.append(Vector(origin) + h*up + r*(cos(angle)*right + sin(angle)*front))
            if j:
                a, b = (j-1)*n+i, (j-1)*n+(i+1)%n
                faces.append((a, b, b+n, a+n))
                shades.append(colors[(i*stripes//n if stripes else j-1) % len(colors)])
    for end, reverse in [(0, True), (len(profile)-1, False)]:
        ring = list(range(n*end, n*(end+1)))
        faces.append(ring[::-1] if reverse else ring)
        shades.append(colors[0 if reverse else -1])
    mesh('Sugar lathe', pts, faces, shades)


def drop(p, r, color, height=1, n=10):
    lathe(p, [(h*height*r, d*r) for h, d in
              [(-.96,.28),(-.58,.82),(0,1),(.58,.82),(.96,.28)]], [color], n)


def mint_disk(p, r, shade, horizontal=False):
    # Six uninterrupted ribbons on each face, including the bevel.
    direction = (0,1,0) if horizontal else (0,0,1)
    depth = .014 if horizontal else .23*r
    profile = [(-1,.055),(-.99,.38),(-.93,.7),(-.78,.91),(-.43,.98),(0,1),
               (.43,.98),(.78,.91),(.93,.7),(.99,.38),(1,.055)]
    lathe(p, [(z*depth, x*r) for z,x in profile], [vanilla, shade], 36, direction, 2.45, 12)


def ink(outline, shade, y=.012):
    # All marks are coplanar within a single print layer and face upwards.
    area = sum(x*w-z*u for (x,z),(u,w) in zip(outline, outline[1:] + outline[:1]))
    if area > 0:
        outline = outline[::-1]
    mesh('Enamel print', [(x,y,z) for x,z in outline], [list(range(len(outline)))], [shade], False)


def pitch():
    lathe((0,0,0), [(0,1.64),(.017,1.64),(.022,1.54),(.026,1.48),(.029,1.32)],
          [cocoa, honey, vanilla, berry], 48)
    mint_disk((0,.042,0), 1.24, cherry, True)
    for s in (-1,1):
        for i in range(3):
            z = (i-1)*.49
            tip = 2.86 - abs(i-1)*.21
            ink([(s*1.27,z*.6),(s*tip,z-.32),(s*(tip-.17),z),(s*tip,z+.32)],
                [honey, vanilla, orange][i], .015+i*.003)
        for z in (-8.4,8.4):
            for j in range(3):
                base = z+(j-1)*.66
                ink([(s*2.35,base-.42),(s*3.35,base-.10),(s*3.35,base+.24),
                     (s*2.35,base-.22)], [vanilla,honey,'f75286'][j])
        for i in range(18):
            z = -14.5 + i*1.71
            if abs(z)<1 or abs(abs(z)-8.4)<1.55:
                continue
            for k in range(2):
                x, b = s*(3.25-.46*k), z+.55*k
                a = (i*2.4+k*1.7)*s
                ink([(x+u*cos(a)-v*sin(a), b+u*sin(a)+v*cos(a))
                     for u,v in [(-.15,-.055),(.15,-.055),(.15,.055),(-.15,.055)]],
                    [honey,'ff6c92',mint,vanilla][(i+k)%4])
    bake('CandyPitch')


def factory():
    # Pair of wafer chimneys with spiral candy flues and glazed ferrules.
    for s in (-1,1):
        x, z = 3.43*s, -17.51
        shade = mint if s==1 else cherry
        p = (x,0,z)
        lathe(p, [(.295,.66),(2.32,.66),(2.45,.76),(2.67,.76),(2.76,.62),
                  (4.28,.62),(4.36,.71),(4.57,.71),(4.68,.54)],
              [berry,caramel,honey,vanilla,'e89038',caramel,honey,vanilla], 16)
        # A single surface for the diamond lattice avoids intersecting sleeves.
        points, facets, colors = [], [], []
        for j in range(17):
            for i in range(32):
                a = tau*i/32
                points.append((x+.631*cos(a), 2.73+j*.1, z-.631*sin(a)))
                if j:
                    u,v = (j-1)*32+i, (j-1)*32+(i+1)%32
                    facets.append((u,v,v+32,u+32))
                    colors.append('ffca69' if (i+j)%6==0 or (i-j)%6==0 else 'df8433')
        mesh('Baked wafer', points, facets, colors)
        lathe(p, [(4.6+i*.16,.445) for i in range(15)], [shade,vanilla], 24, twist=s*3.6, stripes=8)
        lathe(p, [(6.70,.47),(6.79,.58),(7.02,.58),(7.08,.54),(7.09,.39)],
              [caramel,honey,vanilla,cocoa], 16)
        drop((x,7.14,z),.39,shade)
        # A peppermint rosette faces the player at the syrup inlet.
        lathe((x,4.27,z),[(.35,.49),(.61,.8),(.83,.79),(.91,.70)],
              [berry,honey,caramel],24,(0,0,1))
        mint_disk((x,4.27,z+.92),.69,shade)
        for j in range(3):
            drop((x+s*(j-1)*.33,2.52,-16.78),.145,[cherry,mint,honey][j])

    p = (0,0,-17.64)
    lathe(p, [(3.20,1.59),(3.40,1.59),(3.49,1.55),(3.61,1.52)],
          [cherry,vanilla,honey],32)
    lathe(p, [(7.13,1.25),(7.23,1.44),(7.43,1.46),(7.50,1.34),
              (7.72,1.06),(7.86,.68),(7.93,.37)],
          [caramel,honey,berry,cherry,vanilla,vanilla],32)
    for j in range(16):
        a = tau*j/16
        drop((1.28*cos(a),7.52,p[2]+1.28*sin(a)),.154,vanilla,1.2 if j%2 else .85,8)
    drop((0,8.12,p[2]),.47,cherry,1,16)
    lathe((0,8.49,p[2]),[(0,.063),(.56,.04)],[cocoa],8,(.44,1,0))
    lathe((.06,8.61,p[2]),[(0,.025),(.28,.155),(.62,.016)],[lime],8,(-1,.38,0))
    bake('CandyChimneys')


def arch():
    # A swept tube across one belt. The feet sit outside the moving wrappers.
    path = [(-.68,.02),(-.68,.58),(-.68,1.04)]
    path += [(-.68*cos(i*pi/12),1.04+.57*sin(i*pi/12)) for i in range(1,13)]
    path += [(.68,.58),(.68,.02)]
    pts, faces, shades = [], [], []
    for j,(x,y) in enumerate(path):
        dx,dy = Vector(path[min(j+1,len(path)-1)])-Vector(path[max(0,j-1)])
        length = (dx*dx+dy*dy)**.5
        for i in range(10):
            a = tau*i/10
            pts.append((x+.116*dy*cos(a)/length,y-.116*dx*cos(a)/length,.116*sin(a)))
            if j:
                u,v = (j-1)*10+i, (j-1)*10+(i+1)%10
                faces.append((u,u+10,v+10,v))
                shades.append(cherry if j%2 else vanilla)
    mesh('Candy cane',pts,faces,shades)
    for x in (-.68,.68):
        lathe((x,0,0), [(-.02,.128),(.41,.128),(.50,.12),(.8,.12),(.85,.15),(.96,.15)],
              [berry,honey,caramel,honey,vanilla],12)
    lathe((0,0,0),[(1.55,.18),(1.72,.23),(1.79,.23)],[caramel,honey],12)
    drop((0,1.84,0),.21,mint,1.2)
    bake('CandyArch')


def gumballs():
    # Unit diameter in lane space. Keep the markings on the same rotating mesh.
    rings = 16
    ball = [(-.5*cos(pi*j/rings), .5*sin(pi*j/rings)) for j in range(1, rings)]
    ball = [(-.5, .012), *ball, (.5, .012)]
    for flavor, shades, twist in [
        ('Raspberry', ['ed1455', 'ed1455', 'ff5995', vanilla], 3.4),
        ('Citrus', ['ff6416', 'ff9b19', 'ffe345', 'ffe345'], -3.1)
    ]:
        lathe((0,0,0), ball, shades, 32, twist=twist, stripes=16)
        bake('Gumball' + flavor)

    # Star-shaped sugar inlays follow the curvature, including at the poles.
    lathe((0,0,0), ball, ['00bcca'], 24)
    for axis_index in range(3):
        for side in (-1, 1):
            normal = Vector([side if k == axis_index else 0 for k in range(3)])
            right = normal.orthogonal().normalized()
            up = normal.cross(right)
            pts, faces = [normal*.516], []
            # Subdivide each ray so the chords never sink through the shell.
            for ring, scale in enumerate((.5, 1, 1)):
                for i in range(10):
                    angle = tau*i/10 + pi/2
                    radius = (.225 if i%2 == 0 else .109)*scale
                    depth = (.515, .512, .48)[ring]
                    pts.append(normal*(depth**2-radius**2)**.5 +
                               (right*cos(angle)+up*sin(angle))*radius)
                    u, v = 1+10*ring+i, 1+10*ring+(i+1)%10
                    faces.append((0,u,v) if not ring else (u-10,u,v,v-10))
            mesh('Vanilla star', pts, faces, [vanilla]*len(faces))
    bake('GumballStar')

    # Blueberry glaze, a scalloped icing edge and two rows of sugar strands.
    lathe((0,0,0), ball, ['7132cd'], 24)
    pts, faces, shades = [], [], []
    for j in range(9):
        for i in range(32):
            a = tau*i/32
            edge = .12+.125*cos(8*a)
            b = edge+(pi/2-.022-edge)*j/8
            pts.append((.508*cos(b)*cos(a), .508*sin(b), -.508*cos(b)*sin(a)))
            if j:
                u, v = (j-1)*32+i, (j-1)*32+(i+1)%32
                faces.append((u,v,v+32,u+32))
                shades.append(vanilla if j == 1 else 'ff74c4')
    faces.append(tuple(range(256,288)))
    shades.append('ff74c4')
    mesh('Berry icing', pts, faces, shades)
    for j, b in enumerate((.52, .98, -.47, -1.02)):
        for i in range(8 if j%2==0 else 4):
            a = tau*(i+.33*j)/(8 if j%2==0 else 4)
            normal = Vector((cos(b)*cos(a), sin(b), -cos(b)*sin(a)))
            tangent = Vector((-sin(a), 0, -cos(a)))
            direction = (tangent + (-1)**i*.76*normal.cross(tangent)).normalized()
            lathe(normal*(.508 if b>0 else .498), [(-.072,.014),(-.052,.031),(.052,.031),(.072,.014)],
                  [[mint, vanilla, 'ffdb2e', cherry][(i+j)%4]], 6, direction)
    bake('GumballBerry')


if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    gumballs()
    if '--gumballs-only' in sys.argv:
        sys.exit(0)
    pitch()
    factory()
    arch()
    mint_disk((0,0,0), .86, cherry)
    bake('CandyWheel')
