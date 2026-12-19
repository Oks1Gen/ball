"""Export the approved kit and check object hierarchies and dimensions on re-import."""
import json
from pathlib import Path

import bpy
from mathutils import Vector

WORK=Path(__file__).resolve().parent


def describe(scene):
    bpy.context.window.scene=scene
    bpy.context.view_layer.update()
    data=[]
    for root in sorted((o for o in scene.objects if o.type=="EMPTY" and not o.parent),
                       key=lambda o:o.name):
        meshes=[o for o in root.children_recursive if o.type=="MESH"]
        if not meshes:
            continue
        bounds=[o.matrix_world@Vector(v) for o in meshes for v in o.bound_box]
        dims=[max(v[i] for v in bounds)-min(v[i] for v in bounds) for i in range(3)]
        data.append({
            "name":root.name,"meshes":len(meshes),
            "triangles":sum(len(p.vertices)-2 for o in meshes for p in o.data.polygons),
            "dimensions":dims,
        })
    return data


def compare(source, imported, extension):
    assert len(imported)==len(source)==10
    for expected,actual in zip(source,imported):
        assert actual["name"].startswith(expected["name"][:2]),actual
        assert actual["triangles"]==expected["triangles"],(extension,expected,actual)
        assert actual["meshes"]==expected["meshes"],(extension,expected,actual)
        assert max(abs(a-b) for a,b in zip(actual["dimensions"],expected["dimensions"]))<.005


def glass_signature(scene):
    shell=next(obj for obj in scene.objects if obj.name.startswith("Flat shaded amethyst window hull"))
    material=shell.data.materials[0]
    shader=next(node for node in material.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
    return {
        "alpha":round(shader.inputs["Alpha"].default_value,4),
        "render_method":material.surface_render_method,
        "backface_culling":material.use_backface_culling,
    }


def run():
    source_file=Path(bpy.data.filepath)
    original_glass=glass_signature(bpy.context.scene)
    source=describe(bpy.context.scene)
    exports={}
    glass_results={"blend":original_glass}
    for extension in ("glb","fbx"):
        file=source_file.with_suffix("."+extension)
        if extension=="glb":
            bpy.ops.export_scene.gltf(filepath=str(file),export_format="GLB",export_animations=False)
        else:
            bpy.ops.export_scene.fbx(filepath=str(file),object_types={"EMPTY","MESH"},
                                     bake_anim=False,use_mesh_modifiers=False,mesh_smooth_type="FACE")
        exports[extension]=file
    for extension,file in exports.items():
        imported=bpy.data.scenes.new("Round trip "+extension)
        bpy.context.window.scene=imported
        if extension=="glb":
            bpy.ops.import_scene.gltf(filepath=str(file))
        else:
            bpy.ops.import_scene.fbx(filepath=str(file))
        data=describe(imported)
        compare(source,data,extension)
        glass=glass_signature(imported)
        assert abs(glass["alpha"]-original_glass["alpha"])<.0002,(extension,glass)
        if extension=="glb":
            assert glass["backface_culling"]==original_glass["backface_culling"],glass
        glass_results[extension]=glass
        print(extension.upper(), "10 roots, same mesh counts, triangle counts and bounds",
              "| jelly glass:",glass,flush=True)
    (WORK/"export-verification.json").write_text(json.dumps({
        "files":{k:p.name for k,p in exports.items()},"jelly_glass":glass_results,
    },indent=2),encoding="utf8")


if __name__=="__main__":
    run()
