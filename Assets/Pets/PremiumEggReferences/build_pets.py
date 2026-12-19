"""Build the six approved BALL pet turnarounds as editable Blender assets."""

import json
import math
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "Assets" / "PremiumOffers"))
from pack_models import pack  # noqa: E402


TAU = math.tau
SIDE = (-1, 1)
PALETTES = {
    "HelioGriffin": ("F4A328", "FFF1BE", "127876", "FFBE3F", "FFE07B"),
    "CitrinePangolin": ("D77024", "FFE3B1", "8436BC", "FFA72C", "FFD968"),
    "MoonlaceSeaBunny": ("C9C4F1", "FFF1E9", "6839BA", "A48AE8", "76E5F6"),
    "TideglassOtter": ("168A9F", "E4FCF4", "733DC3", "35B9C9", "8DF9FF"),
    "UmbraFennec": ("312263", "C9B7FB", "D79B30", "7945C6", "E193FF"),
    "PulsarBeetle": ("222358", "8E46D6", "E850C1", "4F2C97", "44E8FF"),
}
SELECTED = set(sys.argv[sys.argv.index("--") + 1 :]) if "--" in sys.argv else set()


def tint(hex_color):
    channels = [int(hex_color[i:i+2], 16) / 255 for i in (0, 2, 4)]
    return tuple(n / 12.92 if n <= .04045 else ((n + .055) / 1.055) ** 2.4 for n in channels)


def material(name, hex_color, rough=.35, metal=0, emission=0):
    mat = bpy.data.materials.new(name)
    rgba = (*tint(hex_color), 1)
    mat.diffuse_color = rgba
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = rgba
    shader.inputs["Roughness"].default_value = rough
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Coat Weight"].default_value = .25
    shader.inputs["Emission Color"].default_value = rgba
    shader.inputs["Emission Strength"].default_value = emission
    return mat


class Pet:
    def __init__(self, id):
        body, mask, iris, trim, glow = PALETTES[id]
        self.root = bpy.data.objects.new(id, None)
        bpy.context.scene.collection.objects.link(self.root)
        self.root.empty_display_size = .25
        self.groups = {"Body": [], "Glow": [], "Aura": []}
        self.body = material("Satin body", body, .29)
        self.mask = material("Face mask", mask, .38)
        self.iris = material("Iris enamel", iris, .21)
        self.trim = material("Colored trim", trim, .28, .12)
        self.dark = material("Muzzle ink", "1A1534", .36)
        self.pupil = material("Deep eye glass", "0C0D20", .16)
        self.eye_rim = material("Iris catch rim", "F2ECFF", .27)
        self.white = material("Catchlight", "FFFFFF", .24)
        self.glow = material("Luminous inlay", glow, .26, .08, .9)
        self.aura = material("Aura bright", glow, .23, .02, 2.4)
        self.secondary = material("Aura cool edge", trim, .23, .02, 1.65)

    def adopt(self, obj, name, shade, group):
        obj.name = name
        obj.data.materials.append(shade)
        obj.parent = self.root
        self.groups[group].append(obj)
        return obj

    def block(self, name, at, size, shade, bevel=.075, group="Body"):
        bpy.ops.mesh.primitive_cube_add(size=1, location=at)
        obj = bpy.context.object
        obj.scale = size
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        edge = obj.modifiers.new("Soft molded edges", "BEVEL")
        edge.width, edge.segments = bevel, 3
        edge.harden_normals = True
        obj.modifiers.new("Plane-weighted normals", "WEIGHTED_NORMAL")
        return self.adopt(obj, name, shade, group)

    def ball(self, name, at, axes, shade, group="Body", angle=0, axis="Y"):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=8, radius=1, location=at)
        obj = bpy.context.object
        obj.scale = axes
        obj.rotation_euler["XYZ".index(axis)] = angle
        for face in obj.data.polygons:
            face.use_smooth = True
        return self.adopt(obj, name, shade, group)

    def path(self, name, points, radius, shade, group="Body", sides=7, taper=None):
        points = list(map(Vector, points))
        verts, faces = [], []
        for i, point in enumerate(points):
            tangent = (points[min(i+1, len(points)-1)] - points[max(i-1, 0)]).normalized()
            direction = tangent.cross(Vector((0, 0, 1)))
            if direction.length < .02:
                direction = tangent.cross(Vector((0, 1, 0)))
            direction.normalize()
            companion = tangent.cross(direction)
            weight = taper(i / (len(points)-1)) if taper else 1
            for j in range(sides):
                a = j * TAU / sides
                verts.append(point + (direction * math.cos(a) + companion * math.sin(a)) * radius * weight)
        for i in range(len(points) - 1):
            for j in range(sides):
                a = i * sides + j
                b = i * sides + (j + 1) % sides
                faces.append((a, b, b + sides, a + sides))
        faces.extend([tuple(reversed(range(sides))), tuple(range(len(verts)-sides, len(verts)))])
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        mesh.update()
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        for poly in mesh.polygons:
            poly.use_smooth = True
        return self.adopt(obj, name, shade, group)

    def ray(self, name, at, size, shade=None, group="Aura"):
        x, y, z = at
        vertices = [(x+size*.67,y,z), (x,y,z+size), (x-size*.67,y,z),
                    (x,y,z-size), (x,y-size*.29,z), (x,y+size*.29,z)]
        faces = [(4,(i+1)%4,i) for i in range(4)] + [(5,i,(i+1)%4) for i in range(4)]
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(vertices, [], faces)
        mesh.update()
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        return self.adopt(obj, name, shade or self.aura, group)

    def relief(self, name, outline, front, depth, shade, bevel):
        size = len(outline)
        vertices = [(x,y,z) for y in (front, front+depth) for x,z in outline]
        faces = [tuple(range(size)), tuple(reversed(range(size,2*size)))]
        faces += [(i,i+size,(i+1)%size+size,(i+1)%size) for i in range(size)]
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(vertices, [], faces)
        mesh.update()
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        edge = obj.modifiers.new("Soft contour", "BEVEL")
        edge.width, edge.segments = bevel, 3
        edge.harden_normals = True
        obj.modifiers.new("Weighted contour normals", "WEIGHTED_NORMAL")
        return self.adopt(obj, name, shade, "Body")

    def face_mask(self):
        curves = [
            ((0,.423),(.13,.423),(.41,.423),(.54,.426)),
            ((.54,.426),(.66,.426),(.70,.483),(.70,.588)),
            ((.70,.588),(.735,.922),(.73,1.35),(.445,1.43)),
            ((.445,1.43),(.267,1.47),(.104,1.398),(0,1.27)),
        ]
        half = []
        for a,b,c,d in curves:
            for i in range(13):
                t = i / 13
                u = 1 - t
                half.append(tuple(u**3*a[j]+3*u*u*t*b[j]+3*u*t*t*c[j]+t**3*d[j] for j in (0,1)))
        outline = half + [(0,1.27)] + [(-x,z) for x,z in reversed(half[1:])]
        self.relief("Rounded BALL face mask", outline, -.948, .089, self.mask, .026)

    def ring(self, name, radius, height, pitch, start, sweep, shade, thickness=.026, flat=False):
        points = []
        for j in range(53):
            a = start + sweep * j / 52
            if flat:
                points.append((radius*math.cos(a), radius*.88*math.sin(a), height + pitch*math.sin(a)))
            else:
                points.append((radius*math.cos(a), .40 + pitch*math.sin(a), height + radius*math.sin(a)))
        return self.path(name, points, thickness, shade, "Aura", taper=lambda t: .18+.82*math.sin(math.pi*t)**.40)

    def face(self, nose=True, feet=True):
        self.block("1.8-stud combined body", (0, 0, 1.06), (1.8, 1.8, 1.8), self.body, .095)
        self.face_mask()
        for s in SIDE:
            self.ball("Fine eye rim", (s*.375,-.948,1.03), (.235,.059,.258), self.eye_rim)
            self.ball("Colored iris", (s*.375,-.980,1.035), (.218,.071,.239), self.iris)
            self.ball("Glass pupil", (s*.375,-1.029,1.068), (.168,.056,.182), self.pupil)
            self.ball("Primary catchlight", (s*.375-.057,-1.079,1.158), (.062,.020,.064), self.white)
            self.ball("Secondary catchlight", (s*.375+.071,-1.080,1.010), (.023,.013,.024), self.white)
            if feet:
                for y in (-.58,.58):
                    self.ball("Short paw", (s*.57,y,.145), (.205,.245,.144), self.trim)
        if nose:
            self.ball("Tiny nose", (0,-.975,.829), (.080,.067,.042), self.dark)
            for s in SIDE:
                self.path("Mouth", [(0,-.983,.798),(s*.047,-.996,.750),(s*.100,-.985,.774)], .014, self.dark)

    def stars(self, positions):
        for i, (x, y, z) in enumerate(positions):
            self.ray("Aura spark", (x,y,z), .066+.023*(i%3), self.aura if i%2 else self.secondary)


def griffin(p):
    p.face(nose=False)
    honey = material("Hot amber", "EF781B", .23, .12)
    cream = material("Cream flight feathers", "FFE49D", .34)
    p.ball("Small hooked beak", (0,-.990,.827), (.115,.115,.086), honey)
    p.path("Beak seam", [(-.079,-1.079,.801),(0,-1.101,.791),(.072,-1.064,.805)], .010, p.dark)
    for i in range(-2,3):
        p.ball("Sun crest feather", (i*.223,-.19,2.035+.13*(2-abs(i))), (.144,.182,.34-.028*abs(i)),
               honey if i%2 else p.trim, angle=i*.31)
        tip = (i*.31, -.195, 2.32+.14*(2-abs(i)))
        p.ball("Sun crest luminous tip", tip, (.049,.060,.084), p.glow, "Glow", angle=i*.31)
    for s in SIDE:
        p.ball("Wing shoulder", (s*.905,-.03,1.04), (.245,.42,.26), honey, angle=s*.43)
        for i in range(3):
            p.ball("Layered primary feather", (s*(1.025+.075*i),.03+.21*i,.81+.09*i), (.37,.132,.115),
                   cream if i!=1 else p.trim, angle=s*(.39-.12*i))
            p.ball("Sunlit wing tip", (s*(1.323+.080*i),.055+.21*i,.644+.127*i), (.087,.086,.055), p.glow, "Glow")
    p.path("Lion tail", [(0,.75,.49),(.06,1.01,.50),(.14,1.23,.58),(.20,1.39,.76)], .119, honey)
    for i in range(3):
        p.ball("Flame plume", (.16+.067*i,1.46+.085*i,.89+.064*i), (.101,.217,.151),
               honey if i==1 else p.trim, angle=-.64+i*.18, axis="X")
    p.ring("Sun wheel", 1.36, 1.28, .14, .16, 5.94, p.aura, .030)
    p.ring("Outer solar trace", 1.54, 1.28, .12, .60, 2.08, p.secondary)
    p.ring("Outer solar trace", 1.54, 1.28, .12, 3.54, 2.08, p.secondary)
    p.stars([(-1.39,-.06,2.25),(1.43,.04,2.24),(-1.44,.05,.97),(1.54,.12,1.28),(.46,.20,2.83)])


def pangolin(p):
    p.face()
    gold = material("Citrine plates", "FFB235", .25, .26)
    orange = material("Ochre seams", "CB6626", .35, .06)
    for i in range(5):
        y = -.70 + .35*i
        for s in SIDE:
            plate = p.block("Overlapping back plate", (s*.31,y,2.002), (.66,.57,.178), gold, .071)
            plate.rotation_euler.y = s*.15
            p.path("Citrine rib", [(s*.10,y-.19,2.093),(s*.36,y,2.087),(s*.59,y+.18,2.061)],
                   .012, p.glow if i%2==0 else orange, "Glow" if i%2==0 else "Body")
    plate = p.block("Citrine forehead crest", (0,-.826,1.957), (.64,.24,.50), gold, .091)
    plate.rotation_euler.y = .79
    for s in SIDE:
        for i in range(3):
            p.ball("Scalloped side plate", (s*.858,-.45+.40*i,1.53+.10*i), (.105,.247,.25), gold, angle=s*.36)
    for i in range(4):
        scale = 1-i*.17
        tail = p.block("Tapered tail plate", (0,.86+.18*i,.67-.13*i), (.57*scale,.35,.36*scale), gold, .054)
        tail.rotation_euler.x = -.52
    for height, phase in ((.41,.2),(1.98,2.6)):
        p.ring("Citrine spiral", 1.34, height, .29, phase, 5.6, p.aura, .030, flat=True)
    p.stars([(-1.41,.05,1.83),(1.47,0,1.80),(-1.25,-.25,.84),(1.30,.16,.37),(.86,.66,2.44)])


def sea_bunny(p):
    p.face()
    violet = material("Lavender gills", "C598F8", .28, .12)
    pearl = material("Pearl beads", "F5CDFC", .20, .09)
    for s in SIDE:
        p.ball("Ribbed bunny gill", (s*.42,-.28,2.23), (.209,.133,.45), violet, angle=s*.23)
        for i in range(5):
            z=2.03+.085*i
            p.path("Gill rib", [(s*.31,-.362,z),(s*(.47+.018*i),-.411,z+.028),
                                (s*(.55+.021*i),-.373,z+.063)], .014, pearl)
        for i in range(3):
            p.ball("Rear gill plume", (s*(.02+.125*i),.61,2.07+.04*(2-i)), (.107,.155,.25),
                   violet, angle=s*(i*.27+.15))
    for i in range(4):
        x=-.68+.46*i
        p.ball("Nacre scallop", (x,-.889,.321), (.260,.149,.108), violet)
        p.ball("Pearl edge bead", (x,-1.021,.390), (.070,.045,.066), pearl)
        p.ball("Side nacre scallop", (-.863,x,.316), (.153,.25,.102), violet)
        p.ball("Side nacre scallop", (.863,x,.316), (.153,.25,.102), violet)
    points = [(.97*math.cos(a),.97*math.sin(a),.34+.055*math.sin(12*a)) for a in (i*TAU/88 for i in range(89))]
    p.path("Opal skirt seam", points, .018, p.glow, "Glow")
    p.ring("Nacre ribbon", 1.31, 1.20, .17, .01, 5.8, p.aura, .036, flat=True).location.y = .36
    p.ring("Lilac ribbon", 1.42, 1.48, -.21, 2.4, 4.7, p.secondary, .026, flat=True).location.y = .41
    for i, at in enumerate(((1.16,-.08,2.07),(1.37,.13,1.85),(-.98,.52,1.71))):
        p.ring("Bubble rim", .085-i*.014, at[2], .0, .0, TAU, p.aura, .009).location = (at[0],at[1],0)
    p.stars([(-1.42,.05,1.96),(1.30,-.10,.81),(-1.23,-.01,.68)])


def otter(p):
    p.face()
    violet = material("Lavender hip fins", "A17AF4", .28, .15)
    shell = material("Seed nacre", "ECD1EE", .21, .16)
    for s in SIDE:
        p.ball("Round otter ear", (s*.74,-.12,1.955), (.224,.155,.232), p.trim)
        p.ball("Violet inner ear", (s*.74,-.266,1.976), (.148,.039,.159), violet)
        p.ball("Pearl-holding paw", (s*.24,-1.009,.568), (.175,.126,.112), p.body, angle=s*.34)
        for i in range(3):
            p.ball("Cheek bead", (s*(.50+i*.092),-.965,.797+i*.026), (.041,.022,.039), shell)
            p.ball("Gilled hip fin", (s*(.91+i*.073),.04+i*.117,.506+i*.03), (.156,.317,.082),
                   violet, angle=s*(.32-.09*i))
    pearl = p.ball("Kept pearl", (0,-1.097,.553), (.224,.158,.220), p.glow)
    pearl.data.materials.clear()
    pearl.data.materials.append(shell)
    p.ball("Kept pearl luminous core", (0,-1.242,.566), (.108,.034,.101), p.glow, "Glow")
    p.ball("Broad otter tail", (0,1.09,.322), (.264,.374,.108), p.trim, angle=.23, axis="X")
    for i in range(3):
        p.ball("Shell tiara", ((i-1)*.111,-.886,1.895+.058*(i%2)), (.110,.075,.155), violet, angle=(i-1)*.38)
    for s in SIDE:
        points = [(s*(.97+.39*math.sin(TAU*.8*t)), -.25+.97*t, .61+1.40*t) for t in (j/44 for j in range(45))]
        p.path("Curling water ribbon", points, .038, p.aura, "Aura", taper=lambda t: .26+.74*math.sin(math.pi*t))
    p.ring("Footfall ripple", 1.29, .094, .03, .12, 5.96, p.aura, .017, flat=True)
    p.ring("Outer footfall ripple", 1.48, .091, .022, 1.95, 4.92, p.secondary, .014, flat=True)
    p.stars([(-1.25,.25,1.56),(1.16,.52,1.35),(-1.08,.54,2.08),(1.14,.12,2.22)])


def fennec(p):
    p.face()
    violet = material("Amethyst ear enamel", "934DE1", .28, .13)
    amber = material("Eclipse crescent", "FFC941", .24, .26, .5)
    teal = material("Constellation cyan", "63F2FF", .23, .05, 2.5)
    for s in SIDE:
        rim=[(.42,1.86),(.87,1.82),(1.05,2.015),(1.16,2.39),(1.13,2.76),(1.01,2.83),(.78,2.68),(.50,2.36),(.38,2.03)]
        inner=[(.55,1.96),(.83,1.93),(.96,2.12),(1.04,2.42),(1.02,2.66),(.86,2.56),(.63,2.32),(.50,2.08)]
        p.relief("Fennec tall ear", [(s*x,z) for x,z in (rim if s>0 else reversed(rim))], -.246,.37,p.trim,.068)
        p.relief("Amethyst inner ear", [(s*x,z) for x,z in (inner if s>0 else reversed(inner))], -.266,.074,violet,.043)
        p.path("Ear light vein", [(s*.66,-.263,1.98),(s*.74,-.265,2.17),(s*.85,-.246,2.42)],
               .019, teal, "Glow", taper=lambda t:.60+.4*math.sin(math.pi*t))
        p.ball("Cheek fur", (s*.686,-.838,.91), (.183,.103,.101), p.mask, angle=-s*.34)
        axis=[(s*.901,-.40,1.05),(s*.902,-.10,1.22),(s*.904,.23,1.08)]
        p.path("Flank constellation", axis, .012, amber, "Glow")
        for point in axis:
            p.ray("Star inlay", point,.044,amber,"Glow")
    for i in range(3):
        p.ball("Small collar tuft", ((i-1)*.118,-.944,.494), (.105,.088,.157), p.mask, angle=(i-1)*.28)
    p.ball("Broad fennec tail", (.19,1.12,.813), (.245,.384,.268), p.trim, angle=-.51, axis="X")
    for x,y,z,r in [(0,-.925,1.74,.139),(.27,1.39,1.085,.180)]:
        points=[(x+r*math.cos(a),y,z+r*math.sin(a)) for a in (-.02-3.38*j/28 for j in range(29))]
        p.path("Gold crescent inset", points, .047, amber, "Glow", taper=lambda t: .14+.86*math.sin(math.pi*t))
    p.ring("Eclipse halo", 1.48, 1.54, .12, .27, 4.83, p.aura, .042)
    p.ring("Eclipse hot rim", 1.39, 1.54, .12, .58, 2.43, amber, .028)
    points=[(1.23,.37,1.38),(1.49,.50,1.62),(1.37,.59,1.88)]
    p.path("Nearby constellation", points, .018, teal, "Aura")
    for point in points:
        p.ball("Constellation node", point, (.040,.04,.040), teal, "Aura")
    p.stars([(-1.32,.19,2.46),(1.43,.27,2.30),(.38,.62,2.82)])


def beetle(p):
    p.face(nose=False, feet=False)
    dark_shell=material("Midnight carapace", "30286A", .26, .11)
    pink=material("Pulsar violet", "BB36E1", .26, .09, 1.5)
    amber=material("Eclipse gold", "FF9A2D", .23, .14, 1.3)
    p.path("Friendly mouth", [(-.092,-.986,.832),(0,-1.003,.774),(.092,-.987,.832)], .020, p.dark)
    for s in SIDE:
        p.block("Flat carapace panel", (s*.47,.075,1.931), (.82,1.65,.115), dark_shell, .042)
        p.block("Neon carapace trim", (s*.752,.071,1.978), (.109,1.695,.043), pink, .018, "Glow")
        p.path("Pulsar antenna", [(s*.389,-.25,1.935),(s*.425,-.286,2.148),(s*.557,-.291,2.33)],
               .096,p.trim)
        p.ball("Plasma antenna bulb", (s*.557,-.294,2.37), (.144,.139,.149), pink,"Glow")
        for y in (-.58,.0,.58):
            p.ball("Jointed beetle paw", (s*.56,y,.152), (.19,.175,.152), p.trim)
            p.ball("Magenta toe", (s*.56,y-.082,.129), (.136,.120,.103), p.iris)
        for y,z in ((-.37,1.56),(.26,1.25),(.57,1.03)):
            p.ray("Carapace star", (s*.900,y,z), .093,pink,"Glow")
    p.block("Cyan carapace split", (0,.076,1.958), (.061,1.67,.033), p.glow, .010, "Glow")
    p.path("Forehead eclipse ring", [(.137*math.cos(a),-.921,1.65+.137*math.sin(a))
                                     for a in (i*TAU/40 for i in range(41))], .023, amber,"Glow")
    for s in SIDE:
        p.ray("Face constellation", (s*.414,-.906,1.57), .078,pink,"Glow")
    p.ring("Cyan orbital pulse", 1.33, .77, .39, .03, 6.05, p.aura, .030, flat=True)
    p.ring("Magenta orbital pulse", 1.41, .67, .34, 2.56, 6.02, pink, .024, flat=True)
    p.stars([(-1.44,.12,1.19),(1.45,.08,1.1),(1.37,.47,.54),(-1.4,.15,.54)])


BUILDERS = (griffin, pangolin, sea_bunny, otter, fennec, beetle)


def roblox_axis(p):
    return -p.x, p.z, p.y


def mesh_count(objects):
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    counts = []
    for obj in objects:
        if obj.type != "MESH":
            continue
        evaluated = obj.evaluated_get(depsgraph)
        data = evaluated.to_mesh()
        data.calc_loop_triangles()
        counts.append(len(data.loop_triangles))
        evaluated.to_mesh_clear()
    return sum(counts)


def render_pair(pet, path):
    # Keep cameras and studio lights out of the saved pet files.
    scene = bpy.context.scene
    scene.render.engine = os.environ.get("BALL_PET_RENDER", "BLENDER_EEVEE")
    scene.render.resolution_x, scene.render.resolution_y, scene.render.resolution_percentage = 1280, 700, 100
    scene.world = bpy.data.worlds.new("Slate studio")
    scene.world.use_nodes = True
    scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.31,.35,.45,1)
    scene.world.node_tree.nodes["Background"].inputs[1].default_value = .48
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    if scene.render.engine == "CYCLES":
        scene.cycles.samples = 12
        scene.cycles.use_denoising = True
    tree = bpy.data.node_groups.new("Studio bloom", "CompositorNodeTree")
    scene.compositing_node_group = tree
    tree.interface.new_socket(name="Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    source = tree.nodes.new("CompositorNodeRLayers")
    glow = tree.nodes.new("CompositorNodeGlare")
    glow.inputs["Type"].default_value = "Fog Glow"
    target = tree.nodes.new("NodeGroupOutput")
    tree.links.new(source.outputs["Image"], glow.inputs["Image"])
    tree.links.new(glow.outputs["Image"], target.inputs["Image"])
    side = bpy.data.objects.new("Side view", None)
    scene.collection.objects.link(side)
    side.location.x = 2.04
    side.rotation_euler.z = -math.pi / 2
    for group in pet.groups.values():
        for obj in group:
            copy = obj.copy()
            scene.collection.objects.link(copy)
            copy.parent = side
    pet.root.location.x = -2.04
    bpy.ops.mesh.primitive_plane_add(size=200)
    bpy.context.object.data.materials.append(material("Slate cyclorama", "666579", .70))
    bpy.ops.object.camera_add(location=(0,-12,1.73), rotation=(math.pi/2,0,0))
    camera = bpy.context.object
    camera.data.type, camera.data.ortho_scale = "ORTHO", 8.05
    scene.camera = camera
    for name, position, energy, color in (
        ("Key",(-4,-5,7),1100,(1,.86,.75)),
        ("Fill",(4,-3,4),720,(.66,.82,1)),
        ("Rim",(2,4,6),1300,(.72,.80,1)),
    ):
        bpy.ops.object.light_add(type="AREA", location=position)
        obj = bpy.context.object
        obj.name, obj.data.energy, obj.data.color, obj.data.shape, obj.data.size = name,energy,color,"DISK",5
        obj.rotation_euler = (Vector((0,0,1.2))-obj.location).to_track_quat("-Z","Y").to_euler()
    scene.render.filepath = str(path)
    scene.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)


def build():
    model_dir, work_dir = HERE / "model", HERE / "work"
    model_dir.mkdir(exist_ok=True)
    work_dir.mkdir(exist_ok=True)
    report = []
    for (id, _), builder in zip(PALETTES.items(), BUILDERS):
        if SELECTED and id not in SELECTED:
            continue
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.preferences.filepaths.save_version = 0
        pet = Pet(id)
        builder(pet)
        counts = {name: mesh_count(parts) for name,parts in pet.groups.items()}
        assert all(0 < tris <= 10000 for tris in counts.values()), (id, counts)
        for kind, parts in pet.groups.items():
            bevels = [(m, m.segments) for part in parts for m in part.modifiers if m.type == "BEVEL"]
            pack(id + kind, parts, roblox_axis, roblox_axis)
            for modifier, segments in bevels:
                modifier.segments = segments
        bpy.ops.object.select_all(action="DESELECT")
        pet.root.select_set(True)
        bpy.context.view_layer.objects.active = pet.root
        bpy.ops.wm.save_as_mainfile(filepath=str(model_dir / f"{id}.blend"), compress=True)
        bpy.ops.export_scene.gltf(filepath=str(model_dir / f"{id}.glb"), export_format="GLB",
                                  export_apply=True, export_animations=False)
        bpy.ops.export_scene.fbx(filepath=str(model_dir / f"{id}.fbx"), bake_anim=False,
                                 object_types={"EMPTY","MESH"}, axis_forward="-Z", axis_up="Y")
        report.append({"id":id,"triangles":counts,"bodyWidth":1.8})
        if not os.environ.get("BALL_PET_SKIP_RENDER"):
            render_pair(pet, work_dir / f"{id}.png")
    (work_dir / "geometry.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")


if __name__ == "__main__":
    build()
