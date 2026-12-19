"""Check the saved Blender model, its loop, and round-tripped interchange files."""

import json
import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


ROOT = Path(__file__).resolve().parents[1]
MODEL = ROOT / "model"
SHELLS = ("Pearl Shell · front valve", "Pearl Shell · rear valve")


def mesh_stats(objects):
    graph = bpy.context.evaluated_depsgraph_get()
    bounds = [[], [], []]
    stats = {}
    for obj in objects:
        obj = obj.evaluated_get(graph)
        mesh = obj.to_mesh()
        mesh.calc_loop_triangles()
        assert all(triangle.area > 1e-9 for triangle in mesh.loop_triangles), obj.name
        stats[obj.name] = len(mesh.loop_triangles)
        for vertex in mesh.vertices:
            for axis, value in enumerate(obj.matrix_world @ vertex.co):
                bounds[axis].append(value)
        obj.to_mesh_clear()
    return [(min(axis), max(axis)) for axis in bounds], stats


def bvh(obj):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    obj = obj.evaluated_get(depsgraph)
    mesh = obj.to_mesh()
    tree = BVHTree.FromPolygons([obj.matrix_world @ point.co for point in mesh.vertices],
                                [tuple(face.vertices) for face in mesh.polygons])
    obj.to_mesh_clear()
    return tree


def pose(obj):
    return (*obj.location, *obj.rotation_euler, *obj.scale)


def check_source():
    bpy.ops.wm.open_mainfile(filepath=str(MODEL / "pearl-egg-stage.blend"))
    scene = bpy.context.scene
    assert (scene.frame_start, scene.frame_end, scene.render.fps) == (1, 120, 30)
    stage = bpy.data.collections["01 · Shell and stage"]
    egg = bpy.data.objects["Pearl Egg"]
    assert all(key not in obj.name.lower() for obj in scene.objects for key in ("spark", "mote"))
    assert egg.data.materials[0].name == "Egg · white nacre"
    surfaces = [bpy.data.objects[name] for name in SHELLS]
    for obj in surfaces + [egg]:
        mesh = bmesh.new()
        mesh.from_mesh(obj.data)
        assert all(edge.is_manifold for edge in mesh.edges), obj.name
        assert mesh.calc_volume(signed=True) > 0.1, obj.name
        assert obj.data.uv_layers, obj.name
        mesh.free()
    textures = [image.name for image in bpy.data.images if image.packed_file]
    assert len(textures) == 3, textures

    scene.frame_set(1)
    bounds, stats = mesh_stats([*stage.objects, egg])
    stationary = [obj.matrix_world.copy() for obj in stage.objects]
    base_pose = pose(egg)
    shell_trees = [bvh(obj) for obj in surfaces]
    front_top = max((surfaces[0].matrix_world @ Vector(corner)).z for corner in surfaces[0].bound_box)
    heights = []
    for frame in range(1, 122):
        scene.frame_set(frame)
        heights.append(egg.location.z)
        assert all(obj.matrix_world == original for obj, original in zip(stage.objects, stationary)), frame
        if frame % 5 == 1:
            assert all(not bvh(egg).overlap(tree) for tree in shell_trees), frame
    assert all(math.isclose(a, b, abs_tol=1e-5) for a, b in zip(base_pose, pose(egg)))
    assert 0.44 < max(heights) - min(heights) < 0.48
    return {
        "bounds": bounds,
        "triangles": sum(stats.values()),
        "highest_mesh_triangle_count": max(stats.values()),
        "packed_textures": textures,
        "hover_travel": max(heights) - min(heights),
        "front_lip_top": front_top,
        "egg_material": egg.data.materials[0].name,
        "loop_frames": 120,
        "fps": 30,
    }


def check_export(kind, expected):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    path = str(MODEL / f"pearl-egg-stage.{kind}")
    if kind == "glb":
        bpy.ops.import_scene.gltf(filepath=path)
    else:
        bpy.ops.import_scene.fbx(filepath=path)
    objects = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    assert len(objects) == 11, [obj.name for obj in objects]
    assert not any(obj.type in {"CAMERA", "LIGHT"} for obj in bpy.context.scene.objects)
    assert {"Pearl Egg", "Blue Studs", "Gold Studs", *SHELLS} <= {obj.name for obj in objects}
    bpy.context.scene.frame_set(1)
    bounds, stats = mesh_stats(objects)
    assert all(abs(a - b) < 0.015 for axis, target in zip(bounds, expected["bounds"])
               for a, b in zip(axis, target)), bounds
    assert sum(stats.values()) < 19000 and max(stats.values()) < 6000, stats
    mats = bpy.data.objects["Pearl Egg"].data.materials
    assert len(mats) == 1 and mats[0].name == "Egg · white nacre"
    assert any(node.type == "TEX_IMAGE" and node.image and node.image.size[0] == 256
                                  for node in mats[0].node_tree.nodes), kind
    egg = bpy.data.objects["Pearl Egg"]
    first = egg.location.z
    bpy.context.scene.frame_set(25)
    motion = abs(egg.location.z - first)
    assert motion > 0.15 if kind == "glb" else motion < 1e-6, (kind, motion)
    return {"mesh_objects": len(objects), "triangles": sum(stats.values()), "levitation": kind == "glb"}


if __name__ == "__main__":
    source = check_source()
    report = {"source": source, **{kind: check_export(kind, source) for kind in ("glb", "fbx")}}
    (ROOT / "work" / "verification.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=True))
