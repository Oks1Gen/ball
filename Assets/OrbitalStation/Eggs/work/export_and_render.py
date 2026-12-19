"""Export the Orbital Station eggs and render the presentation in headless Blender."""
import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector


WORK = Path(__file__).resolve().parent
ROOT = WORK.parent
sys.path.insert(0, str(WORK))
from build_orbital_eggs import NAMES, SPACING, build, material


def aim(obj, point):
    obj.rotation_euler = (Vector(point) - obj.location).to_track_quat("-Z", "Y").to_euler()


def light(name, position, target, power, size, tint, shadow=True):
    data = bpy.data.lights.new(name, "AREA")
    data.energy, data.shape, data.size, data.color = power, "DISK", size, tint
    data.use_shadow = shadow
    obj = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(obj)
    obj.location = position
    aim(obj, target)


def select(objects):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]


def validate(objects):
    valid = {}
    for obj in objects:
        assert not obj.data.validate(), f"Invalid mesh indices in {obj.name}"
        obj.data.calc_loop_triangles()
        triangles = len(obj.data.loop_triangles)
        assert all(tri.area > 1e-10 for tri in obj.data.loop_triangles), f"Degenerate triangles in {obj.name}"
        per_material = {slot.name: 0 for slot in obj.data.materials}
        for tri in obj.data.loop_triangles:
            per_material[obj.data.materials[tri.material_index].name] += 1
        assert max(per_material.values()) <= 10000, f"{obj.name} exceeds per-material geometry target"
        valid[obj.name] = {"triangles": triangles, "materials": per_material,
                           "size": [round(x, 4) for x in obj.dimensions]}
    return valid


def present(scene, collections):
    scene.render.engine = "BLENDER_EEVEE"
    scene.eevee.taa_render_samples = 24
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.view_settings.exposure = .35
    scene.render.image_settings.file_format = "PNG"
    scene.world = bpy.data.worlds.new("Orbital ambient")
    scene.world.use_nodes = True
    background = scene.world.node_tree.nodes.get("Background")
    background.inputs["Color"].default_value = (.085, .12, .23, 1)
    background.inputs["Strength"].default_value = .52
    ground = material("Midnight deck", "152745", .24, .47)
    pale = material("Dock shoulders", "A8C8EA", .52, .31)
    navy = material("Dock graphite", "14233D", .46, .32)
    pad = material("Dock contact", "3B5578", .31, .48)
    glow = material("Dock inset markers", "8CBFFD", .31, .37, .71)
    presentation = bpy.data.collections.new("Presentation only")
    scene.collection.children.link(presentation)

    def cylinder(x, z, radius, depth, mat, name):
        bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=radius, depth=depth, location=(x, 0, z))
        obj = bpy.context.object
        obj.name = name
        for collection in list(obj.users_collection):
            collection.objects.unlink(obj)
        presentation.objects.link(obj)
        obj.data.materials.append(mat)
        bevel = obj.modifiers.new("Machined bevel", "BEVEL")
        bevel.width = .042
        bevel.segments = 2
        obj.modifiers.new("Deck normals", "WEIGHTED_NORMAL")

    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -.54))
    bpy.context.object.data.materials.append(ground)
    for i, coll in enumerate(collections):
        x = (i - 2.5) * SPACING
        cylinder(x, -.35, 1.71, .35, navy, coll.name + " · dock frame")
        cylinder(x, -.13, 1.62, .12, pale, coll.name + " · dock face")
        cylinder(x, -.05, 1.25, .085, pad, coll.name + " · cradle")
        for dx in (-.69, 0, .69):
            bpy.ops.mesh.primitive_cube_add(size=1, location=(x+dx,-math.sqrt(1.63**2-dx**2),-.325))
            mark = bpy.context.object
            mark.dimensions = (.43, .14, .089)
            mark.rotation_euler.z = math.asin(dx / 1.63)
            mark.data.materials.append(glow)
    for x in (-9,0,9):
        light("Soft cyan key", (x-4,-7,11), (x,0,2.4), 1400, 8, (.81,.89,1))
        light("Violet horizon", (x+2,5,8), (x,0,2.4), 1400, 6, (.61,.48,1), False)
        light("Soft warm fill", (x+4,-8,4), (x,0,2.4), 545, 6, (1,.78,.64), False)
    center=(0,0,2.4)
    cam_data=bpy.data.cameras.new("Review camera")
    cam=bpy.data.objects.new("Review camera",cam_data)
    scene.collection.objects.link(cam)
    scene.camera=cam
    cam_data.type="ORTHO"

    def render(stem, position, target, scale, resolution):
        cam.location=position
        aim(cam,target)
        cam_data.ortho_scale=scale
        scene.render.resolution_x, scene.render.resolution_y=resolution
        scene.render.resolution_percentage=100
        scene.render.filepath=str(WORK / (stem + ".png"))
        bpy.ops.render.render(write_still=True)

    render("lineup-front", (1.55,-26,9),center,30.1,(2280,690))
    render("lineup-back", (1.0,26,10),center,30.1,(1980,610))
    render("detail-left", (-5.85,-19,7.9),(-6.98,0,2.43),14.9,(1740,760))
    render("detail-right", (8.95,-19,7.9),(6.98,0,2.43),14.9,(1740,760))


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    original = bpy.context.scene
    scene, collections = build()
    bpy.context.window.scene = scene
    bpy.data.scenes.remove(original)
    bpy.context.view_layer.update()
    objects = list(scene.objects)
    stats = validate(objects)
    scene.unit_settings.system = "NONE"
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.shading.color_type = "MATERIAL"
                space.region_3d.view_distance = 31
                space.region_3d.view_location = (0,0,2.5)
                space.region_3d.view_rotation = Vector((1.55,-26,6.6)).to_track_quat("Z", "Y")
    bpy.context.preferences.filepaths.save_version = 0
    select(objects)
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "model" / "orbital-eggs.blend"))
    for name, collection in zip(NAMES, collections):
        asset_objects=list(collection.objects)
        origin=asset_objects[0].location.copy()
        for obj in asset_objects:
            obj.location -= origin
        select(asset_objects)
        stem = name.lower().replace(" ", "-")
        bpy.ops.export_scene.gltf(filepath=str(ROOT / "model" / (stem+".glb")), use_selection=True,
                                  export_cameras=False, export_lights=False)
        bpy.ops.export_scene.fbx(filepath=str(ROOT / "model" / (stem+".fbx")), use_selection=True,
                                 object_types={"MESH"}, add_leaf_bones=False, bake_anim=False)
        for obj in asset_objects:
            obj.location += origin
    (WORK / "geometry.json").write_text(json.dumps(stats, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")
    present(scene, collections)


if __name__ == "__main__":
    main()
