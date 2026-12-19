"""Shared flat-shaded construction for the approved Ocean Depths ball set."""
from math import cos, pi, sin
from random import Random
from zlib import crc32

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.geometry import tessellate_polygon

import geometry as g

TAU = 2 * pi
FRONT = Vector((0, -1, 0))
Z = Vector((0, 0, 1))
IDENTITY = Matrix.Identity(3)


def paint(key, color, roughness=.49, metal=0, emission=0):
    return g.material("Ocean · " + key, color, roughness, metal, emission)


def shaded(mat, factor):
    name = mat.name + f" · {factor:.2f}"
    existing = bpy.data.materials.get(name)
    if existing:
        return existing
    shade = mat.copy()
    shade.name = name
    rgb = tuple(min(1, c*factor) for c in mat.diffuse_color[:3])
    shade.diffuse_color = (*rgb, 1)
    node = next(n for n in shade.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    node.inputs["Base Color"].default_value = (*rgb, 1)
    return shade


def facets(obj, strength=.085):
    """Tint faces mildly, with the same trick as World1's color atlas."""
    variants = {}
    for slot, mat in enumerate(list(obj.data.materials)):
        variants[slot] = [slot]
        for factor in (1-strength, 1+strength*.7):
            index = len(obj.data.materials)
            obj.data.materials.append(shaded(mat, factor))
            variants[slot].append(index)
    seed = Random(crc32(obj.name.encode()))
    for p in obj.data.polygons:
        p.material_index = seed.choices(variants[p.material_index], weights=(6,2,2))[0]
    return obj


def geo(name, mat, radius=1, depth=3, at=(0,0,0), scale=(1,1,1), shade=True):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=depth, radius=radius)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    obj = g.attach(bpy.data.objects.new(name, me))
    obj.location = at
    obj.scale = scale
    return facets(obj) if shade else obj


def surf(name, fn, rows, cols, mat, depth=.02, shade=False):
    obj = g.surface(name,fn,rows,cols,mat,smooth=False)
    mid = obj.data.polygons[len(obj.data.polygons)//2]
    if mid.normal.dot(mid.center)<0:
        for f in obj.data.polygons:
            f.flip()
    if depth:
        mod=obj.modifiers.new("Sculpted backing", "SOLIDIFY")
        mod.thickness=depth
        mod.offset=-1
    return facets(obj) if shade else obj


def direction(lon, lat, r=1, rot=IDENTITY):
    return rot @ g.sphere_point(lon,lat,r)


def tile(name, a, b, lower, upper, mat, r=.985, rot=IDENTITY,
         steps=7, lateral=5, margin=.012, swell=.014):
    def fn(t,u):
        lon=a+(b-a)*u+margin*(1-2*u)
        lo=lower(lon) if callable(lower) else lower
        hi=upper(lon) if callable(upper) else upper
        lat=lo+(hi-lo)*t
        return direction(lon,lat,r+swell*sin(pi*t)*sin(pi*u),rot)
    return surf(name,fn,steps,lateral,mat,.023,True)


def band(name, low, high, mat, radius=.99, rot=IDENTITY, rings=48, rows=4, shade=True):
    def fn(t,u):
        l=u*TAU
        a=low(l) if callable(low) else low
        b=high(l) if callable(high) else high
        r=radius(t,l) if callable(radius) else radius
        return direction(l,a+(b-a)*t,r,rot)
    return surf(name,fn,rows,rings,mat,.017,shade)


def plaque(name, axis, outline, mat, radius=.997, depth=.035, lip=.90, bevel_mat=None):
    """Fit a bevelled planar silhouette to a spherical body."""
    center=Vector((sum(x for x,y in outline)/len(outline),sum(y for x,y in outline)/len(outline)))
    outer=[Vector(p) for p in outline]
    inner=[center+(p-center)*lip for p in outer]
    loops=[[(x,y,radius-depth) for x,y in outer],
           [(x,y,radius-.009) for x,y in outer],
           [(x,y,radius) for x,y in inner]]
    n=len(outline)
    verts=[g.cap_point(axis,x,y,r) for loop in loops for x,y,r in loop]
    edge_faces=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j)
                for i in range(2) for j in range(n)]
    edge_faces.append(tuple(reversed(range(n))))
    mats=[mat] if bevel_mat is None else [mat,bevel_mat]
    face_material=[0]*n+([1]*n if bevel_mat else [0]*n)+[0]
    positions=[Vector((p.x,p.y,0)) for p in inner]
    for triangle in tessellate_polygon([positions]):
        corners=[v if isinstance(v,int) else positions.index(v) for v in triangle]
        indices=[2*n+i for i in corners]
        c=sum((positions[i] for i in corners),Vector())/3
        index=len(verts)
        verts.append(g.cap_point(axis,c.x,c.y,radius+.003))
        edge_faces.extend((indices[i],indices[(i+1)%3],index) for i in range(3))
        face_material.extend([0,0,0])
    o=g.mesh(name,verts,edge_faces,mats,face_material)
    g.normals(o)
    return o


def oval(name, axis, x, y, wx, wy, mat, r=1, segments=12, rotation=0, depth=.026):
    outline=[]
    for j in range(segments):
        a=j*TAU/segments
        u,v=wx*cos(a),wy*sin(a)
        outline.append((x+u*cos(rotation)-v*sin(rotation),y+u*sin(rotation)+v*cos(rotation)))
    return plaque(name,axis,outline,mat,r,depth)


def rim(name, normal, profile, mat, n=16):
    return g.lathe(name,(0,0,0),normal,profile,mat,n,closed=True,smooth=False)


def tube(name, points, radius, mat, sides=6):
    return g.tube(name,points,radius,mat,sides,smooth=False)


def contour(name, axis, points, r, thick, mat):
    return tube(name,[g.cap_point(axis,x,y,r) for x,y in points],thick,mat)


def catmull(points, quality=3):
    p=[Vector(v) for v in points]
    data=[]
    for j in range(len(p)-1):
        a,b,c,d=p[max(0,j-1)],p[j],p[j+1],p[min(len(p)-1,j+2)]
        for l in range(quality):
            t=l/quality
            data.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    return data+[p[-1]]


def soccer_cells(name, mats, choose, top=.978, gap=.035, include=None):
    """Construct the same 12/20 truncated-icosahedron panels used for Classic Ball."""
    bm=bmesh.new()
    bmesh.ops.create_icosphere(bm,subdivisions=1,radius=1)
    panels=[]
    for v in bm.verts:
        c=v.co.normalized()
        corners=[(v.co.lerp(edge.other_vert(v).co,1/3)).normalized() for edge in v.link_edges]
        panels.append((c,corners,5))
    for f in bm.faces:
        vs=[v.co for v in f.verts]
        center=sum(vs,Vector()).normalized()
        corners=[vs[i].lerp(vs[(i+1)%3],k/3).normalized()
                 for i in range(3) for k in (1,2)]
        panels.append((center,corners,6))
    bm.free()
    verts,faces,ids=[],[],[]
    for c,points,n in panels:
        if include is not None and not include(c):
            continue
        u=Z.cross(c)
        if u.length<.001:
            u=Vector((1,0,0))
        u.normalize()
        w=c.cross(u)
        from math import atan2
        points=sorted(points,key=lambda p:atan2(p.dot(w),p.dot(u)))
        # Small real radial gutters and a bevel ring per pentagon/hexagon.
        start=len(verts)
        verts.extend(p.lerp(c,gap).normalized()*(top-.026) for p in points)
        verts.extend(p.lerp(c,gap+.067).normalized()*top for p in points)
        verts.append(c*(top+.008))
        color=choose(c,n)
        for j in range(n):
            k=(j+1)%n
            faces += [(start+j,start+k,start+n+k,start+n+j),
                      (start+n+j,start+n+k,start+2*n)]
            ids += [color,color]
    return facets(g.mesh(name,verts,faces,mats,ids),.095)


def remove_caps(obj, axis, limit):
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if abs(f.normal.dot(axis))>limit],
                     context="FACES")
    bm.to_mesh(obj.data)
    bm.free()


def triangulate(obj, depsgraph):
    """Bake shallow modelling modifiers and emit true flat triangular geometry."""
    original=obj.data
    if obj.modifiers:
        evaluated=obj.evaluated_get(depsgraph)
        new=bpy.data.meshes.new_from_object(evaluated,preserve_all_data_layers=True,depsgraph=depsgraph)
        new.name=obj.name
        obj.modifiers.clear()
        obj.data=new
        if original.users==0:
            bpy.data.meshes.remove(original)
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm,faces=list(bm.faces),quad_method="BEAUTY",ngon_method="EAR_CLIP")
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_area()<1e-10],context="FACES")
    for f in bm.faces:
        f.smooth=False
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
