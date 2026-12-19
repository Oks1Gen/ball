"""Build the editable Pearl Egg display and its interchange files in Blender."""

import math
import struct
import sys
import tempfile
import zlib
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
MODEL = ROOT / "model"
WORK = ROOT / "work"
PERIOD = 120


def linear(channel):
    return channel / 12.92 if channel < 0.04045 else ((channel + 0.055) / 1.055) ** 2.4


def rgba(hex_color):
    return (*(linear(int(hex_color[i:i + 2], 16) / 255) for i in (0, 2, 4)), 1.0)


def material(name, color, roughness, metal=0.0, coat=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.diffuse_color = rgba(color)
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = mat.diffuse_color
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Coat Weight"].default_value = coat
    shader.inputs["Coat Roughness"].default_value = 0.21
    return mat


def pack_color_map(name, rgb):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    # Pack a real sRGB PNG so the same samples are used in Blender and interchange.
    srgb = np.where(rgb <= 0.0031308, rgb * 12.92, 1.055 * rgb ** (1 / 2.4) - 0.055)
    pixels = np.rint(srgb * 255).clip(0, 255).astype(np.uint8)
    height, width, _ = pixels.shape
    rows = b"".join(b"\0" + row.tobytes() for row in pixels[::-1])
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
           + chunk(b"sRGB", b"\x00") + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))
    with tempfile.TemporaryDirectory(dir=WORK) as directory:
        path = Path(directory) / f"{name}.png"
        path.write_bytes(png)
        image = bpy.data.images.load(str(path))
        image.colorspace_settings.name = "sRGB"
        image.pack()
        image.filepath = f"//textures/{name}.png"
    image.name = name
    return image


def painted_material(name, palette, weights, roughness, metal, coat):
    mat = material(name, palette[0], roughness, metal, coat)
    size = 256
    axis = (np.arange(size) + 0.5) / size
    u, v = np.meshgrid(axis, axis)
    colors = [np.asarray(rgba(color)[:3]) for color in palette]
    rgb = np.broadcast_to(colors[0], (size, size, 3)).copy()
    for color, weight in zip(colors[1:], weights(u, v)):
        rgb += (color - rgb) * np.clip(weight, 0, 1)[..., None]
    image = pack_color_map(name, rgb)
    mat.diffuse_color = rgba(palette[len(palette) // 2])
    node = mat.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = image
    node.extension = "REPEAT"
    node.location = (-300, 250)
    mat.node_tree.links.new(node.outputs["Color"], mat.node_tree.nodes.get("Principled BSDF").inputs["Base Color"])
    return mat


def move_to(obj, collection):
    for current in list(obj.users_collection):
        current.objects.unlink(obj)
    collection.objects.link(obj)
    return obj


def mesh_object(name, vertices, faces, materials, collection, smooth=False):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    data.update()
    obj = bpy.data.objects.new(name, data)
    collection.objects.link(obj)
    for mat in materials:
        data.materials.append(mat)
    for face in data.polygons:
        face.use_smooth = smooth
    return obj


def fix_normals(obj):
    mesh = bmesh.new()
    mesh.from_mesh(obj.data)
    bmesh.ops.recalc_face_normals(mesh, faces=list(mesh.faces))
    mesh.to_mesh(obj.data)
    mesh.free()


def bevel(obj, width, segments=3):
    edge = obj.modifiers.new("Rounded edges", "BEVEL")
    edge.width = width
    edge.segments = segments
    edge.harden_normals = True
    normals = obj.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
    normals.keep_sharp = True


def box(name, center, dimensions, mat, collection, radius, yaw=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=center)
    obj = move_to(bpy.context.object, collection)
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler.z = yaw
    obj.data.materials.append(mat)
    bevel(obj, radius)
    return obj


def pedestal_tier(name, width, depth, height, z, color, studs, collection):
    points = [
        (-0.35, -0.5), (0.35, -0.5), (0.5, -0.29), (0.5, 0.29),
        (0.35, 0.5), (-0.35, 0.5), (-0.5, 0.29), (-0.5, -0.29),
    ]
    points = [Vector((x * width, y * depth)) for x, y in points]
    vertices = [(p.x, p.y, level) for level in (z, z + height) for p in points]
    faces = [tuple(reversed(range(8))), tuple(range(8, 16))]
    faces.extend((i, (i + 1) % 8, (i + 1) % 8 + 8, i + 8) for i in range(8))
    obj = mesh_object(name, vertices, faces, [color], collection)
    bevel(obj, height * 0.15)
    cap_height = height * 0.43
    for i, start in enumerate(points):
        end = points[(i + 1) % len(points)]
        tangent = (end - start).normalized()
        normal = Vector((tangent.y, -tangent.x))
        count = (7 if height > 0.6 else 8) if i % 4 == 0 else (3 if i % 2 else 4)
        for j in range(count):
            center = start.lerp(end, (j + 0.5) / count) + normal * 0.064
            box(f"{name} Stud {i + 1:02d}.{j + 1:02d}", (center.x, center.y, z + height * 0.51),
                (cap_height, 0.16, cap_height), studs, collection, cap_height * 0.15,
                math.atan2(tangent.y, tangent.x))


def cylinder(name, center, scale, mat, collection, radius, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=1, depth=1, location=center, rotation=rotation)
    obj = move_to(bpy.context.object, collection)
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    for face in obj.data.polygons:
        face.use_smooth = len(face.vertices) == 4
    bevel(obj, radius)
    return obj


def shell(name, upper, mats, collection):
    across, along = 80, 19
    max_theta = math.radians(87 if upper else 89)

    def point(u, v):
        theta = (u * 2 - 1) * max_theta
        spread, front = math.sin(theta), math.cos(theta)
        rib = 0.5 + 0.5 * math.cos((u - 0.5) * math.tau * 6)
        scallop = (rib - 0.48) * v ** 1.8
        if upper:
            return Vector(((0.22 + 3.20 * v + 0.15 * scallop) * spread,
                           1.05 + (0.44 + 1.67 * v - 0.40 * v ** 3) * v * front
                           + 0.30 * v * spread ** 2 + 0.20 * scallop,
                           1.95 + v * (1.30 + 2.24 * front ** 0.64) + 0.24 * scallop))
        return Vector(((0.24 + 3.68 * v + 0.13 * scallop) * spread,
                       1.0 - v * (0.73 + 2.53 * front ** 0.78) - 0.12 * scallop * front,
                       1.78 + 0.13 * v + v ** 2.25 * (0.76 + 1.04 * abs(spread) ** 1.6) + 0.25 * scallop))

    vertices, coords = [], []
    for side in (1, -1):
        for j in range(along + 1):
            for i in range(across + 1):
                u, v = i / across, j / along
                p = point(u, v)
                du = point(u + 0.0001, v) - point(u - 0.0001, v)
                dv = point(u, v + 0.0001) - point(u, max(0, v - 0.0001))
                normal = du.cross(dv).normalized()
                if not upper:
                    normal.negate()
                thickness = 0.14 + 0.19 * math.sin(math.pi * v) + 0.065 * v
                vertices.append(tuple(p + normal * side * thickness * 0.5))
                coords.append((u, v))
    row = across + 1
    side_size = row * (along + 1)
    faces, slots = [], []
    for side in range(2):
        for j in range(along):
            for i in range(across):
                a = j * row + i + side * side_size
                faces.append((a, a + 1, a + 1 + row, a + row))
                slots.append(side)
    perimeter = (list(range(row)) + [j * row + across for j in range(1, along + 1)]
                 + [along * row + i for i in reversed(range(across))]
                 + [j * row for j in reversed(range(1, along))])
    for a, b in zip(perimeter, perimeter[1:] + perimeter[:1]):
        faces.append((a, b, b + side_size, a + side_size))
        slots.append(2)
    obj = mesh_object(name, vertices, faces, mats, collection, smooth=True)
    uv = obj.data.uv_layers.new(name="Shell UV")
    for face, slot in zip(obj.data.polygons, slots):
        face.material_index = slot
        for index in face.loop_indices:
            uv.data[index].uv = coords[obj.data.loops[index].vertex_index]
    fix_normals(obj)
    rim = obj.modifiers.new("Soft nacre lip", "BEVEL")
    rim.width = 0.045
    rim.segments = 3
    rim.angle_limit = math.radians(35)
    return obj


def make_egg(mat, collection):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=72, ring_count=44, radius=1, location=(0, -0.43, 5.99))
    egg = move_to(bpy.context.object, collection)
    egg.name = "Pearl Egg"
    for vertex in egg.data.vertices:
        t = vertex.co.z
        oval = 1.89 * (1 - 0.16 * t - 0.028 * t * t)
        vertex.co.x *= oval
        vertex.co.y *= oval * 0.96
        vertex.co.z *= 2.43
    for face in egg.data.polygons:
        face.use_smooth = True
    egg.data.materials.append(mat)
    for frame in range(1, PERIOD + 2, 4):
        t = math.tau * (frame - 1) / PERIOD
        egg.location.z = 5.99 + 0.23 * math.sin(t)
        egg.rotation_euler.y = math.radians(3.8) * math.sin(t - 0.35)
        egg.rotation_euler.z = math.radians(10) * math.sin(t)
        egg.keyframe_insert(data_path="location", frame=frame, group="Levitation")
        egg.keyframe_insert(data_path="rotation_euler", frame=frame, group="Levitation")
    return egg


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def make_studio(collection, scene):
    ground = material("Midnight blue backdrop", "182244", 0.8)
    box("Backdrop", (0, 0, -0.12), (200, 200, 0.24), ground, collection, 0.01)

    def area(name, loc, target, power, color, width, height):
        data = bpy.data.lights.new(name, "AREA")
        data.energy = power
        data.color = (*rgba(color)[:3],)
        data.shape = "RECTANGLE"
        data.size, data.size_y = width, height
        light = bpy.data.objects.new(name, data)
        collection.objects.link(light)
        light.location = loc
        aim(light, target)

    area("Warm key", (-5.5, -8.5, 12.5), (0, 0, 4.8), 2800, "FFF0DF", 4.0, 6.0)
    area("Lavender sidebox", (7, -1.0, 9), (0, 0, 4.5), 2400, "DBCCFF", 3.8, 7)
    area("Mint edge", (-3.6, 5.4, 7.5), (0, 0, 4.5), 2200, "ADEEF7", 5.5, 5)
    area("Warm hinge fill", (4.0, 5.5, 4.3), (0, 0, 2.4), 650, "FFCE9C", 4, 4)
    area("Front fill", (0, -9, 4.2), (0, 0, 3.4), 350, "D6E7FF", 5.0, 4.0)

    def camera(name, location, framing, focal_point=(0, 0, 4.26)):
        data = bpy.data.cameras.new(name)
        data.type = "ORTHO"
        data.ortho_scale = framing
        obj = bpy.data.objects.new(name, data)
        collection.objects.link(obj)
        obj.location = location
        aim(obj, focal_point)
        return obj

    scene.camera = camera("Showcase", (4.2, -20, 9.2), 11.3)
    camera("Profile", (16.5, -8.8, 8.8), 11.15)
    camera("Hinge", (9.2, 17.3, 9.1), 11.15)
    scene.world = bpy.data.worlds.new("Studio ambient")
    scene.world.use_nodes = True
    background = scene.world.node_tree.nodes.get("Background")
    background.inputs["Color"].default_value = rgba("8894B4")
    background.inputs["Strength"].default_value = 0.38
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 28
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.resolution_x, scene.render.resolution_y = 900, 900
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"


def combine_studs(name, prefix, collection):
    bpy.ops.object.select_all(action="DESELECT")
    depsgraph = bpy.context.evaluated_depsgraph_get()
    copies = []
    for obj in collection.objects:
        if obj.name.startswith(prefix):
            edges = obj.modifiers["Rounded edges"]
            original_segments = edges.segments
            edges.segments = 1
            bpy.context.view_layer.update()
            try:
                data = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph))
            finally:
                edges.segments = original_segments
            copy = bpy.data.objects.new(obj.name, data)
            bpy.context.scene.collection.objects.link(copy)
            copy.matrix_world = obj.matrix_world.copy()
            copy.select_set(True)
            copies.append(copy)
    bpy.context.view_layer.objects.active = copies[0]
    bpy.ops.object.join()
    joined = bpy.context.object
    joined.name = name
    joined.data.name = name
    return joined


def export_model(scene, static, egg):
    blue = combine_studs("Blue Studs", "Blue Plinth Stud", static)
    gold = combine_studs("Gold Studs", "Gold Plinth Stud", static)
    bpy.ops.object.select_all(action="DESELECT")
    solids = [obj for obj in static.objects if " Plinth Stud " not in obj.name]
    for obj in [*solids, blue, gold, egg]:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = egg
    scene.frame_set(1)
    temporary_modifiers = []
    for obj in [egg, *(obj for obj in solids if obj.name.startswith("Pearl Shell"))]:
        modifier = obj.modifiers.new("Interchange triangle budget", "DECIMATE")
        modifier.ratio = 0.46 if obj == egg else 0.38
        modifier.use_collapse_triangulate = True
        temporary_modifiers.append((obj, modifier))
    try:
        bpy.ops.export_scene.gltf(filepath=str(MODEL / "pearl-egg-stage.glb"), export_format="GLB",
                                  use_selection=True, export_apply=True, export_animations=True)
        bpy.ops.export_scene.fbx(filepath=str(MODEL / "pearl-egg-stage.fbx"), use_selection=True,
                                 object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS",
                                 bake_anim=False, path_mode="COPY", embed_textures=True)
    finally:
        for obj, modifier in temporary_modifiers:
            obj.modifiers.remove(modifier)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in (blue, gold):
        data = obj.data
        bpy.data.objects.remove(obj, do_unlink=True)
        bpy.data.meshes.remove(data)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = "Pearl Egg Stage"
    scene.unit_settings.system = "METRIC"
    scene.render.fps = 30
    scene.frame_start, scene.frame_end = 1, PERIOD
    pedestal = bpy.data.collections.new("01 · Shell and stage")
    floating = bpy.data.collections.new("02 · Floating egg")
    studio = bpy.data.collections.new("03 · Preview lighting and cameras")
    for collection in (pedestal, floating, studio):
        scene.collection.children.link(collection)

    base_blue = material("Ink blue ceramic", "344D79", 0.37, 0.20, 0.27)
    blue_studs = material("Raised blue studs", "4D6CA0", 0.34, 0.19, 0.25)
    base_gold = material("Satin champagne", "C89956", 0.34, 0.42, 0.28)
    gold_studs = material("Champagne studs", "F5CE86", 0.32, 0.33, 0.28)
    pale_rim = material("Ivory nacre lip", "F6E8BC", 0.27, 0.16, 0.48)
    outside = painted_material("Shell · ridged champagne", ["B78445", "E9BF75", "F8D797"],
                               lambda u, v: (0.13 + 0.77 * (0.5 + 0.5 * np.cos((u - 0.5) * math.tau * 6)) ** 0.53,
                                             0.28 * v ** 3), 0.39, 0.23, 0.25)
    inside = painted_material("Shell · rose nacre", ["C78872", "F6D1BF", "F7DEDC", "D3F3E2"],
                              lambda u, v: (0.33 + 0.63 * v,
                                            0.7 * np.exp(-((v - 0.68) / 0.31) ** 2) * (0.5 + 0.5 * np.cos((u - 0.5) * math.tau * 6)),
                                            0.68 * np.clip((v - 0.82) * 5.5, 0, 1)), 0.30, 0.18, 0.46)
    pearl = painted_material("Egg · white nacre", ["F1EEEB", "FFFDF8", "EBE4EC", "E3EFED"],
                             lambda u, v: (0.92 * np.exp(-((v - (0.73 + 0.08 * np.sin(math.tau * u))) / 0.30) ** 2),
                                           0.42 * np.exp(-((v - 0.45) / 0.27) ** 2) * (0.55 + 0.45 * np.sin(math.tau * u + 1.6 * v)),
                                           0.52 * np.exp(-((v - (0.13 + 0.05 * np.sin(math.tau * u + 1.2))) / 0.17) ** 2)),
                             0.24, 0.08, 0.61)
    pearl.diffuse_color = rgba("F5F1EE")
    pedestal_tier("Blue Plinth", 7.38, 4.99, 0.78, 0.0, base_blue, blue_studs, pedestal)
    pedestal_tier("Gold Plinth", 6.66, 4.52, 0.54, 0.78, base_gold, gold_studs, pedestal)
    cylinder("Shell Foot", (0, 0.55, 1.46), (2.22, 1.48, 0.28), gold_studs, pedestal, 0.085)
    cylinder("Hinge Pin", (0, 1.03, 1.77), (0.235, 0.235, 1.48), base_gold, pedestal, 0.055,
             rotation=(0, math.pi / 2, 0))
    for x in (-0.6, 0.6):
        cylinder("Hinge Collar", (x, 1.03, 1.77), (0.287, 0.287, 0.24), gold_studs, pedestal, 0.035,
                 rotation=(0, math.pi / 2, 0))
    shell("Pearl Shell · front valve", False, [inside, outside, pale_rim], pedestal)
    shell("Pearl Shell · rear valve", True, [inside, outside, pale_rim], pedestal)
    egg = make_egg(pearl, floating)
    make_studio(studio, scene)
    MODEL.mkdir(exist_ok=True)
    export_model(scene, pedestal, egg)
    scene.frame_set(25)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                area.spaces.active.region_3d.view_perspective = "CAMERA"
                area.spaces.active.overlay.show_overlays = False
                area.spaces.active.shading.color_type = "MATERIAL"
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(MODEL / "pearl-egg-stage.blend"))
    if "--render" in sys.argv:
        scene.render.filepath = str(WORK / "pearl-egg-preview.png")
        bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
