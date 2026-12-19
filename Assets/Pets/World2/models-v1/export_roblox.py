"""Export compact Roblox mesh templates and one shared baked color atlas."""

import json
import math
import re
import struct
import sys
import zlib
from pathlib import Path

import bpy


TILE = 32
EDGE = 512
SCALE = .90


def rgb8(linear):
    return tuple(round(255 * (x * 12.92 if x <= .0031308 else 1.055*x**(1/2.4)-.055))
                 for x in linear)


class Atlas:
    def __init__(self):
        self.pixels = bytearray(EDGE * EDGE * 3)
        self.cells = {}

    def uv(self, mat, height):
        if mat.name not in self.cells:
            index = len(self.cells)
            assert index < (EDGE // TILE) ** 2
            x, y = TILE*(index % (EDGE // TILE)), TILE*(index // (EDGE // TILE))
            self.cells[mat.name] = (x,y)
            rgb = tuple(mat.diffuse_color)[:3]
            for row in range(TILE):
                v = math.clamp((row-6)/20,0,1) if hasattr(math,"clamp") else min(1,max(0,(row-6)/20))
                if "OD Eye" in mat.name:
                    color = tuple(c*(.12+.88*v) if v < .72 else c+.22*(v-.72)/.28*(1-c) for c in rgb)
                else:
                    color = rgb
                start = ((y+row)*EDGE+x)*3
                self.pixels[start:start+TILE*3] = bytes(rgb8(color))*TILE
        x, y = self.cells[mat.name]
        row = 6 + 20 * height if "OD Eye" in mat.name else 16
        return ((x+16.5)/EDGE, (y+row+.5)/EDGE)

    def png(self):
        def chunk(name, data):
            return struct.pack(">I",len(data)) + name + data + struct.pack(">I",zlib.crc32(name+data))
        rows = b"".join(b"\0"+self.pixels[y*EDGE*3:(y+1)*EDGE*3] for y in range(EDGE))
        return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR",struct.pack(">IIBBBBB",EDGE,EDGE,8,2,0,0,0)) + chunk(b"IDAT",zlib.compress(rows,9)) + chunk(b"IEND",b"")


class Package:
    def __init__(self):
        self.buffer = bytearray()
        self.doc = {
            "asset": {"version":"2.0", "generator":"BALL Blender pet exporter"},
            "scene": 0, "scenes": [{"nodes":[]}], "nodes":[], "meshes":[],
            "accessors":[], "bufferViews":[],
            "materials":[{"name":"Ocean Pet Palette","pbrMetallicRoughness":{
                "baseColorTexture":{"index":0},"roughnessFactor":.58,"metallicFactor":0}}],
            "textures":[{"sampler":0,"source":0}],
            "samplers":[{"magFilter":9729,"minFilter":9729,"wrapS":33071,"wrapT":33071}],
        }

    def view(self, data, target=None):
        while len(self.buffer) % 4:
            self.buffer.append(0)
        index = len(self.doc["bufferViews"])
        item = {"buffer":0,"byteOffset":len(self.buffer),"byteLength":len(data)}
        if target:
            item["target"] = target
        self.doc["bufferViews"].append(item)
        self.buffer.extend(data)
        return index

    def accessor(self, rows, width, integer=False, bounds=None):
        code = "I" if integer else "f"
        data = struct.pack("<"+code*(len(rows)*width),*(v for row in rows for v in row))
        view = self.view(data,34963 if integer else 34962)
        item = {"bufferView":view,"componentType":5125 if integer else 5126,
                "count":len(rows),"type":{1:"SCALAR",2:"VEC2",3:"VEC3"}[width]}
        if bounds:
            item["min"], item["max"] = bounds
        self.doc["accessors"].append(item)
        return len(self.doc["accessors"])-1

    def mesh(self, name, vertices, triangles):
        points = [v[:3] for v in vertices]
        bounds = ([min(p[i] for p in points) for i in range(3)],
                  [max(p[i] for p in points) for i in range(3)])
        attributes = {
            "POSITION":self.accessor(points,3,bounds=bounds),
            "NORMAL":self.accessor([v[3:6] for v in vertices],3),
            "TEXCOORD_0":self.accessor([v[6:] for v in vertices],2),
        }
        idx = self.accessor([(i,) for face in triangles for i in face],1,integer=True)
        mesh_index = len(self.doc["meshes"])
        self.doc["meshes"].append({"name":name,"primitives":[{"attributes":attributes,"indices":idx,"material":0}]})
        node_index = len(self.doc["nodes"])
        self.doc["nodes"].append({"name":name,"mesh":mesh_index})
        self.doc["scenes"][0]["nodes"].append(node_index)
        return bounds

    def save(self, path, atlas):
        self.doc["images"] = [{"bufferView":self.view(atlas.png()),"mimeType":"image/png","name":"OceanPetPalette"}]
        while len(self.buffer)%4:
            self.buffer.append(0)
        self.doc["buffers"] = [{"byteLength":len(self.buffer)}]
        chunk = json.dumps(self.doc,separators=(",",":")).encode()
        chunk += b" " * (-len(chunk)%4)
        path.write_bytes(struct.pack("<4sII",b"glTF",2,28+len(chunk)+len(self.buffer))
                         + struct.pack("<I4s",len(chunk),b"JSON")+chunk
                         + struct.pack("<I4s",len(self.buffer),b"BIN\0")+self.buffer)


def collect(parts, root, limit, atlas):
    graph = bpy.context.evaluated_depsgraph_get()
    estimates = []
    for p in parts:
        mesh = p.evaluated_get(graph).data
        mesh.calc_loop_triangles()
        estimates.append(len(mesh.loop_triangles))
    reduction = min(1,limit/sum(estimates))
    vertices, vertex_map, faces = [], {}, []
    for part,triangles in zip(parts,estimates):
        mod = None
        if reduction < .98 and triangles > 135:
            mod = part.modifiers.new("Roblox export decimation","DECIMATE")
            mod.ratio = reduction
            bpy.context.view_layer.update()
        obj = part.evaluated_get(graph)
        mesh = obj.data
        mesh.calc_loop_triangles()
        normal_matrix = obj.matrix_world.to_3x3().inverted().transposed()
        mat = mesh.materials[0]
        for face in mesh.loop_triangles:
            indices = []
            for li,vi in zip(face.loops,face.vertices):
                vert = mesh.vertices[vi].co
                x,y,z = (obj.matrix_world @ vert - root.location) * SCALE
                nx,ny,nz = (normal_matrix @ mesh.corner_normals[li].vector).normalized()
                v = (-x,z,y,-nx,nz,ny,*atlas.uv(mat,min(1,max(0,(vert.z+1)/2))))
                key = tuple(round(c,6) for c in v)
                if key not in vertex_map:
                    vertex_map[key] = len(vertices)
                    vertices.append(v)
                indices.append(vertex_map[key])
            if len(set(indices)) == 3:
                faces.append(indices)
        if mod:
            part.modifiers.remove(mod)
            bpy.context.view_layer.update()
    assert 0 < len(faces) < 10000, len(faces)
    return vertices, faces


def main():
    folder = Path(__file__).resolve().parent
    src = folder.parents[3] / "RojoTest/src/shared/Core/OceanPetPools.luau"
    roster = re.findall(r'pet\("([^"]+)"',src.read_text(encoding="utf-8"))
    roster += re.findall(r'name = "([^"]+)"',src.read_text(encoding="utf-8"))
    assert len(roster) == len(set(roster)) == 22
    target = folder / "exports"
    target.mkdir(exist_ok=True)
    pack, atlas, manifest = Package(), Atlas(), {}
    for name in roster:
        root = bpy.context.scene.objects[name]
        key = "Ocean" + name.replace(" ","")
        parts = list(root.children)
        glass = [p for p in parts if name in {"Bubble Jelly","Prism Manta","Royal Medusa"}
                 and p.name.partition(".")[0]=="Body"]
        meshes = ((key,[p for p in parts if p not in glass]),)
        if glass:
            meshes += ((key+"_Glass",glass),)
        for mesh_id,objects in meshes:
            vertices, faces = collect(objects,root,8500,atlas)
            bounds = pack.mesh(mesh_id,vertices,faces)
            manifest[mesh_id] = {"pet":key,"name":name,"bounds":bounds,
                                 "triangles":len(faces),"glass":objects==glass}
    path = target / "Ocean-Depths-Pet-Pack.glb"
    pack.save(path,atlas)
    (target / "meshes.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")
    print(f"{len(roster)} pets, {len(manifest)} meshes, {len(atlas.cells)} colors, {path.stat().st_size} bytes")


main()
