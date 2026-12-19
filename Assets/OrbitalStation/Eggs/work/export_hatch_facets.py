"""Export faceted shell pieces from the existing Orbital Station GLBs."""

import json
import math
import re
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector


WORK = Path(__file__).resolve().parent
ROOT = WORK.parents[3]
MODELS = WORK.parent / "model"
SOURCE = ROOT / "RojoTest/src/client/CollectorUI/HatchShell.luau"
EGGS = {
    "Common": ("Probe", "probe"),
    "Uncommon": ("Comet", "comet"),
    "Rare": ("Saturn", "saturn"),
    "Rainbow": ("JovianStorm", "jovian-storm"),
    "SolarCrown": ("Helios", "helios"),
}
SCALE = 1.65  # Matches make_templates.py.


def roblox_vertex(point):
    return Vector((point.x, point.z, -point.y)) * SCALE


def colour(material):
    shader = next(node for node in material.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    rgb = shader.inputs["Base Color"].default_value[:3]

    def srgb(value):
        return 12.92 * value if value <= 0.0031308 else 1.055 * value ** (1 / 2.4) - 0.055

    return [round(255 * srgb(value)) for value in rgb]


def rounded(point):
    return [round(value, 5) for value in point]


def export_egg(theme, slug, count, phase):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(MODELS / f"{slug}.glb"))
    objects = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    vertices = [roblox_vertex(obj.matrix_world @ vertex.co) for obj in objects for vertex in obj.data.vertices]
    minimum = Vector(tuple(min(vertex[axis] for vertex in vertices) for axis in range(3)))
    maximum = Vector(tuple(max(vertex[axis] for vertex in vertices) for axis in range(3)))
    center, size = (minimum + maximum) / 2, maximum - minimum
    sites = []
    for i in range(count):
        angle = i * math.tau / count + phase
        height = -0.21 if i % 2 == 0 else 0.23
        sites.append(Vector((math.cos(angle) * size.x * 0.43, height * size.y, math.sin(angle) * size.z * 0.43)))
    groups = [{"site": rounded(site), "faces": []} for site in sites]
    for obj in objects:
        bpy.context.view_layer.objects.active = obj
        mesh = bmesh.new()
        mesh.from_mesh(obj.data)
        bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=0.00005)
        mesh.to_mesh(obj.data)
        mesh.free()

        obj.data.calc_loop_triangles()
        decimate = obj.modifiers.new("Hatch fragment detail", "DECIMATE")
        decimate.ratio = min(1.0, 0.15 + 55 / len(obj.data.loop_triangles))
        decimate.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=decimate.name)
        obj.data.calc_loop_triangles()
        palette = [colour(mat) for mat in obj.data.materials]
        for face in obj.data.loop_triangles:
            if face.area < 0.000001:
                continue
            coords = [roblox_vertex(obj.matrix_world @ obj.data.vertices[i].co) - center for i in face.vertices]
            midpoint = sum(coords, Vector()) / 3
            index = min(range(count), key=lambda i: (sites[i] - midpoint).length_squared)
            groups[index]["faces"].append([*[rounded(v) for v in coords], palette[face.material_index]])
    assert all(group["faces"] for group in groups), theme
    print(theme, [len(group["faces"]) for group in groups])
    return {"name": theme, "size": rounded(size), "groups": groups}


if __name__ == "__main__":
    patterns = SOURCE.read_text(encoding="utf-8").split("[3] = {", 1)[1]
    result = []
    for egg_id, (theme, slug) in EGGS.items():
        match = re.search(rf"{egg_id} = {{ count = (\d+), phase = ([\d.]+),", patterns)
        assert match, egg_id
        result.append(export_egg(theme, slug, int(match[1]), float(match[2])))
    Path(sys.argv[-1]).write_text(json.dumps(result, separators=(",", ":")), encoding="utf-8")
