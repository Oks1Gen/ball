"""Build the self-contained World2 Blender source. Run in Blender background mode."""
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

import bpy
from mathutils import Vector

WORK = Path(__file__).resolve().parent
KIT = WORK.parent
sys.path.insert(0, str(WORK))
from geometry import StudMaps
from balls import build as build_balls
from lanes import build as build_lanes


def view(scene, window, target, offset, distance):
    window.scene = scene
    direction = Vector(offset)
    view_rotation = direction.to_track_quat("Z", "Y")
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.clip_end = 1800
                space.region_3d.view_perspective = "ORTHO"
                space.region_3d.view_rotation = view_rotation
                space.region_3d.view_location = target
                space.region_3d.view_distance = distance
                space.shading.type = "MATERIAL"
                space.shading.color_type = "MATERIAL"
                space.shading.use_scene_world = False
                space.shading.use_scene_lights = False
                space.shading.light = "STUDIO"
                space.shading.show_shadows = True
                space.shading.show_cavity = True
                space.shading.cavity_type = "BOTH"
                space.overlay.show_floor = False
                space.overlay.show_axis_x = False
                space.overlay.show_axis_y = False
                space.overlay.show_extras = False
    for obj in scene.objects:
        obj.select_set(False)
    bpy.context.view_layer.objects.active = None


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.context.preferences.filepaths.file_preview_type = "NONE"
    window = bpy.context.window
    balls = window.scene
    balls.name = "01 · Ocean Depths Balls"
    balls["Scale"] = "1 Blender unit = 1 game stud"
    balls["Forward"] = "-Y"
    build_balls(balls)
    lanes = bpy.data.scenes.new("02 · Ocean Depths Training Lanes")
    lanes["Scale"] = "1 Blender unit = 1 game stud"
    lanes["Forward"] = "+Y, start toward goal"
    window.scene = lanes
    with TemporaryDirectory(prefix="ball-hd-studs-",dir=WORK) as maps_dir:
        maps = StudMaps(KIT.parents[1] / "Materials" / "HDStuds", Path(maps_dir))
        build_lanes(lanes, maps)
    view(balls,window,(0,1,.60),(0,-6,5),11.7)
    model = KIT / "model"
    model.mkdir(exist_ok=True)
    result = model / "Ocean-Depths-Balls-and-Training.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(result), compress=True)
    print("Built", result, flush=True)


if __name__ == "__main__":
    main()
