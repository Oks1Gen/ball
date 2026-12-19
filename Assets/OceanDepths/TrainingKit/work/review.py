"""Render the saved source and audit models, pivots, packed maps and lanes."""
import json
import os
import sys
from math import sqrt
from pathlib import Path

import bpy
from mathutils import Vector

WORK=Path(__file__).resolve().parent
KIT=WORK.parent
sys.path.insert(0,str(WORK))
from geometry import STUD_STEP, material
from lanes import GOAL_HEIGHT, GOAL_WIDTH, PITCH_WIDTH, SPACING, STRIP_LENGTHS
from balls import BALL_NAMES


def scene_points(obj):
    eo=obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    return [eo.matrix_world@v.co for v in eo.data.vertices]


def check(balls, lanes):
    findings={"balls": [], "lanes": [], "images": []}
    window=bpy.context.window
    assert len(balls.collection.children)==10
    assert len(lanes.collection.children)==7
    assert not [o.name for o in bpy.data.objects if o.type in {"CAMERA","LIGHT"}]
    window.scene=balls
    for i,coll in enumerate(balls.collection.children):
        assert coll.name==f"{i+1:02d} {BALL_NAMES[i]}"
        root=coll.objects[coll.name]
        geos=[o for o in coll.objects if o.type=="MESH"]
        verts=[v for obj in geos for v in scene_points(obj)]
        deviations=[(v-root.location).length for v in verts]
        outer=max(deviations)
        bottom=min(v.z for v in verts)
        tri_counts=[]
        for obj in geos:
            g=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
            assert all(p.area>1e-12 for p in obj.data.polygons), obj.name
            g.calc_loop_triangles()
            tri_counts.append(len(g.loop_triangles))
        diameters=[round(max(v[i] for v in verts)-min(v[i] for v in verts),4) for i in range(3)]
        assert abs(.729-outer)<.0001, (coll.name,outer)
        assert min(diameters)>1.33, (coll.name,diameters)
        assert .0<=bottom<.075, (coll.name,bottom)
        assert max(tri_counts)<10000 and all(n>0 for n in tri_counts)
        findings["balls"].append({
            "name":coll.name, "mesh_count":len(geos), "triangles":sum(tri_counts),
            "largest_mesh":max(tri_counts), "model_diameter":round(2*outer,4),
            "xyz_bounds":diameters,"bottom":round(bottom,5)
        })
    window.scene=lanes
    all_found=[]
    for i,c in enumerate(lanes.collection.children):
        root=c.objects[c.name]
        length=STRIP_LENGTHS[i]
        assert root["PitchLength"]==length and root["PitchWidth"]==PITCH_WIDTH
        assert abs(root.location.x-(i-3)*SPACING)<.00001
        strips=sorted([o for o in c.objects if o.name.startswith("HD Studs ·")],key=lambda o:o.location.y)
        assert strips[0].name.startswith("HD Studs · entry course")
        edge=-length/2
        for o in strips:
            dx,dy,_=o.dimensions
            assert abs(dx-7.2)<1e-5
            assert abs(o.location.y-dy/2-edge)<1e-5, (c.name,o.name,edge)
            assert abs(dy/STUD_STEP-round(dy/STUD_STEP))<1e-5
            assert o["StudPitch"]==STUD_STEP
            for loop_id in o.data.polygons[1].loop_indices:
                loop=o.data.loops[loop_id]
                coord=o.data.vertices[loop.vertex_index].co+o.location
                uv=o.data.uv_layers["HDStuds_4x4"].data[loop_id].uv
                assert abs(uv.x-(coord.x+3.6)/(4*STUD_STEP))<1e-5
                assert abs(uv.y-(coord.y+length/2)/(4*STUD_STEP))<1e-5
            edge+=dy
        if edge<length/2-1e-5:
            trim=next(o for o in c.objects if o.name.startswith("End drainage"))
            assert abs(trim.location.y-trim.dimensions.y/2-edge)<1e-5
            assert abs(trim.location.y+trim.dimensions.y/2-length/2)<1e-5
        else:
            assert abs(edge-length/2)<1e-5
        anchor=next(o for o in c.objects if o.name.startswith("Anchor · Goal target"))
        assert anchor["GameNetWidth"]==GOAL_WIDTH and anchor["GameNetHeight"]==GOAL_HEIGHT
        footing=next(o for o in c.objects if o.name.startswith("Foundation · full footing"))
        y_floor=footing.location.y+footing.dimensions.y/2
        assert anchor.location.y<y_floor-1.8
        facade=[o for o in c.objects if o.type=="MESH" and not o.name.startswith(
            ("Foundation","HD Studs","Floor","Low curb","Curb","Goal","Net","Pitch"))]
        max_x=0.0
        for o in facade:
            ps=scene_points(o)
            max_x=max(max_x,max(abs(p.x-root.location.x) for p in ps))
            if o.name.startswith(("Reef ·","Kelp ·","Fleet ·","City ·","Canyon ·","Vents ·","Grotto ·")):
                # Decorations may flank the entrance, or start beyond the
                # end line. No high decoration belongs over the playable run.
                assert not any(abs(p.x-root.location.x)<2.52 and p.z>.28
                               and p.y<anchor.matrix_world.translation.y-.47 for p in ps), o.name
        assert max_x < SPACING/2
        anchors=[o for o in c.objects if o.name.startswith("VFX_Vent_Smoke_")]
        if anchors:
            for o in facade:
                if o.name.startswith(("Vents · Faceted basalt chimney", "Vents · Red copper collar")):
                    ps=scene_points(o)
                    assert min(p.y for p in ps)>anchor.matrix_world.translation.y+.79
            for o in anchors:
                assert o.location.y>anchor.location.y+.79 and o.location.z>3.0
                assert o["RobloxParticleDirection"]=="Up" and o["MouthRadiusY"]>0
        all_found.extend(anchors)
        findings["lanes"].append({"name":c.name,"length":length,"width":PITCH_WIDTH,
            "stud_rows":int((length+1e-5)/STUD_STEP),"texture_strips":len(strips),
            "decor_max_half_width":round(max_x,3),"anchors":[
                {"name":o.name,"xyz_local":[round(x,4) for x in o.location]}
                for o in anchors]})
    assert len(all_found)==3 and all(o.name.startswith("VFX_Vent_Smoke_") for o in all_found)
    for image in bpy.data.images:
        if image.name=="Render Result":
            continue
        assert image.packed_file and min(image.size)>0,image.name
        findings["images"].append({"name": image.name, "size": list(image.size),
            "bytes_embedded": image.packed_file.size, "colorspace":image.colorspace_settings.name})
    assert len(findings["images"])==22
    assert all(bool(i["bytes_embedded"]) for i in findings["images"])
    (WORK/"verification.json").write_text(json.dumps(findings,indent=2,ensure_ascii=False),encoding="utf8")
    print("Verified 10 balls, 7 lanes, 3 VFX markers and 22 packed maps",flush=True)


def stage(scene, collections, ground_z):
    bpy.context.window.scene=scene
    for coll in scene.collection.children:
        coll.hide_render=coll not in collections
    previous=bpy.data.collections.get("Review only")
    if previous:
        for o in list(previous.objects):
            bpy.data.objects.remove(o,do_unlink=True)
        bpy.data.collections.remove(previous)
    render_coll=bpy.data.collections.new("Review only")
    scene.collection.children.link(render_coll)
    scene.render.engine=os.environ.get("OCEAN_REVIEW_ENGINE","CYCLES")
    scene.cycles.samples=12
    scene.cycles.use_denoising=True
    scene.cycles.diffuse_bounces=2
    scene.cycles.glossy_bounces=3
    scene.cycles.max_bounces=5
    scene.render.threads_mode="FIXED"
    scene.render.threads=8
    scene.render.image_settings.file_format="PNG"
    scene.render.resolution_percentage=100
    scene.view_settings.view_transform="AgX"
    scene.view_settings.look="AgX - Medium High Contrast"
    world=bpy.data.worlds.new("Studio ambience")
    world.use_nodes=True
    world.node_tree.nodes.get("Background").inputs[0].default_value=(.39,.47,.62,1)
    world.node_tree.nodes.get("Background").inputs[1].default_value=.33
    scene.world=world
    mesh=bpy.data.meshes.new("Stage ground")
    mesh.from_pydata([(-300,-300,ground_z),(300,-300,ground_z),(300,300,ground_z),
                     (-300,300,ground_z)],[],[(0,1,2,3)])
    mesh.materials.append(material("Review · neutral blue-grey", "8295AD", .73))
    plane=bpy.data.objects.new("Stage ground",mesh)
    render_coll.objects.link(plane)
    return render_coll


def render(scene, collections, target, camera_offset, scale, resolution, filename, power=1, ground=-.005):
    coll=stage(scene,collections,ground)
    target=Vector(target)
    camera=bpy.data.cameras.new("Orthographic review")
    cam=bpy.data.objects.new("Orthographic review",camera)
    coll.objects.link(cam)
    cam.location=target+Vector(camera_offset)
    cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler()
    cam.data.type="ORTHO"
    cam.data.ortho_scale=scale
    cam.data.clip_end=1500
    scene.camera=cam
    spread=sqrt(power)
    for name,offset,size,energy,color in (
        ("Key",(-5,-6,10),8.0,1120,(1,.92,.85)),
        ("Sky fill",(6,-2,7),6.5,510,(.80,.90,1)),
        ("Rim",(0,7,9),6,735,(.94,.97,1)),
    ):
        data=bpy.data.lights.new(name,"AREA")
        data.energy=energy*power
        data.size=size*spread
        data.color=color
        o=bpy.data.objects.new(name,data)
        coll.objects.link(o)
        o.location=target+Vector(offset)*spread
        o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
    scene.render.resolution_x,scene.render.resolution_y=resolution
    scene.render.filepath=str(WORK/"renders"/filename)
    bpy.ops.render.render(write_still=True)


def main():
    mode=sys.argv[sys.argv.index("--")+1] if "--" in sys.argv else "main"
    bpy.ops.wm.open_mainfile(filepath=str(KIT/"model"/"Ocean-Depths-Balls-and-Training.blend"))
    balls,lanes=sorted(bpy.data.scenes,key=lambda s:s.name)
    all_balls=list(balls.collection.children)
    all_lanes=list(lanes.collection.children)
    (WORK/"renders").mkdir(exist_ok=True)
    if mode=="verify":
        check(balls,lanes)
    if mode in {"main","all"}:
        render(balls,all_balls,(0,.95,.65),(0,-9,10),9.4,(1400,650),"balls-front.png")
        render(balls,all_balls,(0,.95,.65),(3,9,8),10,(1400,650),"balls-back.png")
        render(lanes,all_lanes,(0,17,1),(4,-45,48),76,(1650,920),
               "training-overview.png",18,ground=-.525)
    if mode in {"balls","all"}:
        for n,group,y in (("01-05",all_balls[:5],1.89),("06-10",all_balls[5:],0)):
            render(balls,group,(0,y,.73),(0,-8,2.45),9.2,(1600,430),f"balls-{n}.png")
            render(balls,group,(0,y,.73),(0,8,1.9),9.2,(1600,410),f"balls-{n}-reverse.png")
    if mode in {"detail","all"}:
        render(lanes,all_lanes[4:],(20.4,16.1,1.65),(6,-27,29),41,(1350,1130),
               "training-deep.png",7,ground=-.525)
        render(lanes,all_lanes[:4],(-15.3,13.1,1.35),(-5,-27,29),49,(1500,1020),
               "training-shallow.png",8,ground=-.525)
        render(lanes,[all_lanes[5]],(20.4,27.5,2.03),(8,-12,3.9),16,(1200,790),
               "training-vents-goal.png",2,ground=-.525)
        render(lanes,[all_lanes[0]],(-30.6,2.3,.0),(5,-6,3.6),11,(1000,680),
               "training-studs-entry.png",2,ground=-.525)
    if mode in {"turntable","all"}:
        for filename,offset in (("balls-right.png",(8,0,5)),("balls-left.png",(-8,0,5)),
                                ("balls-top.png",(0,-.00001,9))):
            render(balls, all_balls,(0,.95,.72),offset,10,(1250,840),filename)


if __name__=="__main__":
    main()
