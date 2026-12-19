"""Mesh and material tools for the Ocean Depths Blender kit."""
from math import cos, pi, sin
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

TAU = 2 * pi
STUD_STEP = .9
Z = Vector((0, 0, 1))
FRONT = Vector((0, -1, 0))
ASSEMBLY = None


def linear(n):
    v = n / 255
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4


def rgb(hex_code):
    return tuple(linear(int(hex_code[i:i + 2], 16)) for i in (0, 2, 4))


def material(name, hex_code, roughness=.42, metal=0, emission=0, coat=0):
    existing = bpy.data.materials.get(name)
    if existing:
        return existing
    color = (*rgb(hex_code), 1)
    m = bpy.data.materials.new(name)
    m.diffuse_color = color
    m.use_nodes = True
    p = next(node for node in m.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    for key, value in {
        "Base Color": color, "Roughness": roughness, "Metallic": metal,
        "Coat Weight": coat, "Emission Color": color, "Emission Strength": emission,
    }.items():
        p.inputs[key].default_value = value
    return m


class StudMaps:
    def __init__(self, source, work):
        self.work = work
        self.ao = bpy.data.images.load(str(source / "Color.png"))
        self.normal = bpy.data.images.load(str(source / "Normal.png"))
        self.normal.colorspace_settings.name = "Non-Color"
        self.normal.pack()
        self.normal.filepath = "//HDStuds-Normal.png"
        self.ao.scale(384, 384)
        self.ao.update()
        self.pixels = np.empty(384 * 384 * 4, dtype=np.float32)
        self.ao.pixels.foreach_get(self.pixels)
        self.pixels = self.pixels.reshape((-1, 4))
        bpy.data.images.remove(self.ao)

    def tint(self, name, hex_code):
        m = material(name, hex_code, .55)
        image = bpy.data.images.new(name + " · Color", 384, 384, alpha=False)
        # Byte-generated sRGB images accept display-space values. Source PNG is
        # sampled as sRGB too. Tint in linear light, then encode the result.
        raw = self.pixels.copy()
        raw[:, :3] = np.where(raw[:, :3] <= .04045, raw[:, :3] / 12.92,
                             ((raw[:, :3] + .055) / 1.055) ** 2.4)
        raw[:, :3] *= rgb(hex_code)
        raw[:, :3] = np.where(raw[:, :3] <= .0031308, raw[:, :3] * 12.92,
                             1.055 * raw[:, :3] ** (1 / 2.4) - .055)
        raw[:, 3] = 1
        image.pixels.foreach_set(raw.ravel())
        image.file_format = "PNG"
        image.filepath_raw = str(self.work / (name.replace(" ", "_") + ".png"))
        image.save()
        image.pack()
        image.filepath = "//" + Path(image.filepath).name
        nodes = m.node_tree.nodes
        links = m.node_tree.links
        p = next(n for n in nodes if n.type == "BSDF_PRINCIPLED")
        uv = nodes.new("ShaderNodeUVMap")
        uv.uv_map = "HDStuds_4x4"
        uv.location = (-650, 50)
        for file, socket, height in ((image, "Base Color", 200), (self.normal, "Normal", -100)):
            tex = nodes.new("ShaderNodeTexImage")
            tex.image = file
            tex.extension = "REPEAT"
            tex.location = (-420, height)
            links.new(uv.outputs["UV"], tex.inputs["Vector"])
            if socket == "Normal":
                normal = nodes.new("ShaderNodeNormalMap")
                normal.uv_map = uv.uv_map
                normal.inputs["Strength"].default_value = .75
                normal.location = (-140, height)
                links.new(tex.outputs["Color"], normal.inputs["Color"])
                links.new(normal.outputs["Normal"], p.inputs["Normal"])
            else:
                links.new(tex.outputs["Color"], p.inputs[socket])
        m["Source"] = "dudeax/Roblox-HD-Studs · 4x4 AO Diffuse + Smooth Normal (MIT)"
        return m


def attach(obj):
    collection, parent = ASSEMBLY
    collection.objects.link(obj)
    obj.parent = parent
    return obj


def assembly(scene, name, origin):
    global ASSEMBLY
    c = bpy.data.collections.new(name)
    scene.collection.children.link(c)
    e = bpy.data.objects.new(name, None)
    c.objects.link(e)
    e.empty_display_type = "PLAIN_AXES"
    e.empty_display_size = .12
    e.location = origin
    ASSEMBLY = c, e
    return c, e


def empty(name, location, size=.16):
    obj = attach(bpy.data.objects.new(name, None))
    obj.location = location
    obj.empty_display_type = "ARROWS"
    obj.empty_display_size = size
    return obj


def mesh(name, verts, faces, mats, ids=None, smooth=False):
    data = bpy.data.meshes.new(name)
    data.from_pydata(verts, [], faces)
    data.update()
    if not isinstance(mats, (tuple, list)):
        mats = [mats]
    for mat in mats:
        data.materials.append(mat)
    for p in data.polygons:
        p.use_smooth = smooth
        if ids is not None:
            p.material_index = ids[p.index]
    return attach(bpy.data.objects.new(name, data))


def primitive(kind, name, at, dims, mat, segments=32, rings=16, smooth=True):
    if kind == "ico":
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=rings, radius=1)
    else:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=1)
    obj = bpy.context.object
    for coll in list(obj.users_collection):
        coll.objects.unlink(obj)
    attach(obj)
    obj.name = name
    obj.location = at
    obj.scale = dims
    obj.data.materials.append(mat)
    for face in obj.data.polygons:
        face.use_smooth = smooth
    return obj


def ball(name, at, dims, mat, segments=32, rings=16):
    return primitive("uv", name, at, dims, mat, segments, rings)


def rock(name, at, dims, mat, twist=0):
    obj = primitive("ico", name, at, dims, mat, rings=2, smooth=False)
    obj.rotation_euler[2] = twist
    return obj


def bevel(obj, width, segments=2):
    if width:
        m = obj.modifiers.new("Rounded edges", "BEVEL")
        m.width = width
        m.segments = segments
        m = obj.modifiers.new("Face-weighted normals", "WEIGHTED_NORMAL")
        m.keep_sharp = True


def box(name, at, dims, mat, edge=.025, stud_phase=None):
    x, y, z = (s / 2 for s in dims)
    v = [(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),
         (-x,-y,z),(x,-y,z),(x,y,z),(-x,y,z)]
    f = [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
    o = mesh(name, v, f, mat)
    o.location = at
    bevel(o, edge)
    if stud_phase is not None:
        uv = o.data.uv_layers.new(name="HDStuds_4x4")
        repeat = 4 * STUD_STEP
        # All faces start on whole cells. Vertical faces use their own local
        # z origin, while horizontal surfaces share the lane's phase.
        for face, axes in zip(o.data.polygons, ((0,1),(0,1),(0,2),(1,2),(0,2),(1,2))):
            for loop_id in face.loop_indices:
                p = v[o.data.loops[loop_id].vertex_index]
                uv.data[loop_id].uv = tuple(
                    (p[axis] + at[axis] - stud_phase[axis]) / repeat for axis in axes)
        o["StudPitch"] = STUD_STEP
    return o


def beam(name, a, b, width, depth, mat, edge=.02):
    a, b = Vector(a), Vector(b)
    o = box(name, (a + b) / 2, (width, depth, (b - a).length), mat, edge)
    o.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    return o


def basis(axis):
    axis = Vector(axis).normalized()
    base = Z if abs(axis.dot(Z)) < .9 else Vector((0, -1, 0))
    right = axis.cross(base).normalized()
    return axis, right, right.cross(axis).normalized()


def rings_mesh(name, rings, mat, close=True, smooth=True, loop=False):
    n = len(rings[0])
    verts = [p for ring in rings for p in ring]
    ring_count = len(rings)
    faces = [(i*n+j, i*n+(j+1)%n, ((i+1)%ring_count)*n+(j+1)%n,
              ((i+1)%ring_count)*n+j)
             for i in range(ring_count if loop else ring_count-1) for j in range(n)]
    if close:
        faces.extend([tuple(reversed(range(n))), tuple((len(rings)-1)*n+j for j in range(n))])
    return mesh(name, verts, faces, mat, smooth=smooth)


def lathe(name, at, axis, profile, mat, segments=28, closed=False, smooth=True):
    axis, u, v = basis(axis)
    p = Vector(at)
    rings = [[p + axis*h + r * (u*cos(a*TAU/segments) - v*sin(a*TAU/segments))
              for a in range(segments)] for h, r in profile]
    if closed:
        obj = rings_mesh(name, rings, mat, close=False, smooth=smooth, loop=True)
        normals(obj)
        return obj
    return rings_mesh(name, rings, mat, close=True, smooth=smooth)


def tube(name, points, radii, mat, segments=8, smooth=True):
    points = list(map(Vector, points))
    if isinstance(radii, (float, int)):
        radii = [radii] * len(points)
    closed = len(points) > 3 and (points[-1]-points[0]).length < .000001
    if closed:
        points.pop()
        radii = radii[:-1]
    rings = []
    for i, (p, radius) in enumerate(zip(points, radii)):
        if closed:
            d = points[(i+1)%len(points)] - points[i-1]
        else:
            d = points[min(i+1,len(points)-1)] - points[max(i-1,0)]
        _, u, v = basis(d)
        rings.append([p + radius * (u*cos(a*TAU/segments) - v*sin(a*TAU/segments))
                      for a in range(segments)])
    return rings_mesh(name, rings, mat, close=not closed, smooth=smooth, loop=closed)


def ribbon(name, left, right, depth, mat, axis=(0, 1, 0), edge=.02):
    shift = Vector(axis).normalized() * depth
    verts = [Vector(p) for pair in zip(left, right) for p in pair]
    n = len(verts)
    verts += [v + shift for v in verts]
    faces = [(i,i+2,i+3,i+1) for i in range(0,n-2,2)]
    faces += [tuple(n+j for j in reversed(f)) for f in faces]
    faces += [(i, i+n, i+2+n, i+2) for i in range(0,n-2,2)]
    faces += [(i, i+2, i+2+n, i+n) for i in range(1,n-2,2)]
    faces += [(1,0,n,n+1),(n-2,n-1,2*n-1,2*n-2)]
    o = mesh(name, verts, faces, mat)
    bevel(o, edge)
    return o


def surface(name, fn, rows, cols, mat, smooth=True):
    verts, indices, by_position = [], [], {}
    for row in range(rows+1):
        for col in range(cols+1):
            position=tuple(fn(row/rows,col/cols))
            key=tuple(round(v,7) for v in position)
            if key not in by_position:
                by_position[key]=len(verts)
                verts.append(position)
            indices.append(by_position[key])
    n = cols+1
    faces=[]
    for i in range(rows):
        for j in range(cols):
            grid=(i*n+j,(i+1)*n+j,(i+1)*n+j+1,i*n+j+1)
            face=tuple(dict.fromkeys(indices[index] for index in grid))
            if len(face)>=3:
                faces.append(face)
    return mesh(name, verts, faces, mat, smooth=smooth)


def solidify(obj, thickness, flip=False):
    if flip:
        for f in obj.data.polygons:
            f.flip()
    mod = obj.modifiers.new("Shell thickness", "SOLIDIFY")
    mod.thickness = thickness
    mod.offset = -1
    mod.use_even_offset = True
    return obj


def normals(obj):
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(obj.data)
    bm.free()


def sphere_point(lon, lat, r=1):
    return Vector((r*cos(lat)*cos(lon), r*cos(lat)*sin(lon), r*sin(lat)))


def globe_band(name, lower, upper, radius, mat, segments=80, layers=6, smooth=True):
    f = lambda t, u: sphere_point(u*TAU, lower(u*TAU)*(1-t) + upper(u*TAU)*t,
                                  radius(t, u*TAU) if callable(radius) else radius)
    obj = surface(name, f, layers, segments, mat, smooth)
    for face in obj.data.polygons:
        face.flip()
    return obj


def cap_point(axis, x, y, radius=1):
    a, u, v = basis(axis)
    return (a + x*u + y*v).normalized() * radius


def disk(name, axis, cx, cy, wx, wy, radius, mat, segments=32):
    points = [cap_point(axis, cx, cy, radius)]
    points += [cap_point(axis, cx+wx*cos(i*TAU/segments), cy+wy*sin(i*TAU/segments), radius)
               for i in range(segments)]
    return mesh(name, points, [(0,(i+1)%segments+1,i+1) for i in range(segments)],
                mat, smooth=True)


def face_line(name, axis, points, radius, thickness, mat):
    return tube(name, [cap_point(axis, x, y, radius) for x,y in points], thickness, mat, 7)
