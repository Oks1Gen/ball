"""Author and export the Pet Workshop. Roblox uses the same dimensions in native parts."""
import json
import math
from pathlib import Path

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT.parents[1] / "RojoTest/src"
COLORS = {
    "hull": (26, 36, 61), "panel": (64, 86, 116), "alloy": (172, 202, 228),
    "porcelain": (226, 235, 244), "bronze": (132, 72, 39), "amber": (248, 169, 50),
    "gold": (255, 195, 53), "hot": (255, 221, 110), "cream": (255, 241, 183),
    "indigo": (66, 45, 114), "orchid": (125, 91, 225), "magenta": (227, 114, 255),
    "lavender": (199, 163, 255), "mint": (111, 250, 233), "navy": (20, 24, 49),
    "white": (247, 239, 255),
    "turf": (40, 103, 70), "field": (65, 153, 89), "lime": (167, 229, 94),
    "chalk": (239, 246, 232), "sand": (202, 180, 125), "limestone": (51, 108, 144),
    "pearl": (224, 240, 228), "reef": (228, 129, 102), "lagoon": (29, 136, 158),
    "aqua": (95, 228, 242), "abyss": (22, 53, 78), "titanium": (122, 153, 187),
}

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
scene = bpy.context.scene
materials = {}
collections = {}
parts = {"Foundation": []}


def material(color, neon):
    key = (color, neon)
    if key not in materials:
        rgb = [(v / 255 / 12.92 if v <= 10 else ((v / 255 + 0.055) / 1.055) ** 2.4) for v in COLORS[color]]
        mat = bpy.data.materials.new(color.title() + (" light" if neon else ""))
        mat.diffuse_color = (*rgb, 1)
        mat.use_nodes = True
        shader = mat.node_tree.nodes.get("Principled BSDF")
        shader.inputs["Base Color"].default_value = (*rgb, 1)
        shader.inputs["Roughness"].default_value = 0.38
        shader.inputs["Metallic"].default_value = 0.2
        if neon:
            shader.inputs["Emission Color"].default_value = (*rgb, 1)
            shader.inputs["Emission Strength"].default_value = 1.45
        materials[key] = mat
    return materials[key]


def collection(group):
    if group not in collections:
        coll = bpy.data.collections.new(group)
        parent = collection(group.split("/")[0]) if "/" in group else scene.collection
        parent.children.link(coll)
        collections[group] = coll
    return collections[group]


def part(group, name, pos, size, color, *, roll=0, shape="Block", neon=False, solid=False, visible=True):
    """Coordinates follow Roblox, where the workshop front is positive Z."""
    parts.setdefault(group, [])
    angle = math.radians(roll)
    if visible:
        location = (pos[0], -pos[2], pos[1])
        if shape == "Cylinder":
            bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.5, depth=1, location=location)
        elif shape == "Ball":
            bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=0.5, location=location)
        else:
            bpy.ops.mesh.primitive_cube_add(size=1, location=location)
        obj = bpy.context.object
        obj.name = group.rsplit("/", 1)[-1] + " " + name
        obj.dimensions = (size[0], size[2], size[1])
        if shape == "Block":
            obj.rotation_euler.y = -angle
        for owner in list(obj.users_collection):
            owner.objects.unlink(obj)
        collection(group).objects.link(obj)
        obj.data.materials.append(material(color, neon))

    props = {
        "Name": name, "Anchored": True, "CanCollide": solid, "CanTouch": False, "CanQuery": solid,
        "CastShadow": visible and not neon, "Size": size, "Color": [v / 255 for v in COLORS[color]],
        "Material": "Neon" if neon else "SmoothPlastic", "TopSurface": "Smooth", "BottomSurface": "Smooth",
    }
    if shape != "Block":
        props["Shape"] = shape
    if shape == "Cylinder":
        props["Size"] = [size[1], size[0], size[2]]
        angle += math.pi / 2
    cosine, sine = math.cos(angle), math.sin(angle)
    props["CFrame"] = [*pos, round(cosine, 8), round(-sine, 8), 0, round(sine, 8), round(cosine, 8), 0, 0, 0, 1]
    if not visible:
        props["Transparency"] = 1
    parts[group].append({"ClassName": "Part", "Properties": props})


def strip(group, name, x, y, z, radius, angle, length, width, depth, color, light=False):
    radians = math.radians(angle)
    part(group, name, (x + radius * math.cos(radians), y + radius * math.sin(radians), z),
         (length, width, depth), color, roll=angle + 90, neon=light)


def demo(group, x, tint, face, accent):
    group += "/Showpiece"
    y = 5.05
    z = -0.43
    part(group, "CatBody", (x, y, z), (1.66, 1.35, 1.30), tint)
    part(group, "FaceInset", (x, y - 0.17, z + 0.67), (1.11, 0.62, 0.08), face)
    for side in (-1, 1):
        part(group, "Ear", (x + side * 0.59, y + 0.79, z - 0.02), (0.50, 0.65, 0.49), tint, roll=side * -18)
        part(group, "EarInset", (x + side * 0.60, y + 0.86, z + 0.24), (0.19, 0.29, 0.05), accent, roll=side * -18)
        part(group, "Eye", (x + side * 0.39, y + 0.12, z + 0.685), (0.22, 0.29, 0.07), "navy")
        part(group, "EyeGlint", (x + side * 0.39 - 0.04, y + 0.17, z + 0.724), (0.063, 0.065, 0.015), "white")
    part(group, "Nose", (x, y - 0.14, z + 0.729), (0.14, 0.10, 0.045), "navy", roll=45)


def footing(theme, surface, trim, accents):
    part("Foundation", "Foundation", (0, .35, 0), (16, .7, 12), surface, solid=True)
    part("Foundation", "FoundationTrim", (0, .8, 0), (15.6, .2, 11.6), trim)
    part("Foundation", "CenterSpine", (0, 4.25, -2), (.45, 6.6, 4.7), surface, visible=False)
    for px, tint, name in zip((-3.65, 3.65), accents, ("FormsStripe", "MutationsStripe")):
        part("Foundation", name, (px, .918, 5.50), (3.7, .028, .14), tint)
    if theme == "city":
        for side, name in ((-1, "TouchlineLeft"), (1, "TouchlineRight")):
            part("Foundation", name, (side * 7.15, .916, 1.75), (.12, .028, 6.95), "chalk")


def base(group, x, accent, light, body="hull"):
    # Keep the footprint, step and cabinet collision volume from the original station.
    part(group, "CabinetCollision", (x, 4.5, -2), (6.3, 7.2, 4.5), "hull", solid=True, visible=False)
    part(group, "Pedestal", (x, 1.57, -1.93), (6.24, 1.34, 4.48), body)
    part(group, "PedestalTrim", (x, 2.24, -1.90), (5.94, .18, 4.38), accent)
    part(group, "FootPlate", (x, 1.05, 3.40), (5.20, .30, 4.20), "hull", shape="Cylinder", solid=True)
    part(group, "PadRim", (x, 1.23, 3.40), (4.72, .12, 3.86), accent, shape="Cylinder")
    part(group, "StepLight", (x, 1.31, 3.40), (4.34, .05, 3.50), light, shape="Cylinder", neon=True)
    part(group, "Nameplate", (x, 1.83, .67), (4.21, .64, .54), "navy")
    for side in (-1, 1):
        part(group, "RearBracket", (x + side * .88, 3.50, -3.98), (.39, 2.71, .35), body)
    part(group, "RearAccessPanel", (x, 4.65, -4.13), (2.68, 2.17, .24), "panel")
    part(group, "RearExhaust", (x, 4.70, -4.28), (2.24, 1.56, .12), "navy")
    for row in range(4):
        part(group, "RearLouver", (x, 4.23 + row * .29, -4.37), (1.84, .10, .12), "alloy")
    part(group, "RearStatus", (x, 5.57, -4.28), (.76, .12, .10), light, neon=True)
    for side in (-1, 1):
        part(group, "Indicator", (x + side * 2.49, 1.83, .64), (.18, .24, .12), light, neon=True)
        for slot in range(3):
            part(group, "RearVent", (x + side * (1.46 + .25 * slot), 2.68, -4.13), (.14, .48, .10), "panel")


def forge(x):
    group = "FormChamber"
    base(group, x, "turf", "hot")
    part(group, "HeatShield", (x, 4.78, -3.72), (4.03, 5.03, .57), "hull")
    part(group, "InnerShield", (x, 4.87, -3.39), (3.61, 4.22, .16), "bronze")
    for i in range(5):
        part(group, "CoolingFin", (x, 3.55 + i * .58, -3.24), (3.46, .18, .19), "hull")
    part(group, "Cup", (x, 3.02, -0.54), (3.31, .75, 2.78), "bronze", shape="Cylinder")
    part(group, "Crucible", (x, 3.44, -0.54), (2.90, .15, 2.39), "amber", shape="Cylinder")
    part(group, "MoltenDisc", (x, 3.55, -0.54), (2.47, .09, 2.02), "hot", shape="Cylinder", neon=True)
    for side in (-1, 1):
        part(group, "Shoulder", (x + side * 2.33, 5.13, -1.70), (1.14, 4.62, 3.68), "chalk", roll=side * 9)
        part(group, "Brace", (x + side * 2.37, 5.52, .03), (.61, 3.81, .38), "bronze", roll=side * 9)
        part(group, "HeatRail", (x + side * 2.38, 5.62, .25), (.14, 3.29, .10), "hot", roll=side * 9, neon=True)
        part(group, "Intake", (x + side * 2.57, 3.17, -.03), (.94, .81, 1.05), "alloy")
        part(group, "IntakeSlot", (x + side * 2.57, 3.22, .52), (.57, .22, .12), "navy")
        part(group, "CopperCap", (x + side * 1.90, 7.81, -1.56), (1.24, .37, 3.44), "amber", roll=side * 9)
        part(group, "TopIngot", (x + side * 1.24, 8.34, -1.58), (.36, .34, 1.64), "gold", roll=side * 10)
        part(group, "HeatSpark", (x + side * 1.29, 5.93 - .27 * side, -.25), (.13, .27, .13), "hot",
             roll=side * 24, neon=True)
    part(group, "Hood", (x, 7.82, -2.04), (3.8, .91, 3.21), "porcelain")
    part(group, "ExtractionLid", (x, 8.39, -2.02), (3.34, .27, 2.70), "alloy")
    part(group, "FurnaceMouth", (x, 7.40, -.41), (2.71, .31, .14), "bronze")
    part(group, "HeaderLight", (x, 7.43, -.31), (2.05, .09, .09), "hot", neon=True)
    part(group, "ScoreboardBand", (x, 8.19, -.22), (3.91, .61, .22), "turf")
    for i, tint in enumerate(("hot", "hot", "lime", "lime", "lime")):
        part(group, "ScoreLamp", (x + (i - 2) * .55, 8.22, -.085), (.28, .27, .09), tint, neon=True)
    demo(group, x, "gold", "cream", "amber")


def stadium(x):
    group = "MutationChamber"
    base(group, x, "turf", "lime")
    part(group, "Backplate", (x, 4.76, -3.63), (4.56, 4.95, .53), "hull")
    part(group, "BackplateInset", (x, 5.01, -3.33), (3.36, 3.96, .13), "indigo")
    for side in (-1, 1):
        part(group, "Pylon", (x + side * 2.31, 3.42, -1.84), (1.30, 2.54, 4.10), "alloy", roll=side * 12)
        part(group, "PylonFoot", (x + side * 2.25, 2.43, -1.28), (1.33, .30, 2.94), "indigo")
        part(group, "PowerUnit", (x + side * 2.58, 4.02, -.44), (.76, .71, .98), "navy", roll=side * 12)
        part(group, "PowerBar", (x + side * 2.58, 4.02, .10), (.18, .41, .12), "mint", roll=side * 12, neon=True)
    for i, angle in enumerate((0, 34, 65, 90, 115, 146, 180)):
        strip(group, "ReactorFrame", x, 5.79, -.79, 2.48, angle, 1.60, .59, 2.38,
              "chalk")
        strip(group, "ReactorLiner", x, 5.79, .46, 2.45, angle, 1.25, .35, .29, "turf")
        strip(group, "ReactorSegment", x, 5.79, .64, 2.45, angle, 1.12, .082, .10,
              "lime" if i % 2 == 0 else "mint", True)
    for i in (0, 1, 3, 4, 6, 7):
        strip(group, "SuspensionField", x, 5.19, -.74, 1.64, i * 45, .99, .07, .08,
              "magenta" if i % 2 == 0 else "lavender", True)
    part(group, "Coil", (x, 3.06, -.50), (2.41, .36, 2.05), "indigo", shape="Cylinder")
    part(group, "CoilEmitter", (x, 3.30, -.50), (1.94, .12, 1.64), "orchid", shape="Cylinder", neon=True)
    part(group, "SignalLens", (x, 8.26, -.36), (.55, .55, .44), "indigo", roll=45)
    part(group, "SignalCore", (x, 8.26, -.10), (.29, .29, .10), "mint", roll=45, neon=True)
    demo(group, x, "orchid", "lavender", "magenta")


def shell_cradle(x):
    group = "FormChamber"
    base(group, x, "sand", "cream", "limestone")
    part(group, "PearlSeat", (x, 2.67, -1.02), (4.80, .75, 4.38), "lagoon", shape="Cylinder")
    part(group, "PearlLip", (x, 3.08, -.99), (5.36, .34, 4.64), "pearl", shape="Cylinder")
    part(group, "MotherOfPearl", (x, 3.29, -.74), (3.37, .13, 2.87), "cream", shape="Cylinder", neon=True)
    part(group, "PearlMantle", (x, 5.22, -3.43), (5.65, 4.10, .97), "limestone", shape="Ball")
    for angle in range(19, 163, 18):
        radians = math.radians(angle)
        height = 1.67 * math.sin(radians)
        strip(group, "ShellRib", x, 3.45, -2.52 - .47 * math.sin(radians), 2.21 + height,
              angle, .96, .64, .75, "pearl")
        # Ribs radiate from the lower hinge and widen toward the fluted shell lip.
        vx = x + 1.76 * math.cos(radians)
        vy = 3.36 + 2.56 * math.sin(radians)
        part(group, "ShellFlute", (vx, vy, -2.84), (.57, 2.86, .62), "pearl", roll=angle - 90)
        part(group, "ShellInlay", (vx, vy, -2.48), (.15, 2.30, .11), "aqua", roll=angle - 90)
    part(group, "ShellHinge", (x, 3.14, -2.52), (2.35, 1.30, 1.40), "limestone", shape="Ball")
    for side in (-1, 1):
        part(group, "CoralBranch", (x + side * 2.52, 3.84, -.83), (.45, 1.45, .60), "reef", roll=side * 22)
        part(group, "CoralTip", (x + side * 2.78, 4.15, -.88), (.52, .26, .53), "reef")
        part(group, "PearlBubble", (x + side * 1.32, 6.03 - side * .45, .09), (.25, .25, .25), "pearl",
             shape="Ball", neon=True)
    demo(group, x, "gold", "cream", "reef")


def bathysphere(x):
    group = "MutationChamber"
    base(group, x, "lagoon", "aqua", "limestone")
    part(group, "PressureTank", (x, 5.19, -2.03), (4.95, 4.98, 3.92), "abyss", shape="Ball")
    part(group, "WetDeck", (x, 3.16, -.56), (3.91, .30, 2.88), "limestone", shape="Cylinder")
    part(group, "WetDeckLight", (x, 3.34, -.56), (2.90, .10, 2.23), "aqua", shape="Cylinder", neon=True)
    for i in range(12):
        angle = i * 30 + 15
        strip(group, "BronzePorthole", x, 5.43, .23, 2.34, angle, 1.31, .55, 1.02, "bronze")
        strip(group, "PressureGasket", x, 5.43, .76, 2.20, angle, 1.16, .21, .19, "abyss")
        strip(group, "PortholeLight", x, 5.43, .89, 2.24, angle, .84, .075, .12, "aqua", i % 2 == 0)
    for side in (-1, 1):
        part(group, "AirTank", (x + side * 2.55, 4.06, -1.96), (1.14, 3.68, 1.38), "sand", shape="Cylinder")
        part(group, "TankCollar", (x + side * 2.55, 4.28, -1.96), (1.24, .26, 1.46), "limestone", shape="Cylinder")
        part(group, "TankValve", (x + side * 2.55, 5.96, -1.96), (.61, .38, .68), "bronze", shape="Cylinder")
        part(group, "BathysphereFoot", (x + side * 1.82, 2.81, -2.08), (.82, 1.14, 2.72), "limestone")
    for i, size in enumerate((.40, .26, .15)):
        part(group, "PressureBubble", (x + 1.03 + i * .24, 5.72 + i * .40, .41), (size,) * 3, "aqua",
             shape="Ball", neon=True)
    demo(group, x, "lagoon", "pearl", "mint")


def docking_cradle(x):
    group = "FormChamber"
    base(group, x, "titanium", "hot", "hull")
    part(group, "DockColumn", (x, 4.90, -3.50), (2.94, 5.20, .79), "alloy")
    part(group, "DockColumnInset", (x, 4.90, -3.06), (2.21, 4.57, .15), "hull")
    for side in (-1, 1):
        part(group, "ArmAxle", (x + side * 1.55, 6.56, -2.95), (1.80, .62, .92), "hull")
        part(group, "DockArm", (x + side * 2.18, 5.82, -2.07), (.77, 3.43, 3.55), "titanium", roll=side * 24)
        part(group, "DockJaw", (x + side * 1.67, 6.90, -.61), (1.43, .57, 1.34), "porcelain", roll=side * 24)
        part(group, "DockJawLight", (x + side * 1.63, 6.67, .10), (.84, .115, .10), "hot", roll=side * 24, neon=True)
        part(group, "SolarWing", (x + side * 2.61, 4.67, -2.54), (1.20, 1.72, .46), "hull", roll=side * 15)
        for stripe in range(4):
            part(group, "SolarCell", (x + side * 2.61, 4.17 + .30 * stripe, -2.28), (.86, .10, .09), "titanium")
        part(group, "LandingBumper", (x + side * 1.72, 2.80, -.34), (.43, .62, 1.38), "amber")
    part(group, "DockEmitter", (x, 3.20, -.67), (3.69, .66, 3.45), "hull", shape="Cylinder")
    part(group, "DockEmitterLight", (x, 3.54, -.67), (2.74, .10, 2.47), "aqua", shape="Cylinder", neon=True)
    part(group, "ScanLens", (x, 7.63, -1.60), (3.08, .39, 2.26), "porcelain")
    part(group, "ScanStripe", (x, 7.33, -.62), (2.44, .12, .17), "hot", neon=True)
    demo(group, x, "gold", "cream", "amber")


def gravity_reactor(x):
    group = "MutationChamber"
    base(group, x, "indigo", "lavender", "hull")
    part(group, "MagnetBase", (x, 3.10, -.91), (3.99, .66, 3.88), "titanium", shape="Cylinder")
    part(group, "LowerCoil", (x, 3.46, -.91), (2.92, .16, 2.78), "orchid", shape="Cylinder", neon=True)
    part(group, "OverheadCoil", (x, 7.49, -1.04), (3.30, .45, 2.95), "titanium", shape="Cylinder")
    part(group, "UpperCoilLight", (x, 7.21, -1.04), (2.49, .15, 2.19), "lavender", shape="Cylinder", neon=True)
    part(group, "CoilYoke", (x, 5.16, -2.85), (1.42, 4.93, .93), "hull")
    part(group, "TopCoilMount", (x, 7.50, -2.62), (1.68, .47, 1.32), "titanium")
    for side in (-1, 1):
        part(group, "MagnetSupport", (x + side * 2.19, 4.81, -2.11), (.90, 4.73, 1.88), "hull", roll=-side * 13)
        part(group, "MagnetPlating", (x + side * 2.19, 4.81, -1.10), (.63, 3.95, .25), "titanium", roll=-side * 13)
        for y in (4.18, 6.40):
            part(group, "Circuit", (x + side * (2.19 + (4.81 - y) * .23), y, -.94), (.16, .68, .10),
                 "lavender", roll=-side * 13, neon=True)
    for band in (-1, 1):
        for i in range(9):
            angle = i * 40 + (10 if band == 1 else 28)
            radians = math.radians(angle)
            cx, sz = math.cos(radians), math.sin(radians)
            pos = (x + 2.41 * cx, 5.44 + band * (.72 + .52 * cx), -.65 + 1.51 * sz)
            part(group + "/OrbitField", "OrbitElectrode", pos, (.37, .16, .28),
                 "aqua" if band == 1 else "lavender", roll=angle, neon=True)
    part(group, "TelemetryMast", (x, 7.93, -2.34), (.19, .76, .23), "titanium")
    part(group, "TelemetryLight", (x, 8.33, -2.34), (.36, .22, .36), "lavender", shape="Ball", neon=True)
    demo(group, x, "orchid", "lavender", "magenta")


def point_at(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def export(theme, stem, runtime, shell, trim, accents, forms, mutations):
    global scene
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    scene = bpy.context.scene
    materials.clear()
    collections.clear()
    parts.clear()
    footing(theme, shell, trim, accents)
    forms(-3.65)
    mutations(3.65)
    count = sum(map(len, parts.values()))
    children = list(parts["Foundation"])
    for name in ("FormChamber", "MutationChamber"):
        contents = list(parts[name])
        for nested in ("Showpiece", "OrbitField"):
            group = name + "/" + nested
            if group in parts:
                contents.append({"ClassName": "Model", "Name": nested, "Children": parts[group]})
        children.append({"ClassName": "Model", "Name": name, "Children": contents})
    (SRC / runtime).write_text(json.dumps({"ClassName": "Model", "Children": children}, indent=2) + "\n",
                               encoding="utf-8")
    model_dir = ROOT / "model"
    bpy.ops.wm.save_as_mainfile(filepath=str(model_dir / (stem + ".blend")))
    bpy.ops.export_scene.gltf(filepath=str(model_dir / (stem + ".glb")), export_format="GLB")
    bpy.ops.export_scene.fbx(filepath=str(model_dir / (stem + ".fbx")), add_leaf_bones=False, object_types={"MESH"})

    scene.world = bpy.data.worlds.new("Workshop preview")
    scene.world.use_nodes = True
    scene.world.node_tree.nodes.get("Background").inputs[0].default_value = (.085, .12, .22, 1)
    scene.world.node_tree.nodes.get("Background").inputs[1].default_value = .46
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x, scene.render.resolution_y, scene.render.resolution_percentage = 1100, 760, 100
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -.035))
    bpy.context.object.data.materials.append(material({"city": "turf", "ocean": "sand", "orbital": "hull"}[theme], False))
    for location, energy, size, color in [
        ((-8, -10, 15), 2800, 11, (1, .82, .62)), ((10, -5, 9), 1800, 9, (.58, .76, 1)),
        ((-3, 9, 13), 2100, 9, (.76, .80, 1)),
    ]:
        bpy.ops.object.light_add(type="AREA", location=location)
        light = bpy.context.object
        light.data.energy, light.data.shape, light.data.size, light.data.color = energy, "DISK", size, color
        point_at(light, (0, 0, 4))
    for angle, location in [("front", (8, -25, 12)), ("back", (-14, 19, 12))]:
        name = angle if theme == "city" else f"{theme}-{angle}"
        bpy.ops.object.camera_add(location=location)
        camera = bpy.context.object
        point_at(camera, (0, 0, 4))
        camera.data.type, camera.data.ortho_scale = "ORTHO", 21.3
        scene.camera, scene.render.filepath = camera, str(ROOT / "work" / (name + ".png"))
        bpy.ops.render.render(write_still=True)
    print("WORKSHOP_NATIVE_PARTS", theme, count)


export("city", "pet-workshop", "shared/PetWorkshopTemplate.model.json", "hull", "turf",
       ("hot", "lime"), forge, stadium)
export("ocean", "pet-workshop-ocean", "server/PetWorkshopOcean.model.json", "limestone", "sand",
       ("cream", "aqua"), shell_cradle, bathysphere)
export("orbital", "pet-workshop-orbital", "server/PetWorkshopOrbital.model.json", "hull", "titanium",
       ("hot", "lavender"), docking_cradle, gravity_reactor)
