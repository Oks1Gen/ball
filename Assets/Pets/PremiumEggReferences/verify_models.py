"""Reopen the six clean .blend files and compare their GLB/FBX exports."""

import json
from pathlib import Path

import bpy


HERE = Path(__file__).resolve().parent


def geometry():
    graph = bpy.context.evaluated_depsgraph_get()
    bounds = [[float("inf"), float("-inf")] for _ in range(3)]
    triangles = 0
    names = []
    for obj in bpy.context.scene.objects:
        assert obj.type in ("MESH", "EMPTY"), (obj.name, obj.type)
        if obj.type != "MESH":
            continue
        names.append(obj.name)
        evaluated = obj.evaluated_get(graph)
        mesh = evaluated.to_mesh()
        mesh.calc_loop_triangles()
        assert len(mesh.materials) > 0, obj.name
        triangles += len(mesh.loop_triangles)
        for vertex in mesh.vertices:
            p = evaluated.matrix_world @ vertex.co
            for axis, value in enumerate(p):
                bounds[axis][0] = min(bounds[axis][0], value)
                bounds[axis][1] = max(bounds[axis][1], value)
        evaluated.to_mesh_clear()
    assert names and triangles > 0
    return {"bounds": bounds, "triangles": triangles, "meshes": len(names)}


def compare(name, expected, actual):
    discrepancy = max(abs(a-b) for ea, aa in zip(expected["bounds"],actual["bounds"]) for a,b in zip(ea,aa))
    assert discrepancy < .015, (name, discrepancy, expected, actual)
    assert actual["triangles"] == expected["triangles"], (name, expected["triangles"], actual["triangles"])
    return round(discrepancy, 6)


results = []
for source in sorted((HERE / "model").glob("*.blend")):
    bpy.ops.wm.open_mainfile(filepath=str(source))
    bpy.context.view_layer.update()
    body = bpy.data.objects["1.8-stud combined body"]
    assert all(abs(n - 1.8) < .001 for n in body.dimensions), (source.name, body.dimensions)
    assert len(bpy.data.scenes) == 1
    original = geometry()
    item = {"id":source.stem,"source":original}
    for ext, importer in (("glb", bpy.ops.import_scene.gltf), ("fbx", bpy.ops.import_scene.fbx)):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        importer(filepath=str(source.with_suffix("." + ext)))
        actual = geometry()
        item[ext] = {**actual, "maxBoundsError": compare(source.stem + "." + ext, original, actual)}
    results.append(item)

assert len(results) == 6, len(results)
(HERE / "work" / "roundtrip.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
