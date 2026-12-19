"""Reimport each themed workshop and compare its exports to the native station spec."""
import json
from pathlib import Path

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT.parents[1] / "RojoTest/src"
VARIANTS = {
    "city": ("pet-workshop", "shared/PetWorkshopTemplate.model.json"),
    "ocean": ("pet-workshop-ocean", "server/PetWorkshopOcean.model.json"),
    "orbital": ("pet-workshop-orbital", "server/PetWorkshopOrbital.model.json"),
}


def all_parts(tree):
    if tree["ClassName"] == "Part":
        yield tree["Properties"]
    for node in tree.get("Children", []):
        yield from all_parts(node)


def inspect(stem, suffix, visible_count):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    path = ROOT / "model" / (stem + "." + suffix)
    if suffix == "blend":
        bpy.ops.wm.open_mainfile(filepath=str(path))
    elif suffix == "glb":
        bpy.ops.import_scene.gltf(filepath=str(path))
    else:
        bpy.ops.import_scene.fbx(filepath=str(path))
    bpy.context.view_layer.update()
    objects = list(bpy.context.scene.objects)
    assert len(objects) == visible_count and all(obj.type == "MESH" for obj in objects)
    triangles = 0
    bounds = []
    for obj in objects:
        assert obj.data.materials and not obj.data.validate(), obj.name
        obj.data.calc_loop_triangles()
        assert all(tri.area > 1e-8 for tri in obj.data.loop_triangles), obj.name
        triangles += len(obj.data.loop_triangles)
        bounds.extend(obj.matrix_world @ Vector(vertex) for vertex in obj.bound_box)
    assert triangles < 10000
    size = [round(max(vertex[i] for vertex in bounds) - min(vertex[i] for vertex in bounds), 5) for i in range(3)]
    assert abs(size[0] - 16) < 0.001 and abs(size[1] - 12) < 0.001 and 7 < size[2] < 10
    return {"meshes": len(objects), "triangles": triangles, "dimensions": size, "materials": len(bpy.data.materials)}


reports = {}
for theme, (stem, runtime) in VARIANTS.items():
    parts = list(all_parts(json.loads((SRC / runtime).read_text(encoding="utf-8"))))
    visible_count = sum(part.get("Transparency", 0) < 1 for part in parts)
    colliders = [part for part in parts if part["CanCollide"]]
    assert len(colliders) == 5
    assert not any(part["CanTouch"] for part in parts)
    assert {part["Name"] for part in colliders} == {"Foundation", "CabinetCollision", "FootPlate"}
    exports = {suffix: inspect(stem, suffix, visible_count) for suffix in ("blend", "glb", "fbx")}
    assert len({row["triangles"] for row in exports.values()}) == 1
    assert len({tuple(row["dimensions"]) for row in exports.values()}) == 1
    reports[theme] = {"nativeParts": len(parts), "nativeColliders": len(colliders), **exports}

(ROOT / "work" / "verification.json").write_text(json.dumps(reports, indent=2) + "\n", encoding="utf-8")
print(json.dumps(reports))
