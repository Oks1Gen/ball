"""Create the complete low-poly kit in Blender without altering existing scenes."""
import json
import sys
from pathlib import Path

import bpy
from mathutils import Vector

WORK=Path(__file__).resolve().parent
KIT=WORK.parent
sys.path[:0]=[str(WORK),str(KIT.parent/"TrainingKit"/"work")]
import geometry as g
from designs import MODELS
from meshkit import triangulate

RADIUS=.729
SCENE="Ocean Depths · Approved Low Poly Balls"


def layout(scene):
    bpy.context.window.scene=scene
    orientation=Vector((0,-8,6)).to_track_quat("Z","Y")
    for area in bpy.context.window.screen.areas:
        if area.type=="VIEW_3D":
            space=area.spaces.active
            space.region_3d.view_location=(0,.98,.72)
            space.region_3d.view_rotation=orientation
            space.region_3d.view_distance=10.7
            space.region_3d.view_perspective="ORTHO"
            space.overlay.show_floor=False
            space.overlay.show_axis_x=False
            space.overlay.show_axis_y=False
            space.overlay.show_extras=False
            space.shading.type="MATERIAL"
            space.shading.use_scene_world=False
            space.shading.use_scene_lights=False


def build(scene):
    bpy.context.window.scene=scene
    scene.name=SCENE
    scene["Art Direction"]="World1 Low Poly V2 · true triangles and flat normals"
    scene["Collection"]="Ocean Depths approved positions 01–10"
    scene["Reference"]="Assets/OceanDepths/Concepts/2026-11-27-approved-balls/ocean-depths-approved-balls.png"
    verification=[]
    for index,(name,fn) in enumerate(MODELS):
        coll,root=g.assembly(scene,f"{index+1:02d} {name}",((index%5-2)*1.79,2.14*(index//5),0))
        root["NominalDiameterStud"]=2*RADIUS
        root["GameSlot"]=index+1
        fn()
        bpy.context.view_layer.update()
        deps=bpy.context.evaluated_depsgraph_get()
        for obj in coll.objects:
            if obj.type=="MESH":
                triangulate(obj,deps)
        bpy.context.view_layer.update()
        parts=[o for o in coll.objects if o.type=="MESH"]
        relative=[o.matrix_world@v.co-root.location for o in parts for v in o.data.vertices]
        scale=RADIUS/max(v.length for v in relative)
        root.scale=(scale,)*3
        root.location.z=-min(v.z for v in relative)*scale
        verification.append({"slot":index+1,"name":name,"triangles":sum(len(o.data.polygons) for o in parts),
                             "mesh_parts":len(parts)})
        print(verification[-1],flush=True)
    layout(scene)
    for o in scene.objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active=None
    return verification


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.context.preferences.filepaths.file_preview_type="NONE"
    results=build(bpy.context.window.scene)
    out=KIT/"model"
    out.mkdir(exist_ok=True)
    path=out/"Ocean-Depths-Approved-Low-Poly-v2.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(path),compress=True)
    (WORK/"build.json").write_text(json.dumps(results,indent=2),encoding="utf8")


if __name__=="__main__":
    main()
