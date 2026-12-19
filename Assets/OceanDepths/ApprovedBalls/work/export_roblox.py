"""Pack the approved Blender balls into ten opaque meshes and one glass shell."""
import json
import math
from pathlib import Path

import bpy
from mathutils import Matrix


BALLS = (
    ("Pebble", "Buoy Ball"), ("Smooth", "Puffer Ball"), ("Golden", "Shark Gum"),
    ("Ruby", "Crab Ball"), ("Emerald", "Shell Spiral"), ("Galaxy", "Bathyscope"),
    ("Rainbow", "Reef Disco"), ("DragonSun", "Jelly Core"), ("BlackHole", "Kraken Grip"),
    ("WorldCreator", "Tide Crown"),
)
OUTPUT = Path(__file__).resolve().parents[1] / "model"
STEM = "Ocean-Depths-Balls-Roblox"
GLASS_NAME = "Flat shaded amethyst window hull"


def srgb(value):
    value = max(0, min(1, value))
    return 12.92 * value if value <= .0031308 else 1.055 * value ** (1 / 2.4) - .055


def make_atlas(colors):
    tile = 16
    side = 16
    size = tile * side
    assert len(colors) <= side * side
    pixels = [0.0] * (size * size * 4)
    for i, color in enumerate(colors):
        x, y = (i % side) * tile, (i // side) * tile
        row = (*[srgb(v) for v in color], 1.0) * tile
        for iy in range(y, y + tile):
            start = 4 * (iy * size + x)
            pixels[start:start + len(row)] = row
    image = bpy.data.images.new("Ocean Depths Ball Colours", size, size, alpha=False)
    image.pixels.foreach_set(pixels)
    image.filepath_raw = str(OUTPUT / (STEM + ".png"))
    image.file_format = "PNG"
    image.save()
    image.pack()
    material = bpy.data.materials.new("Ocean Depths Ball Colours")
    material.use_nodes = True
    nodes = material.node_tree.nodes
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Roughness"].default_value = 0.55
    material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    return material, side


def combine(source_meshes, root, name, glass, palette):
    points, triangles, face_colors = [], [], []
    for obj in source_meshes:
        start = len(points)
        transform = Matrix.Translation(-root.location) @ obj.matrix_world
        points.extend(transform @ vertex.co for vertex in obj.data.vertices)
        for face in obj.data.polygons:
            assert len(face.vertices) == 3, name
            triangles.append(tuple(i + start for i in face.vertices))
            if not glass:
                color = tuple(obj.data.materials[face.material_index].diffuse_color[:3])
                face_colors.append(palette.setdefault(color, len(palette)))
    mesh = bpy.data.meshes.new(name + "_Geometry")
    mesh.from_pydata(points, [], triangles)
    mesh.update()
    assert len(mesh.polygons) < 10000
    obj = bpy.data.objects.new(name, mesh)
    bounds = [[min(v[i] for v in points) for i in range(3)],
              [max(v[i] for v in points) for i in range(3)]]
    return obj, face_colors, bounds


def export():
    source = bpy.context.scene
    target = bpy.data.scenes.new("Ocean Depths Roblox Export")
    atlas_colors = {}
    opaque = []
    records = []
    for index, (slot, label) in enumerate(BALLS, 1):
        coll = source.collection.children[f"{index:02d} {label}"]
        root = coll.objects[coll.name]
        meshes = [obj for obj in coll.objects if obj.type == "MESH"]
        shells = [obj for obj in meshes if obj.name == GLASS_NAME]
        parts = [([obj for obj in meshes if obj not in shells], False)]
        if shells:
            parts.append((shells, True))
        record = {"slot": slot, "label": label, "index": index, "parts": []}
        for objects, glass in parts:
            name = f"OceanBall{index:02d}" + ("Glass" if glass else "Body")
            obj, uv_colors, bounds = combine(objects, root, name, glass, atlas_colors)
            target.collection.objects.link(obj)
            obj.location.x = (index - 1) * 2.4
            # Roblox's importer rotates the exported model around its vertical axis.
            obj.rotation_euler.z = math.pi
            if glass:
                mat = objects[0].data.materials[0]
                obj.data.materials.append(mat)
                glass_color = [round(srgb(v) * 255) for v in mat.diffuse_color[:3]]
            else:
                opaque.append((obj, uv_colors))
                glass_color = None
            record["parts"].append({"name": name, "glassColor": glass_color,
                                    "triangles": len(obj.data.polygons), "bounds": bounds})
        records.append(record)

    atlas, grid = make_atlas(atlas_colors)
    for obj, colors in opaque:
        obj.data.materials.append(atlas)
        uv = obj.data.uv_layers.new(name="BallPalette")
        for face, index in zip(obj.data.polygons, colors, strict=True):
            x, y = index % grid + 0.5, index // grid + 0.5
            for loop, (dx, dy) in zip(face.loop_indices, ((-.2, -.2), (.2, -.2), (0, .2))):
                uv.data[loop].uv = ((x + dx) / grid, (y + dy) / grid)

    bpy.context.window.scene = target
    bpy.ops.export_scene.gltf(filepath=str(OUTPUT / (STEM + ".glb")), export_format="GLB",
                              use_active_scene=True, export_animations=False)
    (OUTPUT / (STEM + ".json")).write_text(json.dumps(records, indent=2) + "\n", encoding="utf-8")
    print(f"Exported {len(records)} balls with {len(opaque) + 1} mesh objects", flush=True)


if __name__ == "__main__":
    export()
