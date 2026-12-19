"""Generate the Rojo templates from the approved export and Studio's imported mesh report."""
import base64
import json
import math
import statistics
import struct
import sys
from pathlib import Path
from xml.etree.ElementTree import Element, SubElement, ElementTree, indent


ROOT = Path(__file__).resolve().parents[4]
MANIFEST = ROOT / "Assets/OceanDepths/ApprovedBalls/model/Ocean-Depths-Balls-Roblox.json"
TEMPLATES = ROOT / "RojoTest/src/shared/OceanBallTemplates.rbxmx"


def pack_text(value):
    raw = value.encode("utf-8")
    return struct.pack("<I", len(raw)) + raw


def attributes(values):
    packed = struct.pack("<I", len(values))
    for name, value in values.items():
        packed += pack_text(name)
        packed += b"\x02" + pack_text(value) if isinstance(value, str) else b"\x06" + struct.pack("<d", value)
    return base64.b64encode(packed).decode("ascii")


def prop(parent, tag, name, value):
    node = SubElement(parent, tag, {"name": name})
    node.text = value
    return node


def content(parent, name, uri):
    SubElement(prop(parent, "Content", name, None), "url").text = uri


def vector(parent, tag, name, axes, values):
    node = prop(parent, tag, name, None)
    for axis, value in zip(axes, values, strict=True):
        SubElement(node, axis).text = str(value)


def write_templates(report):
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    parts = report["parts"]
    asset = report["asset"]
    expected = {part["name"] for ball in manifest for part in ball["parts"]}
    assert set(parts) == expected, (set(parts), expected)
    assert all(p["mesh"].startswith("rbxassetid://") for p in parts.values())
    first = parts["OceanBall01Body"]["position"]
    last = parts["OceanBall10Body"]["position"]
    dx, dz = last[0] - first[0], last[2] - first[2]
    length = math.hypot(dx, dz)
    # The importer places the ordered row at a camera-facing yaw. Remove it.
    cosine, sine = dx / length, dz / length
    ratios = []
    for ball in manifest:
        for part in ball["parts"]:
            lo, hi = part["bounds"]
            size = tuple(hi[i] - lo[i] for i in (0, 2, 1))
            actual = parts[part["name"]]["size"]
            ratios.extend(a / b for a, b in zip(actual, size, strict=True))
    scale = statistics.median(ratios)
    assert all(abs(value / scale - 1) < .015 for value in ratios), ratios

    shared_texture = next((p["texture"] for p in parts.values() if p["texture"]), None)
    assert shared_texture, "Embedded color atlas has no usable texture asset ID"
    content_ids = {p["texture"] for p in parts.values() if p["texture"]}
    assert content_ids == {shared_texture}, content_ids
    tree = Element("roblox", {"version": "4"})
    folder = SubElement(tree, "Item", {"class": "Folder", "referent": "ROOT"})
    prop(SubElement(folder, "Properties"), "string", "Name", "OceanBallTemplates")
    for ball in manifest:
        model = SubElement(folder, "Item", {"class": "Model", "referent": ball["slot"]})
        model_props = SubElement(model, "Properties")
        prop(model_props, "string", "Name", ball["slot"])
        bounds_min = [math.inf] * 3
        bounds_max = [-math.inf] * 3
        for part in ball["parts"]:
            name = part["name"]
            imported = parts[name]
            instance = SubElement(model, "Item", {"class": "MeshPart", "referent": name})
            props = SubElement(instance, "Properties")
            glass = part["glassColor"]
            color = [v / 255 for v in glass] if glass else (1, 1, 1)
            prop(props, "string", "Name", "Glass" if glass else "Body")
            vector(props, "Vector3", "Size", "XYZ", imported["size"])
            vector(props, "Color3", "Color", "RGB", color)
            lo, hi = part["bounds"]
            x, y, z = [(a + b) * scale / 2 for a, b in zip(lo, hi, strict=True)]
            a, b, c, d, e, f, g, h, i = imported["rotation"]
            rotation = [
                cosine*a + sine*g, cosine*b + sine*h, cosine*c + sine*i,
                d, e, f,
                -sine*a + cosine*g, -sine*b + cosine*h, -sine*c + cosine*i,
            ]
            center = [-x, z, y]
            # Measure the complete model in the same axes that Roblox uses for its bounds.
            for axis, position in enumerate(center):
                row = rotation[axis * 3:axis * 3 + 3]
                extent = sum(abs(component) * length for component, length in zip(row, imported["size"], strict=True)) / 2
                bounds_min[axis] = min(bounds_min[axis], position - extent)
                bounds_max[axis] = max(bounds_max[axis], position + extent)
            vector(props, "CoordinateFrame", "CFrame",
                   ["X", "Y", "Z"] + [f"R{r}{c}" for r in range(3) for c in range(3)],
                   center + rotation)
            content(props, "MeshId", imported["mesh"])
            if not glass:
                content(props, "TextureID", imported["texture"] or shared_texture)
            prop(props, "float", "Transparency", "0.76" if glass else "0")
            prop(props, "token", "Material", "272")
            for key in ("CanCollide", "CanTouch", "CanQuery", "DoubleSided", "CastShadow"):
                prop(props, "bool", key, "false")
            prop(props, "bool", "Anchored", "true")
        fit = max(hi - lo for lo, hi in zip(bounds_min, bounds_max, strict=True))
        prop(model_props, "BinaryString", "AttributesSerialize", attributes({
            "OceanDisplayName": ball["label"],
            "FitSize": fit,
            "VisualRevision": f"Approved:{asset}",
        }))
    indent(tree, "  ")
    ElementTree(tree).write(TEMPLATES, encoding="utf-8", xml_declaration=True)
    print(f"Wrote {len(manifest)} templates with {len(parts)} MeshParts at source scale {scale:.6f}")


if __name__ == "__main__":
    write_templates(json.loads(Path(sys.argv[-1]).read_text(encoding="utf-8-sig")))
