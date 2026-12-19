"""Reopen the delivered Blender file and round-trip each mesh through both exports."""
import json
from pathlib import Path

import bpy


ROOT = Path(__file__).resolve().parent.parent
MODEL = ROOT / "model"
NAMES = ("Probe", "Comet", "Saturn", "Jovian Storm", "Helios", "Eclipse")


def summary(objects, origin):
    mins = [float("inf")] * 3
    maxs = [-float("inf")] * 3
    triangles = 0
    materials = set()
    for obj in objects:
        assert obj.type == "MESH", obj.type
        obj.data.calc_loop_triangles()
        triangles += len(obj.data.loop_triangles)
        materials.update(mat.name for mat in obj.data.materials)
        for vert in obj.data.vertices:
            p = obj.matrix_world @ vert.co - origin
            for i, val in enumerate(p):
                mins[i] = min(mins[i], val)
                maxs[i] = max(maxs[i], val)
    return {"objects": len(objects), "triangles": triangles, "materials": sorted(materials),
            "bounds": [mins, maxs]}


def main():
    bpy.ops.wm.open_mainfile(filepath=str(MODEL / "orbital-eggs.blend"))
    assert len(bpy.data.scenes) == 1
    scene = bpy.context.scene
    assert set(scene.collection.children.keys()) == set(NAMES)
    baseline = {}
    for name in NAMES:
        objects = list(scene.collection.children[name].objects)
        baseline[name] = summary(objects, objects[0].location)
    verified = {}
    for name in NAMES:
        stem = name.lower().replace(" ", "-")
        for ext, operation in (("glb", bpy.ops.import_scene.gltf), ("fbx", bpy.ops.import_scene.fbx)):
            bpy.ops.wm.read_factory_settings(use_empty=True)
            operation(filepath=str(MODEL / (stem + "." + ext)))
            bpy.context.view_layer.update()
            check = summary(list(bpy.context.scene.objects), bpy.context.scene.cursor.location)
            original = baseline[name]
            assert check["objects"] == original["objects"], (name, ext, check)
            assert check["triangles"] == original["triangles"], (name, ext, check)
            assert check["materials"] == original["materials"], (name, ext, check)
            delta = max(abs(a - b) for A, B in zip(original["bounds"], check["bounds"]) for a, b in zip(A, B))
            assert delta < .002, (name, ext, delta)
            verified[stem+"."+ext] = {"size_error": delta, **check}
    path = ROOT / "work" / "roundtrip.json"
    path.write_text(json.dumps(verified, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Verified the editable set and {len(verified)} mesh exports")


if __name__ == "__main__":
    main()
