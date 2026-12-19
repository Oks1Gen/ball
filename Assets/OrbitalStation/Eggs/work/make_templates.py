"""Rebuild the Rojo mesh templates from the Blender GLBs and the Studio import report."""
import json
import re
import statistics
import struct
from pathlib import Path
from xml.etree.ElementTree import Element, ElementTree, SubElement, indent


WORK = Path(__file__).resolve().parent
ROOT = WORK.parents[3]
MODELS = WORK.parent / "model"
TEMPLATES = ROOT / "RojoTest" / "src" / "server" / "OrbitalEggTemplates.rbxmx"
SCALE = 1.65
EGGS = {
    "Probe": "probe", "Comet": "comet", "Saturn": "saturn",
    "JovianStorm": "jovian-storm", "Helios": "helios", "Eclipse": "eclipse",
}
STATIC_MATERIALS = {"white ice edges", "honey plasma", "dim constellation"}
FRAME_AXES = ["X", "Y", "Z", *[f"R{row}{col}" for row in range(3) for col in range(3)]]
IMPORT_ROTATION = (-1, 0, 0, 0, 1, 0, 0, 0, -1)


def prop(parent, tag, name, value=None):
    child = SubElement(parent, tag, {"name": name})
    child.text = value
    return child


def vector(parent, tag, name, axes, values):
    child = prop(parent, tag, name)
    for axis, value in zip(axes, values, strict=True):
        SubElement(child, axis).text = f"{value:.8g}"


def item(parent, kind, ref, name):
    node = SubElement(parent, "Item", {"class": kind, "referent": ref})
    props = SubElement(node, "Properties")
    prop(props, "string", "Name", name)
    return node, props


def gltf(path):
    contents = path.read_bytes()
    magic, version, _length, size, kind = struct.unpack_from("<4sIII4s", contents)
    assert (magic, version, kind) == (b"glTF", 2, b"JSON")
    return json.loads(contents[20:20+size])


def unpack_source(slug):
    doc = gltf(MODELS / f"{slug}.glb")
    groups = {}
    for node in doc["nodes"]:
        assert not any(key in node for key in ("translation", "rotation", "scale", "matrix")), node
        group = "Accents" if node["name"].endswith("Effect accents") else "Shell"
        parts = []
        for primitive in doc["meshes"][node["mesh"]]["primitives"]:
            bounds = doc["accessors"][primitive["attributes"]["POSITION"]]
            mat = doc["materials"][primitive["material"]]
            center = [(hi+lo)/2 for lo,hi in zip(bounds["min"], bounds["max"], strict=True)]
            size = [hi-lo for lo,hi in zip(bounds["min"], bounds["max"], strict=True)]
            parts.append((center, size, mat))
        groups[group] = parts
    return groups


def compare(name, source, imported):
    pairs = []
    for group, parts in source.items():
        pattern = r"Effect accents(\d*)$" if group == "Accents" else r"Shell(\d*)$"
        matches = {}
        for row in imported:
            found = re.search(pattern, row["name"])
            if found:
                matches[int(found[1] or "1")-1] = row
        assert len(matches) == len(parts), (name, group, len(matches), len(parts))
        for index, (center, size, mat) in enumerate(parts):
            part = matches[index]
            assert max(abs(a-b) for a,b in zip(size,part["size"],strict=True)) < .001, (name, mat["name"])
            assert re.fullmatch(r"rbxassetid://\d+", part["mesh"]), part
            pairs.append((group, center, size, mat, part))
    assert len(pairs) == len(imported), name
    origins = []
    for _,center,_,_,part in pairs:
        # The model importer expresses mesh-local positions with X and Z reversed.
        origins.append([scene - axis*src for scene,axis,src in zip(part["position"],(-1,1,-1),center,strict=True)])
    for axis in zip(*origins,strict=True):
        translation = statistics.median(axis)
        assert max(abs(value-translation) for value in axis) < .003, (name, origins)
    return pairs


def to_srgb(channel):
    return 12.92*channel if channel <= .0031308 else 1.055*channel**(1/2.4)-.055


def write_templates(report):
    root = Element("roblox", {"version": "4"})
    folder, _ = item(root, "Folder", "OrbitalEggTemplates", "OrbitalEggTemplates")
    total = 0
    for name, slug in EGGS.items():
        model, _ = item(folder, "Model", name, name)
        source = unpack_source(slug)
        pairs = compare(name, source, report["parts"][name])
        bottom = min(center[1]-size[1]/2 for _,center,size,_,_ in pairs)
        accents = None
        for index,(group,center,size,source_mat,imported) in enumerate(pairs,1):
            if group == "Accents" and accents is None:
                accents, _ = item(model, "Model", f"{name}Accents", "Accents")
            hue = source_mat["name"].rsplit(" · ", 1)[-1]
            label = "".join(word.capitalize() for word in re.split(r"[^a-zA-Z0-9]+", hue))
            _, props = item(accents if group == "Accents" else model, "MeshPart", f"{name}{index:02}", label)
            rgb = [to_srgb(value) for value in source_mat["pbrMetallicRoughness"]["baseColorFactor"][:3]]
            vector(props,"Color3","Color","RGB",rgb)
            vector(props,"Vector3","InitialSize","XYZ",size)
            vector(props,"Vector3","Size","XYZ",[value*SCALE for value in size])
            xyz = (center[0]*SCALE, (center[1]-bottom)*SCALE, center[2]*SCALE)
            vector(props,"CoordinateFrame","CFrame",FRAME_AXES,xyz+IMPORT_ROTATION)
            SubElement(prop(props,"Content","MeshId"),"url").text = imported["mesh"]
            neon = any(source_mat.get("emissiveFactor", [])) and hue not in STATIC_MATERIALS
            prop(props,"token","Material","288" if neon else "272")
            for key in ("CanCollide","CanTouch","CanQuery","DoubleSided","CastShadow"):
                prop(props,"bool",key,"false")
            prop(props,"bool","Anchored","true")
            total += 1
    indent(root,"  ")
    ElementTree(root).write(TEMPLATES,encoding="utf-8",xml_declaration=True)
    print(f"Wrote {len(EGGS)} templates and {total} MeshParts")


if __name__ == "__main__":
    write_templates(json.loads((WORK / "studio-import.json").read_text(encoding="utf-8")))
