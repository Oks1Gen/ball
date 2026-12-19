"""Verify the source geometry and render the approved pack from five directions."""
from importlib.util import module_from_spec, spec_from_file_location
import json
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector

WORK=Path(__file__).resolve().parent
KIT=WORK.parent
SHARED=KIT.parent/"TrainingKit"/"work"
sys.path[:0]=[str(WORK),str(SHARED)]
from build import RADIUS, SCENE
from designs import MODELS


def load_stage():
    spec=spec_from_file_location("training_render_stage",SHARED/"review.py")
    stage=module_from_spec(spec)
    spec.loader.exec_module(stage)
    stage.WORK=WORK
    return stage.render


def verify(scene):
    assert len(bpy.data.scenes)==1 and scene.name==SCENE
    assert len(scene.collection.children)==len(MODELS)
    assert not any(o.type in {"LIGHT","CAMERA"} for o in bpy.data.objects)
    data=[]
    for i,(name,_) in enumerate(MODELS):
        key=f"{i+1:02d} {name}"
        coll=scene.collection.children[key]
        root=coll.objects[key]
        parts=[o for o in coll.objects if o.type=="MESH"]
        assert set(root.children)==set(parts)
        assert root["GameSlot"]==i+1
        assert not any(o.modifiers for o in parts)
        for obj in parts:
            assert len(obj.data.polygons)>0,obj.name
            assert all(len(p.vertices)==3 and not p.use_smooth and p.area>1e-10
                       for p in obj.data.polygons),obj.name
        vertices=[o.matrix_world@v.co for o in parts for v in o.data.vertices]
        radius=max((v-root.location).length for v in vertices)
        bounds=[round(max(v[k] for v in vertices)-min(v[k] for v in vertices),4)
                for k in range(3)]
        assert abs(radius-RADIUS)<1e-5,(name,radius)
        assert min(bounds)>1.28,(name,bounds)
        assert abs(min(v.z for v in vertices))<1e-5
        tris=sum(len(o.data.polygons) for o in parts)
        assert tris<10000
        data.append({"slot":i+1,"name":name,"triangles":tris,"mesh_parts":len(parts),
                     "max_diameter":round(2*radius,4),"dimensions":bounds})
    (WORK/"verification.json").write_text(json.dumps(data,indent=2),encoding="utf8")
    print("10 balls verified; all mesh faces flat triangles; 1.458 stud nominal diameter",flush=True)


def shots(scene, mode):
    os.environ.setdefault("OCEAN_REVIEW_ENGINE","BLENDER_EEVEE")
    r=load_stage()
    path=WORK/"renders"
    path.mkdir(exist_ok=True)
    cols=list(scene.collection.children)
    if mode=="glass":
        jelly=cols[7]
        center=jelly.objects[jelly.name].location.copy()
        revision="v2" if Path(bpy.data.filepath).stem.endswith("-v2") else "v1"
        r(scene,[jelly],center,(0,-8.4,1.25),2.0,(800,800),f"jelly-glass-{revision}.png")
        return
    profiles=[(cols[:5],0,"01-05"),(cols[5:],2.14,"06-10")]
    angles=(("front",0),("right",-90),("back",180),("left",90))
    if mode=="front":
        angles=angles[:1]
    for label,angle in angles:
        for coll in cols:
            coll.objects[coll.name].rotation_euler.z=angle*3.141592653589793/180
        bpy.context.view_layer.update()
        for group,y,id_range in profiles:
            r(scene,group,(0,y,.729),(0,-8.4,2.72),9.28,(1640,460),
              f"{label}-{id_range}.png")
    if mode=="all":
        for coll in cols:
            coll.objects[coll.name].rotation_euler.z=0
        bpy.context.view_layer.update()
        r(scene,cols,(0,1.07,.729),(0,-.0001,8),9.4,(1640,740),"top.png")
        r(scene,cols,(0,1.07,.70),(0,-8.4,7.5),9.4,(1640,760),"overview.png")


def main():
    mode=sys.argv[sys.argv.index("--")+1] if "--" in sys.argv else "verify"
    scene=bpy.context.scene
    verify(scene)
    if mode!="verify":
        shots(scene,mode)


if __name__=="__main__":
    main()
