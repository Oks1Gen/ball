"""Build the 30 editable Ocean Depths pets in Blender.

Use build_gallery() in an existing session. Running as a script with --output
saves the gallery as a standalone Blender file.
"""

import argparse
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector


SCENE_NAME = "Ocean Depths Pets"
BODY_CENTER = 1.2
FRONT = (Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((0, -1, 0)))
SIDE = (Vector((0, 1, 0)), Vector((0, 0, 1)), Vector((1, 0, 0)))
TOP = (Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))

CREAM = "FFEAC9"
GOLD = "FFC331"
SUN = "FFE675"
MOUTH = "40233C"
PINK = "FF8AA0"
PEARL = "FFF4DD"
CYAN = "49E6FA"

MATERIALS = {}


def srgb(hex_color):
    values = [int(hex_color[i:i+2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in values)


def material(color, finish="vinyl"):
    key = (color, finish)
    if key in MATERIALS:
        return MATERIALS[key]
    name = f"OD {finish.title()} · {color}"
    existing = bpy.data.materials.get(name)
    if existing is not None:
        MATERIALS[key] = existing
        return existing
    rgb = srgb(color)
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*rgb, 1)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    shader = nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Roughness"].default_value = .32
    shader.inputs["Coat Weight"].default_value = .2
    shader.inputs["Coat Roughness"].default_value = .24
    shader.inputs["Specular IOR Level"].default_value = .34
    if finish == "gold":
        shader.inputs["Metallic"].default_value = .35
        shader.inputs["Roughness"].default_value = .27
    elif finish == "pearl":
        shader.inputs["Metallic"].default_value = .14
        shader.inputs["Coat Weight"].default_value = .46
        shader.inputs["Roughness"].default_value = .24
    elif finish == "light":
        shader.inputs["Emission Color"].default_value = (*rgb, 1)
        shader.inputs["Emission Strength"].default_value = .38
    elif finish == "eye":
        shader.inputs["Roughness"].default_value = .2
        shader.inputs["Coat Weight"].default_value = .36
        coord = nodes.new("ShaderNodeTexCoord")
        axes = nodes.new("ShaderNodeSeparateXYZ")
        ramp = nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.elements[0].color = (*[.42 + c * .58 for c in rgb], 1)
        ramp.color_ramp.elements[1].color = (*[c * .15 for c in rgb], 1)
        ramp.color_ramp.elements.new(.35).color = (*rgb, 1)
        links.new(coord.outputs["Generated"], axes.inputs[0])
        links.new(axes.outputs["Z"], ramp.inputs[0])
        links.new(ramp.outputs[0], shader.inputs["Base Color"])
    elif finish in {"gel", "bubble"}:
        shader.inputs["Roughness"].default_value = .22
        shader.inputs["Coat Weight"].default_value = .6
        shader.inputs["Transmission Weight"].default_value = .13
        transparent = nodes.new("ShaderNodeBsdfTransparent")
        mix = nodes.new("ShaderNodeMixShader")
        mix.inputs[0].default_value = .21 if finish == "gel" else .38
        links.new(shader.outputs[0], mix.inputs[1])
        links.new(transparent.outputs[0], mix.inputs[2])
        links.new(mix.outputs[0], nodes.get("Material Output").inputs[0])
    MATERIALS[key] = mat
    return mat


def mesh_object(pet, name, verts, faces, color, finish="vinyl", smooth=True):
    mesh = bpy.data.meshes.new(f"{pet.name} · {name}")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    pet.collection.objects.link(obj)
    obj.parent = pet.root
    obj.data.materials.append(material(color, finish))
    if smooth:
        for poly in mesh.polygons:
            poly.use_smooth = True
    return obj


def box(pet, name, position, size, color, radius=.20, finish="vinyl"):
    x, y, z = (length / 2 for length in size)
    corners = [(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),
               (-x,-y,z),(x,-y,z),(x,y,z),(-x,y,z)]
    faces = [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
    obj = mesh_object(pet, name, corners, faces, color, finish)
    obj.location = position
    bevel = obj.modifiers.new("Soft bevel", "BEVEL")
    bevel.width = radius
    bevel.segments = 6
    bevel.harden_normals = True
    normals = obj.modifiers.new("Flat face shading", "WEIGHTED_NORMAL")
    normals.keep_sharp = True
    return obj


def sphere(pet, name, position, scale, color, finish="vinyl", rotation=None):
    longest = max(scale)
    segments, rings = (32,16) if longest >= .55 else (24,12) if longest >= .21 else (16,8)
    verts = [(0, 0, 1)]
    for i in range(1, rings):
        latitude = math.pi * i / rings
        for j in range(segments):
            angle = math.tau * j / segments
            verts.append((math.sin(latitude) * math.cos(angle),
                          math.sin(latitude) * math.sin(angle), math.cos(latitude)))
    verts.append((0, 0, -1))
    faces = []
    for j in range(segments):
        nxt = (j + 1) % segments
        faces.append((0, 1+j, 1+nxt))
        for i in range(rings - 2):
            a = 1 + i * segments
            faces.append((a+j, a+segments+j, a+segments+nxt, a+nxt))
        a = 1 + (rings - 2) * segments
        faces.append((a+j, len(verts)-1, a+nxt))
    obj = mesh_object(pet, name, verts, faces, color, finish)
    obj.location = position
    obj.scale = scale
    if rotation is not None:
        obj.rotation_euler = rotation
    return obj


def sample_path(points, steps=5, loop=False):
    points = [Vector(point) for point in points]
    count = len(points)
    result = []
    for i in range(count if loop else count - 1):
        a = points[(i - 1) % count] if loop or i else points[0]
        b = points[i]
        c = points[(i + 1) % count]
        d = points[(i + 2) % count] if loop or i + 2 < count else points[-1]
        for sub in range(steps):
            t = sub / steps
            tangent_b = (c - a) * .40
            tangent_c = (d - b) * .40
            result.append(
                (2*t**3-3*t**2+1)*b + (t**3-2*t**2+t)*tangent_b
                + (-2*t**3+3*t**2)*c + (t**3-t**2)*tangent_c)
    if not loop:
        result.append(points[-1])
    return result


def profile(pet, name, shape, center, depth, color, plane=FRONT, finish="vinyl",
            mirror=False, smooth=True, sweep=0.0):
    outline = sample_path(shape, steps=4, loop=True) if smooth else [Vector(p) for p in shape]
    sign = -1 if mirror else 1
    u, v, n = plane
    origin = Vector(center)
    points = []
    section = ((.36,-.92),(.78,-.66),(.96,-.32),(1,0),
               (.96,.32),(.78,.66),(.36,.92)) if smooth else ((.88,-1),(1,-.55),(1,.55),(.88,1))
    for shrink, thick in section:
        for x, y in outline:
            points.append(origin + u * (x*shrink*sign) + v * (y*shrink)
                          + n * (thick*depth + abs(x)*sweep))
    faces = [tuple(reversed(range(len(outline))))]
    for i in range(len(section) - 1):
        for j in range(len(outline)):
            a = i * len(outline)
            b = (i + 1) * len(outline)
            nxt = (j + 1) % len(outline)
            faces.append((a+j, a+nxt, b+nxt, b+j))
    end = (len(section)-1) * len(outline)
    faces.append(tuple(range(end,end+len(outline))))
    winding = sum(outline[i].x * outline[(i+1)%len(outline)].y
                  - outline[(i+1)%len(outline)].x * outline[i].y for i in range(len(outline)))
    if winding * sign < 0:
        faces = [tuple(reversed(poly)) for poly in faces]
    return mesh_object(pet, name, points, faces, color, finish, smooth)


def tube(pet, name, anchors, color, finish="vinyl", flatten=1.0, axis=(1,0,0), steps=5):
    samples = sample_path([(*p, r) for p, r in anchors], steps=steps)
    count = 12
    verts, faces = [], []
    axis = Vector(axis).normalized()
    for i, sample in enumerate(samples):
        point = sample.to_3d()
        radius = max(.004, sample.w)
        tangent = (samples[min(i+1,len(samples)-1)] - samples[max(i-1,0)]).to_3d().normalized()
        guide = axis if abs(tangent.dot(axis)) < .96 else Vector((0, 0, 1))
        normal = (guide - guide.dot(tangent) * tangent).normalized()
        binormal = tangent.cross(normal).normalized()
        for j in range(count):
            angle = math.tau * j / count
            verts.append(point + radius * (math.cos(angle)*normal*flatten + math.sin(angle)*binormal))
    faces.append(tuple(reversed(range(count))))
    for i in range(len(samples) - 1):
        for j in range(count):
            a, b, k = i*count, (i+1)*count, (j+1)%count
            faces.append((a+j,a+k,b+k,b+j))
    end = (len(samples)-1)*count
    faces.append(tuple(range(end,end+count)))
    return mesh_object(pet,name,verts,faces,color,finish)


def path(pet, name, points, radius, color, finish="vinyl", axis=(1,0,0)):
    return tube(pet, name, [(point, radius) for point in points], color, finish, axis=axis, steps=1)


def ellipse_points(rx, ry, origin, plane, steps=48):
    u,v,_ = plane
    return [Vector(origin) + rx*math.cos(math.tau*i/steps)*u + ry*math.sin(math.tau*i/steps)*v
            for i in range(steps+1)]


MASK = [(-.77,-.36),(-.79,-.06),(-.66,.41),(-.43,.52),(-.20,.43),
        (0,.225),(.20,.43),(.43,.52),(.66,.41),(.79,-.06),(.77,-.36),
        (.58,-.48),(0,-.50),(-.58,-.48)]


class Pet:
    def __init__(self, group, index, name, color, iris, finish="vinyl"):
        self.name = name
        self.color = color
        self.iris = iris
        self.finish = finish
        self.collection = bpy.data.collections.new(f"{index:02d} · {name}")
        group.children.link(self.collection)
        self.root = bpy.data.objects.new(name, None)
        self.root.empty_display_size = .28
        self.root.empty_display_type = "PLAIN_AXES"
        self.collection.objects.link(self.root)
        self.root["pet_number"] = index
        self.root["body_edge"] = 2.0
        self.root["forward"] = "-Y"
        self.root["concept"] = f"{group.name} / {name}"
        box(self, "Body", (0,0,BODY_CENTER), (2,2,2), color, .20, finish)

    def face(self, mask=CREAM, mouth="w", cheeks=True, nose=True):
        if mask:
            profile(self, "Face mask", scale_shape(MASK,1.06,1.06), (0,-.994, .94), .033, mask)
        for s, label in ((-1,"L"),(1,"R")):
            x, z = s*.381, 1.09
            sphere(self, f"Eye rim {label}", (x,-1.021,z), (.255,.066,.255), "FFF5DD", "pearl")
            sphere(self, f"Iris {label}", (x,-1.067,z), (.219,.056,.221), self.iris, "eye")
            sphere(self, f"Pupil {label}", (x,-1.106,z+.019), (.165,.038,.170), "231735", "pearl")
            sphere(self, f"Eye catchlight {label}", (x-.069,-1.139,z+.119), (.054,.015,.055), "FFFFFF", "light")
            sphere(self, f"Eye glint {label}", (x+.087,-1.133,z-.070), (.023,.012,.023), "FFFAEF", "light")
            if cheeks:
                sphere(self, f"Cheek {label}", (s*.568,-1.017,.80), (.111,.018,.063), PINK)
        if nose:
            sphere(self, "Tiny nose", (0,-1.039,.876), (.052,.028,.031), "EC927C", "pearl")
        if mouth == "o":
            sphere(self, "Puckered O mouth", (0,-1.025,.779), (.061,.020,.052), MOUTH)
            return
        if mouth == "smile":
            anchors = [((-.117,-1.021,.814),.017),((-.067,-1.025,.764),.021),
                       ((0,-1.027,.749),.022),((.067,-1.025,.764),.021),((.117,-1.021,.814),.017)]
            tube(self,"Smile",anchors,MOUTH,axis=(0,1,0))
            return
        for s in (-1,1):
            tube(self,"Small mouth", [((0,-1.029,.832),.019),((s*.042,-1.026,.764),.020),
                                       ((s*.087,-1.026,.758),.019),((s*.118,-1.022,.795),.016)],
                 MOUTH, axis=(0,1,0))

    def feet(self, color=None, gel=False):
        for x in (-.53,.53):
            for y in (-.57,.57):
                sphere(self,"Soft foot", (x,y,.17), (.225,.26,.18), color or self.color,
                       "gel" if gel else "vinyl")


DORSAL = [(-.64,-.20),(-.31,.18),(.02,.51),(.29,.53),(.29,.20),(.50,-.18)]
BIG_DORSAL = [(-.64,-.23),(-.29,.16),(.12,.64),(.43,.74),(.38,.42),(.37,.13),(.59,-.23)]
FAN = [(-.35,-.08),(-.05,-.43),(.45,-.47),(.67,-.22),(.72,.06),(.62,.34),(.36,.42),(-.12,.24)]
FLIPPER = [(-.29,.06),(.03,.27),(.45,.19),(.76,-.22),(.69,-.40),(.39,-.41),(-.17,-.20)]
BAT_FIN = [(-.25,-.34),(-.19,.17),(.15,.50),(.49,.59),(.84,.36),(1.03,.10),
           (.82,-.03),(.76,-.35),(.50,-.26),(.21,-.45)]
MANTA_FIN = [(-.22,-.31),(-.21,.27),(.01,.34),(.28,.16),(.64,.05),
             (1.13,.19),(1.22,.25),(1.11,-.10),(.88,-.35),(.45,-.48),(.02,-.45)]
CLAW = [(-.38,-.24),(-.15,-.49),(.23,-.50),(.54,-.26),(.56,.16),
        (.47,.46),(.27,.51),(.08,.15),(-.04,.44),(-.24,.41),(-.42,.17)]
FORK = [(-.39,0),(-.08,-.19),(.38,-.62),(.59,-.62),(.51,-.25),
        (.29,0),(.50,.27),(.59,.64),(.38,.64),(-.09,.23)]


def scale_shape(shape, x=1.0, z=1.0):
    return [(a*x,b*z) for a,b in shape]


def dorsal(p, color, shape=DORSAL, center=(0,.05,2.22), size=1.0, finish="vinyl"):
    return profile(p, "Dorsal fin", scale_shape(shape,size,size), center, .11, color, SIDE, finish)


def pair_fins(p, color, shape=FLIPPER, *, y=-.20, z=.93, width=.95, scale=1.0,
              tip=None, sweep=-.2, finish="vinyl", smooth=True):
    for s in (-1,1):
        points = scale_shape(shape,scale,scale)
        profile(p,"Pectoral fin",points,(s*width,y,z),.12,color,FRONT,finish,
                mirror=s < 0, smooth=smooth, sweep=sweep)
        if tip:
            profile(p,"Fin underside",scale_shape(points,.90,.82),
                    (s*(width+.061),y+.060,z-.054),.095,tip,FRONT,finish,
                    mirror=s < 0, smooth=smooth, sweep=sweep)


def side_fan(p, color, *, y=-.18, z=1.02, size=.63, rib=None, finish="vinyl"):
    for s in (-1,1):
        origin = Vector((s*.965,y-.16,z))
        u = Vector((s*.72,.694,0)).normalized()
        v = Vector((0,0,1))
        n = u.cross(v)
        profile(p,"Side fan",scale_shape(FAN,size,size),origin,.113,color,(u,v,n),finish)
        if rib:
            for offset in (-.21,0,.21):
                points = [origin + u*(travel*size) + v*rise + n*s*depth
                          for travel,rise,depth in ((-.12,0,.088),(.18,offset*.60,.103),(.48,offset,.078))]
                path(p,"Fin rib",points,.018,rib,finish)


def vertical_tail(p,color,shape=FORK,center=(0,1.36,1.25),size=1.0,finish="vinyl"):
    profile(p,"Caudal fin",scale_shape(shape,size,size),center,.13,color,SIDE,finish)


def flukes(p, color, *, height=1.69, reach=1.84, scale=1.0, finish="vinyl"):
    tube(p,"Rising tail", [((0,.83,.75),.24),((0,1.23,.79),.23),
                          ((0,reach-.32,height-.36),.18),((0,reach,height),.11)],
         p.color, p.finish, flatten=.74)
    for s in (-1,1):
        obj = sphere(p,"Tail fluke",(s*.24*scale,reach+.056,height+.12*scale),
                     (.37*scale,.25*scale,.14*scale),color,finish,
                     rotation=(.21,s*-.51,s*.28))
        obj.rotation_euler.x += .28


def paw_curls(p, color, *, count=4, finish="vinyl"):
    for i in range(count):
        x = (i - (count-1)/2) * .42
        y = -.70 if i in (0,count-1) else -.78
        tube(p,"Curled foot", [((x,y,.39),.14),((x,y-.10,.20),.17),
                              ((x,y-.28,.15),.16),((x,y-.36,.24),.105),
                              ((x,y-.29,.32),.055)],color,finish)
    for x in (-.55,.55):
        sphere(p,"Rear foot",(x,.58,.17),(.21,.25,.17),color,finish)


def feelers(p,color,tip, *, forward=True, spread=.43, height=.63,
            radius=.085, tip_size=.155, finish="vinyl"):
    for s in (-1,1):
        total = 2.10 + height
        end_y = -.84 if forward else .29
        end = (s*(spread+.11),end_y,total)
        tube(p,"Feeler stem", [((s*spread,-.28,2.10),radius*1.32),
                               ((s*spread,-.32,2.10+height*.54),radius),
                               ((s*(spread+.065),end_y*.66,total+.035),radius*.88),
                               (end,radius*.68)],color,finish,axis=(0,1,0))
        if tip:
            sphere(p,"Feeler tip",end,(tip_size,tip_size,tip_size),tip,"light" if tip == CYAN else "pearl")


def claw_pair(p,color, *, extent=.97,z=1.10, front=-.43,
              size=(1,1),finish="vinyl"):
    for s, scale in zip((-1,1), size):
        x = s*(extent+.28*scale)
        sphere(p,"Claw joint",(s*.961,front+.11,z-.16),(.24,.19,.21),p.color)
        profile(p,"Pincer",scale_shape(CLAW,scale,scale),
                (x,front,z),.20*scale,color,FRONT,finish,mirror=s<0)


def shell_spiral(p, color, ridge, *, center=(0,1.05,1.54), size=(.64,.87,.89),
                 ridged=True, finish="vinyl", glow=False):
    sphere(p,"Shell",center,size,color,finish)
    cx,cy,cz = center
    a,b,c = size
    for s in (-1,1):
        points = []
        for i in range(75):
            t = i/74
            r = .08+.80*t
            angle = .35 + t*math.tau*1.44
            points.append((cx+s*a*math.sqrt(1-r*r),
                           cy+b*r*math.cos(angle),cz+c*r*math.sin(angle)))
        path(p, "Spiral ridge" if ridged else "Inlaid spiral", points,
             .055 if ridged else .037, ridge, "light" if glow else finish)


def curl_tail(p, color, *, start_z=.62, height=2.28, reach=1.76, radius=.23,
              stripe=None, finish="vinyl"):
    points = [((0,.84,start_z),radius*.91),((0,1.23,start_z+.11),radius),
              ((0,reach-.22,height-.61),radius*.96),((0,reach,height-.13),radius),
              ((0,reach+.33,height+.06),radius*.90),((0,reach+.57,height-.13),radius*.79),
              ((0,reach+.52,height-.43),radius*.60),((0,reach+.25,height-.43),radius*.43),
              ((0,reach+.21,height-.26),radius*.22)]
    tube(p,"Coiled tail",points,color,finish,flatten=.75)
    if stripe:
        for s in (-1,1):
            tube(p,"Tail ribbon inset",
                 [((s*r*.70,y,z),r*.26) for (x,y,z),r in points],stripe,finish,flatten=.60)


def guppy(p):
    p.face()
    p.feet(CREAM)
    dorsal(p,GOLD,size=.80)
    side_fan(p,"09AC68",size=.76,rib="65D392")
    for s in (-1,1):
        leaf = [(-.28,0),(-.06,s*.25),(.25,s*.53),(.63,s*.71),
                (.77,s*.61),(.70,s*.32),(.34,s*.10)]
        vertical_tail(p,"078F53",leaf,(0,1.24,1.29))
        for x in (-.087,.087):
            tube(p,"Leaf vein", [((x,1.18,1.30+s*.035),.015),
                                ((x*1.25,1.54,1.30+s*.277),.023),
                                ((x,1.83,1.30+s*.54),.010)],"5CCE7D")


def snail(p):
    p.face()
    p.feet()
    feelers(p,p.color,PEARL,forward=False,height=.48,tip_size=.17)
    shell_spiral(p,"FFB827","F26441",center=(0,1.10,1.59),size=(.70,.93,1.08))


def crab(p):
    p.face(mouth="smile")
    p.feet()
    claw_pair(p,"F85049",z=1.16,front=-.57,size=(1.13,1.13))
    for s in (-1,1):
        for y in (-.12,.40,.69):
            sphere(p,"Side leg",(s*.87,y,.37),(.25,.14,.14),"F27932",
                   rotation=(0,s*.46,s*.22))


def ribbon_horse(p):
    p.face()
    p.feet()
    curl_tail(p,GOLD,height=2.49,reach=1.58,radius=.29,stripe="5FC74C")
    crest = [(-.54,-.13),(-.63,.21),(-.53,.41),(-.29,.34),(-.27,.54),
             (0,.71),(.27,.54),(.29,.34),(.53,.41),(.63,.21),(.54,-.13)]
    profile(p,"Crest rim",crest,(0,.03,2.16),.15,GOLD,FRONT,"gold")
    profile(p,"Green crest",scale_shape(crest,.83,.82),(0,-.035,2.188),.148,"57BD46")
    fins = [(-.25,-.17),(-.04,.22),(.31,.44),(.52,.34),(.51,.10),(.37,0),
            (.55,-.14),(.45,-.38),(.17,-.35)]
    pair_fins(p,GOLD,fins,y=-.23,z=1.02,width=.96,finish="gold",sweep=-.16)
    pair_fins(p,"57BF44",scale_shape(fins,.79,.77),y=-.31,z=1.03,width=1.01,sweep=-.16)


def turtle(p):
    p.face(mouth="smile")
    p.feet("228E60")
    tilt = .19
    origin = Vector((0,.39,2.09))
    u = Vector((1,0,0))
    v = Vector((0,math.cos(tilt),-math.sin(tilt)))
    n = u.cross(v)
    shell_plane = (u,v,n)
    sphere(p,"Carapace",origin,(1.052,1.27,.66),"097759",rotation=(-tilt,0,0))
    path(p,"Gold carapace rim",ellipse_points(1.04,1.26,origin,shell_plane),
         .098,GOLD,"gold",axis=(0,0,1))
    for i in range(6):
        angle = math.tau*i/6.0
        points = [origin + u*1.052*math.cos(a)*math.cos(angle)
                  + v*1.27*math.cos(a)*math.sin(angle) + n*.66*math.sin(a)
                  for a in (.19,.31,.43,.55,.67,.79,.91,.99)]
        path(p,"Shell seam",points,.018,"095D46")
    top_hex = [(.43*math.cos(math.tau*i/6),.50*math.sin(math.tau*i/6)) for i in range(6)]
    profile(p,"Crown scute",top_hex,origin+.15*v+.624*n,.061,GOLD,shell_plane,"gold",smooth=False)
    pair_fins(p,"22BD76",y=-.60,z=.64,scale=1.00,tip=GOLD,sweep=-.13)
    pair_fins(p,"23A66B",y=.64,z=.51,scale=.61,sweep=-.08)
    tube(p,"Short tail",[ ((0,.84,.61),.151),((0,1.15,.60),.14),
                           ((0,1.44,.67),.10),((0,1.60,.79),.022) ],"20A976")


def shark(p):
    p.face(mouth="smile",nose=False)
    p.feet("2EA7F5")
    dorsal(p,"1748BD",center=(0,.035,2.24),size=1.11)
    pair_fins(p,"164CCB",y=-.20,z=.93,scale=.66)
    vertical_tail(p,"113C9F",center=(0,1.30,1.18),size=1.07)
    for s in (-1,1):
        for i in range(3):
            y = -.52+.103*i
            tube(p,"Gill mark", [((s*1.005,y,1.12),.008),((s*1.005,y+.014,1.03),.016),
                                 ((s*1.005,y+.036,.96),.008)],"1841A7",axis=(1,0,0))


def manta(p):
    p.face()
    p.feet("2388DB")
    pair_fins(p,"7041DB",MANTA_FIN,y=.06,z=1.17,scale=1.04,tip="2BDDDD",sweep=-.33)
    for s in (-1,1):
        tube(p,"Rolled cephalic fin", [((s*.71,-.84,1.96),.18),((s*.68,-.94,2.155),.163),
                                      ((s*.53,-1.024,2.206),.134),((s*.42,-1.057,2.13),.102),
                                      ((s*.49,-1.076,2.04),.075)],"B496F7",axis=(0,1,0))
    for y in (-.34,-.07):
        tube(p,"Dorsal marking",[((-.48,y,2.204),.034),((0,y+.022,2.205),.046),
                                ((.48,y,2.204),.034)],"9F7AE8",axis=(0,0,1),flatten=.29)
    tube(p,"Whip tail",[ ((0,.84,1.48),.16),((0,1.43,1.56),.142),
                         ((0,1.93,1.84),.099),((0,2.16,2.21),.061),
                         ((0,2.42,2.33),.017) ],"6740CC")


def narwhal(p):
    p.face()
    p.feet("243C99")
    pair_fins(p,"214599",y=-.17,z=.78,scale=.70)
    flukes(p,"26437F",height=1.76,reach=1.85,scale=.83)
    origin = Vector((0,-.66,2.07))
    end = Vector((0,-1.32,3.05))
    tube(p,"Pearl tusk",[(origin,.232),(origin.lerp(end,.33),.164),
                       (origin.lerp(end,.72),.084),(end,.017)],PEARL,"pearl")
    delta = (end-origin).normalized()
    u = Vector((1,0,0))
    v = delta.cross(u)
    points = []
    for i in range(91):
        t = .14+.78*i/90
        angle = math.tau * 2.75 * t
        r = .228*(1-t)+.008
        points.append(origin.lerp(end,t)+r*(math.cos(angle)*u+math.sin(angle)*v))
    path(p,"Lilac tusk spiral",points,.024,"C299E9","pearl")
    for s in (-1,1):
        for i,(y,z,r) in enumerate(((.35,1.13,.31),(.24,1.63,.112),(.44,1.79,.082))):
            sphere(p,f"Pearl flank marking {i+1}",(s*.996,y,z),(.016,r*1.15,r*.84),PEARL,"pearl",
                   rotation=(.34,0,0))


def orca(p):
    p.face(mask="FCEDD9",nose=False)
    p.feet("243668")
    dorsal(p,"2A61BD",shape=BIG_DORSAL,center=(0,.04,2.27),size=1.06)
    pair_fins(p,"243A81",y=-.02,z=.73,scale=.90,sweep=-.34)
    flukes(p,"2C447E",height=1.59,reach=1.96,scale=1.16)
    for s in (-1,1):
        sphere(p,"White eye patch on flank",(s*1.002,.11,1.51),(.015,.47,.192),
               "FFF3E0",rotation=(.40,0,0))


def leviathan(p):
    p.face(mask="FFF0CA")
    p.feet("147A82")
    pair_fins(p,"0C9BBD",BAT_FIN,y=.22,z=1.34,width=.94,scale=1.06,tip=CYAN,sweep=-.29)
    for s in (-1,1):
        base = (s*.54,-.18,2.08)
        tip = (s*.74,-.05,2.94)
        tube(p,"Pearl horn",[ (base,.252),((s*.74,-.19,2.30),.22),
                               ((s*.82,-.15,2.59),.16),(tip,.09) ],"0C8793",axis=(0,1,0))
        sphere(p,"Horn pearl",tip,(.16,.16,.16),PEARL,"pearl")
        tube(p,"Fin ray",[ ((s*1.01,.13,1.26),.042),((s*1.39,.24,1.48),.038),
                            ((s*1.66,.35,1.68),.013) ],CYAN,"light",axis=(0,1,0))
    crest = [(-.46,-.04),(-.25,.065),(-.09,.013),(0,.22),(.09,.013),
             (.25,.065),(.46,-.04),(.21,-.08),(0,-.21),(-.21,-.08)]
    profile(p,"Pearl brow crest",crest,(0,-1.005,1.78),.025,PEARL,FRONT,"pearl")
    tube(p,"High tide tail",[ ((0,.74,.65),.26),((0,1.22,.76),.27),
                              ((0,1.72,1.18),.22),((0,1.95,1.88),.14),
                              ((0,2.04,2.15),.13) ],p.color,flatten=.75)
    crown_tail = [(-.73,.51),(-.69,.68),(-.44,.45),(-.21,.47),(0,.23),(.21,.47),
                  (.44,.45),(.69,.68),(.73,.51),(.55,.12),(0,-.27),(-.55,.12)]
    profile(p,"Gilded caudal crown",crown_tail,(0,2.01,2.27),.127,GOLD,FRONT,"gold",sweep=-.30)
    profile(p,"Teal caudal inset",scale_shape(crown_tail,.88,.84),(0,2.02,2.29),
            .14,"19A4AC",FRONT,sweep=-.30)


def puffer(p):
    p.face(mouth="o",nose=False)
    p.feet()
    side_fan(p,GOLD,rib="FFDF71",size=.77)
    vertical_tail(p,"F18437",FAN,center=(0,1.29,1.15),size=.85)
    for x in (-.65,0,.65):
        for y in (-.52,.46):
            tube(p,"Blunt ivory spine", [((x,y,2.14),.160),((x,y,2.26),.126),
                                         ((x,y,2.43),.057),((x,y,2.47),.011)],
                 PEARL,"pearl",axis=(1,0,0))


def clam(p):
    p.face()
    p.feet("F47782")
    blade = [(-.15,-.56),(-.42,-.47),(-.56,-.16),(-.55,.14),(-.40,.44),
             (-.22,.66),(0,.71),(.22,.66),(.40,.44),(.55,.14),(.56,-.16),(.42,-.47),(.15,-.56)]
    for i in range(7):
        angle = (i-3)*.40
        points = [(x*math.cos(angle)+z*math.sin(angle),
                   -x*math.sin(angle)+z*math.cos(angle)) for x,z in scale_shape(blade,.79,1.28)]
        center = (.74*math.sin(angle), 1.086+.07*abs(i-3), 1.52+.37*math.cos(angle))
        shades = ("ED2076","EB377A","F54185","F2498D","F54185","EB377A","ED2076")
        profile(p,"Scallop shell rib",points,center,.30,shades[i],FRONT)
    sphere(p,"Shell hinge",(0,.99,.98),(.71,.34,.28),"F33871")
    sphere(p,"Large pearl",(0,-.52,2.31),(.27,.27,.28),PEARL,"pearl")


def octopus(p):
    p.face(mouth="smile")
    for i in range(8):
        angle = math.tau*i/8+.17
        outward = Vector((math.cos(angle),math.sin(angle),0))
        side = Vector((-math.sin(angle),math.cos(angle),0))
        anchors = []
        for radius,phase,z,r in ((.78,0,.48,.187),(1.17,.02,.30,.201),
                                (1.47,.08,.38,.162),(1.53,.19,.60,.138),
                                (1.40,.27,.79,.103),(1.21,.29,.71,.058)):
            height = .13+(z-.13)*(.64 if outward.y < -.48 else 1)
            point = radius*outward+phase*side+Vector((0,0,height))
            anchors.append((point,r))
        tube(p,"Curled tentacle",anchors,"F34747",axis=(0,0,1),flatten=.93)
    for s in (-1,1):
        sphere(p,"Flank gold oval",(s*1.004,.17,1.60),(.036,.245,.125),GOLD,"gold",rotation=(.55,0,0))
        sphere(p,"Flank gold dot",(s*1.004,.42,1.39),(.033,.104,.078),GOLD,"gold")


def hermit(p):
    p.face()
    p.feet("219889")
    claw_pair(p,GOLD,extent=.90,z=.81,front=-.71,size=(.96,.96),finish="gold")
    for i in range(3):
        offset = i*.26
        sphere(p,"Stepped shell whorl",(0,.87+offset,1.54+offset*.33),
               (1.00-i*.18,.50-i*.059,.99-i*.115),["EDA524","FFB824","FFCB47"][i],"gold")
    coil = []
    for i in range(70):
        t = i/69
        radius = .056+.45*t
        angle = t*math.tau*1.35
        x,z = radius*math.cos(angle),radius*math.sin(angle)
        y = 1.39+.39*math.sqrt(1-(x/.66)**2-(z/.79)**2)
        coil.append((x,y,1.71+z))
    path(p,"Rear shell spiral",coil,.071,"EFA51E","gold",axis=(0,1,0))


def koi(p):
    p.face()
    p.feet(GOLD)
    dorsal(p,GOLD,size=.80,finish="gold")
    for s in (-1,1):
        tube(p,"Long golden barbel", [((s*.46,-1.018,.76),.055),((s*.47,-1.093,.58),.060),
                                      ((s*.56,-1.126,.43),.053),((s*.69,-1.120,.43),.035),
                                      ((s*.75,-1.09,.53),.018)],GOLD,"gold",axis=(0,1,0))
        for i,a in enumerate((-.39,0,.40)):
            leaf = [(-.28,-.06),(.02,.21),(.43,.28),(.63,.14),(.62,-.10),
                    (.37,-.25),(.04,-.19)]
            rotated = [(x*math.cos(a)-z*math.sin(a),x*math.sin(a)+z*math.cos(a)) for x,z in leaf]
            profile(p,"Petal pectoral fin",rotated,(s*.97,-.19,.99),.111,GOLD,FRONT,"gold",
                    mirror=s<0,sweep=-.14)
        for y,z,r in ((.14,1.40,.23),(.53,1.21,.12)):
            sphere(p,"Gold koi spot",(s*.998,y,z),(.027,r,r*.75),GOLD,"gold")
    tube(p,"Caudal stem",[ ((0,.89,.82),.19),((0,1.24,.89),.19),((0,1.53,1.37),.16) ],"EF8224")
    for angle,scale in ((-.67,.9),(0,1.16),(.67,.9)):
        paddle = [(-.16,-.39),(-.26,.15),(-.34,.59),(-.22,.83),(0,.93),
                  (.22,.83),(.34,.59),(.26,.15),(.16,-.39)]
        rotated = [(x*math.cos(angle)-z*math.sin(angle),x*math.sin(angle)+z*math.cos(angle))
                   for x,z in scale_shape(paddle,scale,scale)]
        profile(p,"Gold tail petal",rotated,(0,1.58,1.26),.171,GOLD,FRONT,"gold",sweep=-.29)


def shrimp(p):
    p.face()
    p.feet(CYAN)
    feelers(p,"C02479",CYAN,spread=.43,height=.61,tip_size=.149)
    for i in range(3):
        sphere(p,"Shrimp abdomen plate",(0,.82+.24*i,1.20+.15*i),
               (.67-.12*i,.35,.38-.055*i),("C92775","DE377F","F1458A")[i])
    for s in (-1,1):
        for i,(y,z) in enumerate(((.03,1.26),(.30,1.04))):
            sphere(p,f"Flank swimmeret {i+1}",(s*.974,y,z),(.090,.30,.15),
                   ("EA387C","E3347B")[i],rotation=(.39+s*.04,0,0))
    leaf = [(-.20,-.22),(-.33,.15),(-.27,.53),(-.12,.73),(.11,.71),
            (.29,.57),(.31,.28),(.20,-.16)]
    for i,angle in enumerate((-.79,-.25,.25,.79)):
        outline = [(x*math.cos(angle)+z*math.sin(angle),
                    -x*math.sin(angle)+z*math.cos(angle)) for x,z in leaf]
        profile(p,"Tail fan segment",outline,(.12*(i-1.5),1.56,1.65),
                .14,("C9257C","EA3B93","ED4A99","CC2B7F")[i],FRONT,sweep=-.29)


def squid(p):
    p.face(mask="E8CEF5")
    paw_curls(p,"853BD2")
    dart = [(-.21,-.40),(-.28,.39),(.03,.49),(.74,-.05),(.70,-.15),(.29,-.36)]
    pair_fins(p,"AC49E1",dart,y=.35,z=1.25,width=.93,scale=1.08,sweep=-.29)
    tube(p,"Soft rear mantle", [((0,.80,1.52),.26),((0,1.14,1.67),.30),
                               ((0,1.39,1.94),.219),((0,1.64,2.18),.06)],
         "9445DC",flatten=.92)


def angler(p):
    p.face(mask="E4DDF9",mouth="smile",nose=False)
    p.feet("293E9C")
    end = (0,-1.18,2.53)
    tube(p,"Single fishing lure", [((0,-.01,2.13),.134),((0,-.24,2.68),.110),
                                   ((0,-.64,2.93),.111),((0,-.98,2.82),.087),(end,.078)],
         "393EA1")
    sphere(p,"Glowing lure orb",end,(.215,.217,.217),CYAN,"light")
    side_fan(p,"4F4BC4",size=.89,rib="8573E4")
    vertical_tail(p,"4C52BC",size=1.06)
    for s in (-1,1):
        tube(p,"Tiny tooth",[ ((s*.096,-1.054,.792),.037),((s*.087,-1.05,.729),.008) ],
             PEARL,"pearl")


def kraken(p):
    p.face(mask="CBEFF5")
    paw_curls(p,"7134C8")
    for s in (-1,1):
        for high in (False,True):
            z = 1.62 if high else .81
            y = .66 if high else -.04
            end = (s*(1.37 if high else 1.90),y-.27,z+.66)
            tube(p,"High tentacle" if high else "Side tentacle",
                 [((s*.80,y,z),.244),((s*1.11,y,z+.26),.28),
                  ((s*(1.24 if high else 1.52),y,z+.78),.252),
                  ((s*(1.41 if high else 1.87),y-.10,z+.91),.198),(end,.144)],
                 "8C3DD0",axis=(0,1,0))
            sphere(p,"Luminous tentacle tip",end,(.15,.095,.155),CYAN,"light",
                   rotation=(.3,0,s*.36))


def nautilus(p):
    p.face(mask="CBEBEF")
    paw_curls(p,"166776")
    shell_spiral(p,"124754",CYAN,center=(0,1.18,1.59),size=(.68,.925,1.04),
                 ridged=False,glow=True)
    rim = [(0,1.18+.912*math.cos(a),1.59+1.026*math.sin(a))
           for a in [math.pi*.12 + math.pi*.77*i/34 for i in range(35)]]
    path(p,"Luminous shell rim",rim,.052,CYAN,"light")
    for s in (-1,1):
        end=(s*1.37,-.58,.83)
        tube(p,"Short tentacle",[ ((s*.84,-.40,1.00),.108),((s*1.08,-.48,.88),.090),
                                  ((s*1.25,-.57,.80),.075),(end,.062) ],
             "1F7985",axis=(0,1,0))
        sphere(p,"Luminous tip",end,(.126,.128,.126),CYAN,"light")


def bubble_jelly(p):
    p.face(mask="FFF1D9")
    p.feet("14C2D2",gel=True)
    bubbles = [(-.39,.28,1.76,.183),(.31,.37,1.94,.114),(.04,.61,1.13,.239),
               (.51,-.15,1.42,.102),(-.42,-.28,1.32,.116),(-.27,.51,.69,.094)]
    for index,(x,y,z,r) in enumerate(bubbles):
        sphere(p,"Bubble in gel" if index!=2 else "Large bubble in gel",
               (x,y,z),(r,r,r),"A1F6F4","bubble")


def slug(p):
    p.face()
    p.feet("F73D87",gel=True)
    feelers(p,"EE397C",PEARL,forward=False,spread=.41,height=.57,tip_size=.172,finish="gel")
    tube(p,"Trailing foot", [((0,.67,.39),.38),((0,1.03,.28),.315),
                              ((0,1.40,.23),.25),((0,1.73,.24),.193),
                              ((0,1.90,.34),.132),((0,1.84,.48),.068)],
         "EF3E83","gel",flatten=1.48)


def glass_horse(p):
    p.face()
    p.feet("EC3F9C",gel=True)
    for s in (-1,0,1):
        sphere(p,"Round gel crest",(s*.34,-.07,2.29+(not s)*.10),
               (.22,.182,.34-(abs(s)*.06)),"EC349A","gel",rotation=(0,s*.38,0))
    side_fan(p,"45D1EE",y=-.29,z=1.20,size=1.00,rib="ACECFF",finish="gel")
    fins = [(-.22,-.21),(-.09,.13),(.27,.30),(.46,.24),(.51,.09),
            (.35,.015),(.49,-.13),(.38,-.29),(.13,-.32)]
    pair_fins(p,"56DDF2",fins,y=-.24,z=1.07,scale=.83,sweep=-.1,finish="gel")
    curl_tail(p,"28C7E9",height=2.17,reach=1.55,radius=.217,finish="gel")


def prism(p):
    p.face()
    p.feet("416BEE",gel=True)
    upper = [(-.19,-.20),(-.18,.32),(.98,.73),(1.28,.64),(1.35,.39),(.81,-.29),(.26,-.40)]
    lower = [(-.11,-.22),(-.09,-.02),(.41,.10),(1.26,.38),(.82,-.26),(.26,-.42)]
    pair_fins(p,"8660ED",upper,y=.02,z=1.25,width=.96,scale=1.02,
              sweep=-.16,finish="gel",smooth=False)
    pair_fins(p,"53D8F2",lower,y=-.074,z=1.20,width=.98,scale=.97,
              sweep=-.174,finish="gel",smooth=False)
    tube(p,"Hooked tail", [((.11,.88,1.43),.197),((.13,1.35,1.68),.195),
                          ((.22,1.67,2.22),.161),((.34,1.58,2.56),.134),
                          ((.45,1.37,2.66),.092),((.46,1.18,2.55),.052)],
         "43D8F4","gel",flatten=.85)


def medusa(p):
    p.face()
    p.feet("9450DE",gel=True)
    for s in (-1,1):
        for row in (-1,1):
            y = row*.59
            radius = 1 if row < 0 else 1.19
            main = [((s*.74,y,.72),.208),((s*1.04*radius,y,.90),.221),
                    ((s*1.24*radius,y,.63),.206),((s*1.44*radius,y,.31),.173),
                    ((s*1.68*radius,y,.269),.135),((s*1.77*radius,y,.38),.084)]
            tube(p,"Jelly ribbon",main,"A254E6","gel",axis=(0,1,0),flatten=1.12)
            tail = [main[3],main[4],main[5],((s*1.79*radius,y,.47),.042)]
            left = [((x,y-.04,z),r*.87) for (x,y,z),r in tail]
            tube(p,"Cyan ribbon tip",left,"40D4ED","gel",axis=(0,1,0),flatten=1.12)
    crown = [(-.58,-.29),(-.61,.13),(-.56,.32),(-.29,.16),
             (0,.62),(.29,.16),(.56,.32),(.61,.13),(.58,-.29),(0,-.34)]
    profile(p,"Royal three-point crown",crown,(0,-.045,2.43),.18,GOLD,FRONT,"gold")
    sphere(p,"Crown base",(0,-.03,2.29),(.64,.42,.12),"FFCB50","gold")


def wrap(p, name, axis, start, end, color):
    """Add a colored strip around the flat faces and their rounded edge."""
    corners = ((.80,.80,0),(-.80,.80,90),(-.80,-.80,180),(.80,-.80,270))
    verts, faces = [], []
    section = ((start,.205),(end,.205),(end,.183),(start,.183))
    for t,radius in section:
        for u,v,rotation in corners:
            for i in range(7):
                angle = math.radians(rotation+i*15)
                a = u+radius*math.cos(angle)
                b = BODY_CENTER+v+radius*math.sin(angle)
                verts.append((a,t,b) if axis=="Y" else (t,a,b))
    n = len(verts)//len(section)
    for span in range(len(section)):
        a, b = span*n, ((span+1)%len(section))*n
        for i in range(n):
            j = (i+1)%n
            faces.append((a+i,a+j,b+j,b+i))
    if axis=="Y":
        faces = [face[::-1] for face in faces]
    mesh_object(p,name,verts,faces,color,smooth=False)


def clownfish(p):
    p.face()
    p.feet("EF9033")
    for a,b in ((-.56,-.21),(.25,.62)):
        wrap(p,"Dark stripe border","Y",a,a+.036,"643828")
        wrap(p,"Ivory crossband","Y",a+.036,b-.036,"FFEFDC")
        wrap(p,"Dark stripe border","Y",b-.036,b,"643828")
    side_fan(p,"F99640",size=.80,rib="D36D29")
    vertical_tail(p,"F18535",FAN,(0,1.214,1.16),size=.87)


def star(p):
    p.face(cheeks=False,mouth="smile")
    outline = []
    for i in range(10):
        angle = math.pi/2+i*math.pi/5
        radius = 1.58 if i%2==0 else .83
        outline.append((1.09*radius*math.cos(angle),radius*math.sin(angle)))
    profile(p,"Soft five-ray star",outline,(0,.32,1.32),.36,"EF685E",FRONT)
    for s in (-1,1):
        for i,(x,z,r) in enumerate(((.52,.807,.021),(.582,.834,.025),(.596,.779,.019))):
            sphere(p,f"Freckle {i+1}",(s*x,-1.022,z),(r,.012,r),"EC7A6E")
    for i in range(5):
        a = math.pi/2+i*math.tau/5
        for j in range(3):
            x = 1.07*(1.04*math.cos(a)+.115*(j-1)*math.sin(a))
            z = 1.32+1.04*math.sin(a)-.10*(j-1)*math.cos(a)
            r = [.060,.081,.057][j]
            sphere(p,"Golden star spot",(x,.516,z),(r,.082,r),"FFD182")
            if abs(x) > 1.0 or z > 2.32 or z < .40:
                sphere(p,"Golden star spot front",(x,.10,z),(r,.082,r),"FFD182")


def urchin(p):
    p.face(mask="F9DADD")
    p.feet("61347F")
    for s in (-1,1):
        for y,z in ((-.46,.76),(.41,.76),(0,1.44),(.51,1.83)):
            sphere(p,"Rounded flank spine",(s*1.018,y,z),(.229,.157,.171),"BA80E5",
                   rotation=(0,-s*.24,.15*s))
    for x,y in ((-.58,-.28),(0,-.35),(.58,-.28),(-.38,.46),(.38,.46)):
        sphere(p,"Rounded crown spine",(x,y,2.223),(.166,.163,.236),"C490E8",
               rotation=(.14,x*.48,0))
    for x,z in ((0,.66),(-.51,1.10),(.51,1.10),(0,1.66)):
        sphere(p,"Rounded back spine",(x,1.022,z),(.155,.206,.151),"AD72E0")


def lobster(p):
    p.face()
    p.feet()
    feelers(p,"E24F4F",None,forward=False,spread=.36,height=.71,radius=.078)
    claw_pair(p,"F65954",extent=.94,z=1.04,front=-.50,size=(1.22,.79))
    for s in (-1,1):
        for y in (.16,.49,.72):
            sphere(p,"Swimmer leg",(s*.86,y,.33),(.22,.14,.12),"DC4649",
                   rotation=(0,.23*s,.26*s))
    tail = ((.90,.76,.60,.37),(1.21,.61,.54,.32),(1.49,.47,.45,.26),(1.71,.34,.38,.21))
    for i,(y,z,xr,zr) in enumerate(tail):
        sphere(p,"Segmented tail armor",(0,y,z),(xr,.31-i*.026,zr),
               ("ED5555","F7625E","E85255","EA5856")[i],rotation=(-.37,0,0))
    for s in (-1,1):
        sphere(p,"Split tail fan",(s*.18,1.88,.27),(.24,.26,.125),"F46B60",
               rotation=(-.21,0,-s*.37))


def lionfish(p):
    p.face(mask="FFF1D3")
    p.feet("F2C79E")
    for x in (-.65,-.32,0,.32,.65):
        half = .073 if x else .103
        wrap(p,"Burgundy body stripe","X",x-half,x+half,"BB354C")
    for i in range(7):
        a = (i-3)*.228
        scale = 1-.07*abs(i-3)
        fin = [(-.14,-.24),(-.19,.14),(-.17,.75),(-.094,.92),(.039,.93),
               (.13,.84),(.16,.57),(.15,.09),(.11,-.24)]
        rotated = [(x*math.cos(a)+z*math.sin(a),-x*math.sin(a)+z*math.cos(a))
                   for x,z in scale_shape(fin,scale,scale)]
        color = "BC314E" if i%2==0 else "FFE5C5"
        profile(p,"Dorsal lionfish ray",rotated,(.064*(i-3),.12,2.15),
                .092,color,FRONT,sweep=-.19)
    for side in (-1,1):
        for i in range(6):
            a = math.radians(56-20*i)
            color = "B9334C" if i%2==0 else "FFE3BD"
            origin = Vector((side*.91,-.12,1.18))
            ray = [(origin,.105),(origin+Vector((side*.31,-.015,.075+math.sin(a)*.34)),.147),
                   (origin+Vector((side*.83,.20,.09+math.sin(a)*.75)),.163),
                   (origin+Vector((side*1.01,.26,.10+math.sin(a)*.83)),.112)]
            tube(p,"Broad striped pectoral ray",ray,color,axis=(0,1,0),flatten=.70)
    for i in range(5):
        a = math.radians(-43+i*21.5)
        color = "B9314D" if i%2==0 else "FFE1B9"
        tube(p,"Tail fan ray",[ ((0,.87,1.21),.104),((0,1.31,1.21+math.sin(a)*.36),.155),
                               ((0,1.71,1.21+math.sin(a)*.73),.121),
                               ((0,1.81,1.21+math.sin(a)*.80),.074),
                               ((0,1.86,1.21+math.sin(a)*.82),.014) ],
             color,axis=(1,0,0),flatten=.67)


ROSTER = (
    ("Kelp", (
        ("Kelp Guppy", "91D52B", "EDB838", guppy),
        ("Shell Snail", "F77551", "27C7B3", snail),
        ("Pebble Crab", "FA8C32", "4FC56E", crab),
        ("Ribbon Seahorse", "24C3B7", "FFBB4B", ribbon_horse),
        ("Reef Turtle", "199958", "F3BE4A", turtle),
    )),
    ("Leviathan", (
        ("Tide Shark", "2861DC", "40D3AB", shark),
        ("Deep Manta", "6F42CC", "F3BC42", manta),
        ("Pearl Narwhal", "24B8CB", "B18CEC", narwhal),
        ("Royal Orca", "26457E", "3DA3F4", orca),
        ("Crown Leviathan", "188493", "F6BE42", leviathan),
    )),
    ("Treasure", (
        ("Copper Puffer", "E87934", "45CFA3", puffer),
        ("Pearl Clam", "F6757C", "429FE6", clam),
        ("Treasure Octopus", "ED4548", "ECB23B", octopus),
        ("Gilded Hermit", "28ADAA", "D9A54A", hermit),
        ("Ruby Koi", "E13154", "38C7A2", koi),
    )),
    ("Abyss", (
        ("Lantern Shrimp", "CD2F79", "EEB443", shrimp),
        ("Ink Squid", "392F87", "B289F4", squid),
        ("Angler Cub", "284BC0", "F9BE40", angler),
        ("Abyss Kraken", "7833B8", "38CAAC", kraken),
        ("Abyss Nautilus", "176171", "50CEEC", nautilus),
    )),
    ("Jelly", (
        ("Bubble Jelly", "25CADB", "BE87EE", bubble_jelly),
        ("Jelly Slug", "EC3280", "38DADA", slug),
        ("Glass Seahorse", "DE3491", "EBC046", glass_horse),
        ("Prism Manta", "476CE5", "F67BD7", prism),
        ("Royal Medusa", "9654DD", "F8B844", medusa),
    )),
    ("Reef", (
        ("Reef Clownfish", "EC8838", "DC9B42", clownfish),
        ("Peach Sea Star", "F87568", "E5739A", star),
        ("Violet Urchin", "744193", "BA90EE", urchin),
        ("Coral Lobster", "ED5A56", "70CD66", lobster),
        ("Regal Lionfish", "F3CFAB", "D4983E", lionfish),
    )),
)


def build_gallery():
    scene = bpy.data.scenes.new(SCENE_NAME)
    scene["collection_size"] = 30
    scene["body_edge"] = 2.0
    scene["front"] = "-Y"
    scene["design_guide"] = "Assets/Pets/World2/turnarounds-v1/README.md"
    center_spacing = 5.16
    row_spacing = 4.17
    for row,(group_name, species) in enumerate(ROSTER):
        group = bpy.data.collections.new(f"{row+1:02d} {group_name}")
        scene.collection.children.link(group)
        for col,(name,base,eye,builder) in enumerate(species):
            pet = Pet(group, row*5+col+1, name, base, eye,
                      finish="gel" if group_name=="Jelly" else "vinyl")
            builder(pet)
            pet.root.location = ((col-2)*center_spacing,0,(2.5-row)*row_spacing-1.38)
    return scene


def frame_gallery(window):
    from mathutils import Quaternion
    for area in window.screen.areas:
        if area.type != "VIEW_3D":
            continue
        space = area.spaces.active
        space.shading.type = "SOLID"
        space.shading.color_type = "MATERIAL"
        space.shading.light = "STUDIO"
        space.overlay.show_floor = False
        space.overlay.show_axis_x = False
        space.overlay.show_axis_y = False
        space.overlay.show_ortho_grid = False
        space.overlay.show_cursor = False
        space.overlay.show_extras = False
        view = space.region_3d
        view.view_perspective = "ORTHO"
        view.view_rotation = Quaternion((1,0,0),math.pi/2)
        view.view_location = (0,0,0)
        view.view_distance = 38.0
        area.tag_redraw()


def preview(scene, out, angle, tilt, studio=False):
    """Render the gallery, with temporary staging objects that never enter the .blend."""
    for obj in list(scene.objects):
        if "pet_number" not in obj:
            continue
        obj.rotation_euler = (tilt,0,angle)
        caption = bpy.data.curves.new(obj.name+" caption","FONT")
        caption.body = f'{obj["pet_number"]:02d}  {obj.name}'
        caption.align_x = "CENTER"
        caption.size = .245
        text = bpy.data.objects.new(obj.name+" caption",caption)
        scene.collection.objects.link(text)
        text.location = (obj.location.x,-.85,obj.location.z-.46)
        text.rotation_euler.x = math.pi/2
        label_mat = material("DCE6F0" if studio else "253453","light" if studio else "vinyl")
        caption.materials.append(label_mat)
    cam = bpy.data.cameras.new("Proof Camera")
    camera = bpy.data.objects.new("Proof Camera",cam)
    scene.collection.objects.link(camera)
    camera.location = (0,-41,0)
    camera.rotation_euler.x = math.pi/2
    cam.type = "ORTHO"
    cam.ortho_scale = 27.6
    scene.camera = camera
    scene.render.resolution_x = 1950
    scene.render.resolution_y = 2030
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = str(out)
    scene.world = bpy.data.worlds.new("Proof Environment")
    scene.world.color = (.28,.30,.34)
    scene.view_settings.view_transform = "Standard"
    if studio:
        scene.render.engine = "BLENDER_EEVEE"
        scene.world.use_nodes = True
        shader = scene.world.node_tree.nodes.get("Background")
        shader.inputs["Color"].default_value = (.34,.43,.58,1)
        shader.inputs["Strength"].default_value = .54
        for label,pos,energy,size,color in (
            ("Large key",(-8,-16,17),6500,19,(1,.94,.87)),
            ("Cool fill",(11,-11,-2),2700,16,(.84,.92,1)),
            ("Upper edge",(1,6,14),6000,19,(.84,.95,1)),
            ("Lower bounce",(-3,-9,-12),2000,19,(.93,.96,1)),
        ):
            lamp = bpy.data.lights.new(label,"AREA")
            lamp.energy, lamp.size, lamp.color = energy,size,color
            obj = bpy.data.objects.new(label,lamp)
            scene.collection.objects.link(obj)
            obj.location = pos
            obj.rotation_euler = (-Vector(pos)).to_track_quat("-Z","Y").to_euler()
        scene.view_settings.view_transform = "Khronos PBR Neutral"
        scene.view_settings.exposure = -.53
    else:
        scene.render.engine = "BLENDER_WORKBENCH"
        shade = scene.display.shading
        shade.light = "STUDIO"
        shade.color_type = "MATERIAL"
        shade.show_shadows = True
        shade.show_cavity = True
        shade.cavity_type = "BOTH"
        shade.curvature_ridge_factor = 1.06
        shade.curvature_valley_factor = .57
        shade.background_type = "WORLD"
        scene.display.render_aa = "16"
    bpy.ops.render.render(write_still=True, scene=scene.name)


def main():
    arg_parser = argparse.ArgumentParser()
    arg_parser.add_argument("--output", type=Path)
    arg_parser.add_argument("--preview", type=Path)
    arg_parser.add_argument("--angle", type=float, default=0.0)
    arg_parser.add_argument("--tilt", type=float, default=0.0)
    arg_parser.add_argument("--studio", action="store_true")
    args = arg_parser.parse_args(sys.argv[sys.argv.index("--")+1:])
    if not bpy.app.background:
        raise RuntimeError("Use build_gallery() in a live session")
    scene = bpy.data.scenes.get(SCENE_NAME)
    if scene is None:
        previous = list(bpy.data.scenes)
        scene = build_gallery()
        bpy.context.window.scene = scene
        frame_gallery(bpy.context.window)
        for old in previous:
            bpy.data.scenes.remove(old)
        bpy.data.orphans_purge(do_recursive=True)
    if args.output:
        bpy.context.preferences.filepaths.save_version = 0
        bpy.ops.wm.save_as_mainfile(filepath=str(args.output.resolve()), compress=True)
    if args.preview:
        preview(scene,args.preview.resolve(),math.radians(args.angle),math.radians(args.tilt),args.studio)


if __name__ == "__main__":
    main()

