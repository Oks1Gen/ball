"""Export the small vertex-colored parts used by the premium displays."""

import base64
import json
import math
import struct
import subprocess
import sys
from pathlib import Path

import bpy
from mathutils import Vector, noise


ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / "RojoTest" / "src" / "server" / "PremiumOfferMeshes"
TAU = math.tau


def srgb(n):
    return round(max(0, min(1, n * 12.92 if n <= .0031308 else 1.055 * n ** (1 / 2.4) - .055)) * 255)


def material(name, color):
    obj = bpy.data.materials.new(name)
    bits = tuple(int(color[i:i+2], 16) / 255 for i in (0, 2, 4))
    obj.diffuse_color = (*(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in bits), 1)
    return obj


def surface(name, vertices, faces, palette, materials=None, smooth=True):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    for shade in palette:
        mesh.materials.append(shade)
    for i, face in enumerate(mesh.polygons):
        face.use_smooth = smooth
        if materials is not None:
            face.material_index = materials[i]
    return obj


def pack(name, objects, convert, normal, origin=None, vertex_color=None, color_layer=None):
    gradient = bool(vertex_color or color_layer)
    verts, normal_ids, faces, colors = [], {}, [], {}
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    for obj in objects:
        if obj.type not in ("MESH", "CURVE"):
            continue
        for modifier in obj.modifiers:
            if modifier.type == "BEVEL":
                modifier.segments = 1
        evaluated = obj.evaluated_get(depsgraph)
        data = evaluated.to_mesh()
        if not data:
            continue
        data.calc_loop_triangles()
        transform = obj.matrix_world if not origin else origin @ obj.matrix_world
        turn = transform.to_3x3().inverted_safe().transposed()
        offset = len(verts)
        for v in data.vertices:
            verts.append(convert(transform @ v.co))
        if color_layer:
            samples = [tuple(round(c*255) for c in sample.color_srgb[:3])
                       for sample in data.color_attributes[color_layer].data]
        for tri in data.loop_triangles:
            if color_layer:
                cids = tuple(colors.setdefault(samples[i],len(colors)) for i in tri.vertices)
            elif vertex_color:
                cids = tuple(colors.setdefault(color, len(colors)) for color in
                             (vertex_color(data.vertices[i].co) for i in tri.vertices))
            else:
                color = tuple(srgb(v) for v in data.materials[tri.material_index].diffuse_color[:3])
                cids = (colors.setdefault(color, len(colors)),)
            ids = []
            for corner in tri.loops:
                n = normal((turn @ data.corner_normals[corner].vector).normalized())
                key = tuple(round(max(-1, min(1, v)) * 127) for v in n)
                ids.append(normal_ids.setdefault(key, len(normal_ids)))
            faces.append((*(offset + i for i in tri.vertices), *ids, *cids))
        evaluated.to_mesh_clear()
    color_limit = 65535 if gradient else 256
    assert 0 < len(faces) < 20000 and len(verts) < 65535 and len(colors) < color_limit, (name, len(faces), len(verts))
    center = tuple(round((min(v[i] for v in verts) + max(v[i] for v in verts)) * .5, 4) for i in range(3))
    chunks = [struct.pack("<HHHH", len(verts), len(normal_ids), len(colors), len(faces))]
    chunks.extend(struct.pack("<hhh", *(round((value - center[i]) * 1000) for i, value in enumerate(v))) for v in verts)
    chunks.extend(struct.pack("<bbb", *n) for n in normal_ids)
    chunks.extend(struct.pack("<BBB", *c) for c in colors)
    face_format = "<9H" if gradient else "<HHHHHHB"
    chunks.extend(struct.pack(face_format, *face) for face in faces)
    payload = subprocess.run(
        ["node", "-e", "process.stdout.write(require('node:zlib').zstdCompressSync(require('node:fs').readFileSync(0)))"],
        input=b"".join(chunks), capture_output=True, check=True,
    ).stdout
    attributes = {"Center": {"Vector3": center}}
    if gradient:
        attributes["CornerColors"] = {"Bool": True}
    (DEST / f"{name}.model.json").write_text(json.dumps({
        "className": "StringValue",
        "properties": {"Value": base64.b64encode(payload).decode("ascii")},
        "attributes": attributes,
    }, separators=(",", ":")) + "\n", encoding="utf-8")
    print(name, len(faces), "triangles", center, flush=True)


def axis(point):
    return point.x, point.z, -point.y


def projections(point):
    width = min(abs(point.x), 5.1) * (3.9 / 5.1) + max(0, abs(point.x) - 5.1) * .54
    long = (point.y + 13.2) / 25.04 * 33.44 - 17.4
    if point.y > 11.84:
        long = 16.04 + (point.y - 11.84) * .46
    elif point.y < -13.2:
        long = -17.4 + (point.y + 13.2) * .65
    return math.copysign(width, point.x), point.z - .38, -long


def candy(machine_only=False):
    group = bpy.data.collections["Raspberry candy factory enclosures"]
    glow = ("Golden syrup level", "Warm band", "Illuminated side", "Gold vent seal", "Hot inner")
    # Runtime gumballs replace the static sweets in the Blender source.
    skip = ("Transparent", "Continuous warm feed", "Curved warm acrylic",
            "Candy tumbling in transparent drum", "Center amber jawbreaker", "Center strawberry candy")
    opaque = [o for o in group.objects if not o.parent and not o.name.startswith(glow + skip)]
    hot = [o for o in group.objects if o.name.startswith(glow)]
    pack("CandyMachine", opaque, projections, axis)
    if machine_only:
        return
    pack("CandyMachineGlow", hot, projections, axis)
    rail = bpy.data.collections["Constant conveyors and animated syrup"]
    prefixes = ("Raspberry conveyor chassis", "Continuous brass belt lip", "Dark belt bed", "Pink low skirt",
                "Belt bearing block", "Cream center", "Conveyor safety glow pedestal", "Pink glass safety beacon",
                "Gold band around", "Cream entry safety")
    for i, side in enumerate((-1, 1)):
        rods = [o for o in rail.objects if o.name.startswith(prefixes)
                and o.matrix_world.translation.x * side > 0 and o.type == "MESH"]
        pack(f"CandyBelt{i+1}", rods, projections, axis)
    candies = [o for o in rail.objects if o.name.startswith("Wrapped candy on moving conveyor")]
    for i, obj in enumerate(candies[:4]):
        pack(f"CandyPiece{i+1}", obj.children, axis, axis, obj.matrix_world.inverted())


def shell_point(angle, height, relief=0):
    radius = 1.9 * math.sin(math.pi * (.012 + .977 * height)) ** .68 * (1.19 - .36 * height)
    radius += relief
    return radius * math.cos(angle), radius * math.sin(angle), height * 5.8


def bands(name, angle, color, accents, rim_levels=(), m=24, levels=14):
    points = []
    for j in range(levels + 1):
        t = j / levels
        for k in range(m + 1):
            u = k / m
            a, z = angle(u, t)
            points.append(shell_point(a, z))
    faces, indices = [], []
    for j in range(levels):
        for k in range(m):
            n = j * (m + 1) + k
            faces.append((n, n+1, n+m+2, n+m+1))
            indices.append(accents(j, k))
    for level in rim_levels:
        profile = ((-.034, .012), (-.025, .095), (-.015, .118),
                   (.015, .118), (.025, .095), (.034, .012))
        offset = len(points)
        for height, relief in profile:
            for k in range(m + 1):
                a, _ = angle(k / m, 0)
                points.append(shell_point(a, level + height, relief))
        for j, material_index in enumerate((1, 2, 3, 2, 1)):
            for k in range(m):
                n = offset + j * (m + 1) + k
                faces.append((n, n+1, n+m+2, n+m+1))
                indices.append(material_index)
    obj = surface(name, points, faces, color, indices)
    solidify = obj.modifiers.new("Shell thickness", "SOLIDIFY")
    solidify.thickness = .065
    pack(name, [obj], axis, axis)


def eggs():
    gold = [material("Gold facets", "CB922D"), material("Recessed bronze", "98612A"),
            material("Polished chamfer", "FFE5A0"), material("Burnished gold", "F2BA51")]

    def sun_marks(j, k):
        distance = min(k, 23 - k)
        if distance == 0:
            return 2
        if j in (2, 11) and 4 < distance < 8:
            return 1
        if distance in (2, 10) or (distance + 2 * j) % 8 == 3:
            return 3
        return 0

    for i in range(4):
        start = i * math.pi/2 + .045
        span = math.pi/2 - .09
        bands(f"SunPlate{i+1}", lambda u,t: (start + u * span, .022 + t * .956),
              gold, sun_marks, rim_levels=(.31, .55))
        solar_inlay(i + 1, start, span)

    pearl = [material("Porcelain nacre", "EDF5FF"), material("Lilac iridescence", "DBC1EA"),
             material("Blue pearl edge", "AAD9E9"), material("Soft nacre gold", "F7D8B1")]
    gaps = ((.004,.306),(.346,.639),(.686,.996))
    for i,(lo,hi) in enumerate(gaps):
        bands(f"PearlCoil{i+1}",
              lambda u,t: (u * TAU, max(.002, min(.999, lo + (hi-lo)*t + .044*math.sin(TAU*u+i*.35)))),
              pearl, lambda j,k: 3 if j in (0,13) else (1 if (k+j)%24 in (0,1,2,3,4,5)
              else (2 if (k-j)%24 in (9,10,11,12) else 0)))

    points, faces, colors = [], [], []
    for j in range(15):
        v = j / 14
        for k in range(19):
            a = (k / 18 - .5) * 1.05
            scallop = .22 * v**5 * (1 + math.cos(k / 18 * TAU * 3))
            reach = 2.75 * v + scallop
            points.append((math.sin(a)*reach, math.cos(a)*reach, .23 + 1.7*v*v + .09*math.cos(k * 1.05)*v))
    for j in range(14):
        for k in range(18):
            n = j*19+k
            faces.append((n,n+1,n+20,n+19))
            colors.append(3 if j==13 else 1+(k//4)%2 if j>=4 else 0)
    leaf = surface("Scalloped pearl cradle leaf", points, faces, pearl, colors)
    leaf.modifiers.new("Nacre cast thickness","SOLIDIFY").thickness = .11
    pack("PearlLeaf", [leaf], axis, axis)


def solar_inlay(index, start, span):
    points, faces, colors = [], [], []
    palette = [material("Pale glass capillary", "FFCB57"), material("Amber capillary", "EF750C")]

    def trace(path, width, shade):
        offset = len(points)
        for angle, height, relief in path:
            for side in (-1, 1):
                points.append(shell_point(angle + side * width, height, relief))
        for j in range(len(path) - 1):
            n = offset + j * 2
            faces.append((n, n+1, n+3, n+2))
            colors.append(shade)

    for band in (.311, .551):
        offset = len(points)
        for j in range(25):
            a = start + span * (.04 + .92 * j / 24)
            points.extend([shell_point(a, band - .0045, .127), shell_point(a, band + .0045, .127)])
        for j in range(24):
            p = offset + j * 2
            faces.append((p+2, p+3, p+1, p))
            colors.append(1)
    for side in (-1, 1):
        center = start + span * .5
        trace([(center+side*span*u, h, .028) for u, h in
               ((.032,.22),(.26,.26),(.35,.34),(.31,.41),(.42,.46),(.32,.54),
                (.24,.65),(.11,.72),(.025,.80))], .009, 0)
        for h in (.38, .68, .75):
            trace([(center+side*span*(.41 + .021 * j), h+.009*j, .021) for j in range(3)], .009, 1)
    obj = surface(f"SunFiligree{index}", points, faces, palette, colors, False)
    obj.modifiers.new("Capillary thickness", "SOLIDIFY").thickness = .008
    pack(obj.name, [obj], axis, axis)


def solar_core():
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, radius=.87)
    obj = bpy.context.object
    obj.name = "Solar convection"
    for face in obj.data.polygons:
        face.use_smooth = True

    ramp = ((171, 40, 13), (248, 77, 12), (255, 133, 20), (255, 185, 49), (255, 226, 122))

    def plasma(p):
        warp = noise.noise_vector(p * 4.1 + Vector((1.7, 7.3, -.5)))
        q = p + .16 * warp
        currents = noise.fractal(q * 5.4, .9, 2.18, 3)
        cells = noise.noise(q * 20.4)
        spots = max(0, noise.noise(q * 3.1 + Vector((2.3, 5.0, 7.7))) - .28)
        v = max(0, min(3.999, 2.48 + 1.31 * currents + .65 * cells - 3.8 * spots))
        i = int(v)
        return tuple(round(a + (b - a) * (v - i)) for a, b in zip(ramp[i], ramp[i + 1]))

    pack("SunCore", [obj], axis, axis, vertex_color=plasma)

    palette = [material("Coronal throat", "F34E0E"), material("Orange flame", "FF8D23"),
               material("Gold flame edges", "FFCD63")]
    points, faces, colors = [], [], []
    for i in range(17):
        azimuth = i * 2.399963
        height = -0.91 + 1.82 * i / 16
        r = math.sqrt(1 - height * height)
        radial = Vector((r * math.cos(azimuth), r * math.sin(azimuth), height))
        tangent = Vector((-math.sin(azimuth), math.cos(azimuth), 0))
        length = .19 + .083 * (i % 4)
        for side in (tangent, radial.cross(tangent)):
            offset = len(points)
            for j in range(8):
                t = j / 7
                center = radial * (.814 + t * length) + tangent * (.19 * t * t * math.sin(i * 1.2))
                width = .002 + (.08 + .013 * (i % 3)) * (1 - t) ** 1.4
                points.extend((center - width * side, center + width * side))
            for j in range(7):
                n = offset + 2 * j
                # Double sided, with open tapered ends rooted in the solar surface.
                faces.extend(((n, n+1, n+3, n+2), (n+2, n+3, n+1, n)))
                colors.extend((min(2, j//2), min(2, j//2)))
    flares = surface("SunPhotosphereFlames", points, faces, palette, colors, False)
    pack(flares.name, [flares], axis, axis)


def arcade_chevron():
    white = material("Arcade LED", "FFFFFF")
    pixels = []
    for i in range(-2, 3):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(i * .145, 0, -.121 * abs(i)))
        p = bpy.context.object
        p.dimensions = (.160, .095, .137)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        p.data.materials.append(white)
        bevel = p.modifiers.new("Soft pixel corners", "BEVEL")
        bevel.width = .008
        pixels.append(p)
    pack("ArcadeChevron", pixels, axis, axis)


def sunforge_phoenix():
    main = material("Sunstone enamel", "F2A22B")
    amber = material("Harvest amber", "FFBF42")
    cream = material("Ivory aura", "FFE291")
    bronze = material("Burnt copper", "AE451F")
    scarlet = material("Flame-red tips", "EE5328")
    coal = material("Polished obsidian eyes", "221532")
    sky = material("Sky blue reflection", "75DAEC")
    white = material("Pinpoint reflection", "FFF7D7")
    pieces, glow = [], []

    def box(name, pos, dimensions, shade, bevel=.065):
        bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
        obj = bpy.context.object
        obj.name = name
        obj.dimensions = dimensions
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        obj.data.materials.append(shade)
        rim = obj.modifiers.new("Raised edge", "BEVEL")
        rim.width, rim.segments = bevel, 1
        pieces.append(obj)
        return obj

    def quill(name, start, tip, half_width, thickness, shades, destination=pieces):
        sx, sy, sz = start
        tx, ty, tz = tip
        dx, dz = tx - sx, tz - sz
        scale = half_width / math.hypot(dx, dz)
        wx, wz = -dz * scale, dx * scale
        mid = ((sx+tx)*.5, (sy+ty)*.5, (sz+tz)*.5)
        corners = [start, (mid[0]+wx, mid[1], mid[2]+wz), tip, (mid[0]-wx, mid[1], mid[2]-wz)]
        verts = [(x, y+offset, z) for offset in (-thickness, thickness) for x,y,z in corners]
        verts.extend([(mid[0], mid[1]+offset, mid[2]) for offset in (-thickness*1.6, thickness*1.6)])
        faces = [(8,(j+1)%4,j) for j in range(4)] + [(9,j+4,(j+1)%4+4) for j in range(4)]
        faces.extend((j,(j+1)%4,(j+1)%4+4,j+4) for j in range(4))
        obj = surface(name, verts, faces, shades, [1,2,2,0,0,1,1,2,0,2,2,0], False)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.select_all(action='DESELECT')
        obj.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.object.mode_set(mode='OBJECT')
        destination.append(obj)

    box("Sunstone cub", (0, 0, -.01), (1.80, 1.49, 1.51), main, .21)
    box("Ivory chest mask", (0, .704, -.25), (1.18, .16, .64), cream, .14)
    box("Rounded brow plate", (0, .60, .46), (1.47, .31, .30), amber, .08)
    box("Amber beak", (0, .82, -.035), (.34, .41, .24), amber, .084).rotation_euler.x = -.20
    box("Copper beak seam", (0, 1.013, -.11), (.22, .052, .063), bronze, .019)
    for side in (-1, 1):
        x = side * .487
        box("Obsidian eye", (x, .755, .20), (.31, .135, .405), coal, .084)
        box("Blue iris reflection", (x + .06, .826, .122), (.091, .022, .104), sky, .023)
        box("Glass eye catchlight", (x - .046, .832, .282), (.102, .028, .101), white, .027)
        box("Burnt wing joint", (side * .89, -.17, -.039), (.39, .65, .61), bronze, .12)
        box("Golden cheek", (side * .755, .703, -.095), (.235, .116, .24), scarlet, .054)
        box("Phoenix talon", (side * .43, .28, -.807), (.30, .51, .25), bronze, .064)
        for i in range(3):
            quill("Layered phoenix flight feather", (side*(.83+i*.10), -.235-i*.04, -.12 + .14*i),
                  (side*(1.70+i*.18), -.44-i*.13, .57+.39*i), .22-i*.022, .12,
                  (bronze, main, scarlet))
            quill("Wing light filigree", (side*(1.04+i*.12), -.055-i*.04, .02+.13*i),
                  (side*(1.51+i*.17), -.22-i*.12, .46+.35*i), .041, .018,
                  (amber, cream, scarlet), glow)
        quill("Flared tail feather", (side*.20, -.58, -.37), (side*.93, -1.22, -.86),
              .18, .11, (bronze, amber, scarlet))
        quill("Side flame crown", (side*.22, -.08, .60), (side*.58, -.26, 1.14),
              .16, .075, (scarlet, amber, bronze))
    quill("Tall center crown", (0, .04, .63), (.09, -.12, 1.47), .21, .11, (scarlet, amber, bronze))
    quill("Crown light", (.012, .178, .75), (.06, .04, 1.29), .078, .019, (amber, cream, scarlet), glow)
    quill("Solar heart jewel", (0, .824, -.62), (0, .847, -.26), .106, .045, (bronze, cream, amber), glow)
    pack("SunforgePhoenix", pieces, axis, axis)
    pack("SunforgePhoenixGlow", glow, axis, axis)


def main():
    DEST.mkdir(parents=True, exist_ok=True)
    source = sys.argv[sys.argv.index("--") + 1]
    if source != "--solar-only":
        bpy.ops.wm.open_mainfile(filepath=str(Path(source).resolve()))
        machine_only = "--machine-only" in sys.argv
        candy(machine_only)
        if machine_only:
            return
    bpy.ops.wm.read_factory_settings(use_empty=True)
    eggs()
    solar_core()
    arcade_chevron()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sunforge_phoenix()


if __name__ == "__main__":
    main()
