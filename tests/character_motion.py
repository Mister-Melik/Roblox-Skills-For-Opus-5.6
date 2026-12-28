"""Run with blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tests/character_motion.py"""

import runpy
import tempfile
from pathlib import Path

import bpy

tool = runpy.run_path(
    str(Path(__file__).resolve().parents[1] / "skills/rbxkit-character/scripts/audit_motion.py")
)
if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError("Use a disposable background Blender with no scene loaded")
scene = bpy.context.scene
scene.render.fps = 24
scene.render.fps_base = 1.0
bpy.ops.object.armature_add(enter_editmode=True)
rig = bpy.context.object
rig.name = "Pilot"
root = rig.data.edit_bones[0]
root.name = "Root"
for index, name in enumerate(["Foot", "Arm", "Hand", "Head", "Spine"]):
    bone = rig.data.edit_bones.new(name)
    bone.parent = root
    bone.head = (0, 0, index * 0.25)
    bone.tail = (0, 0, index * 0.25 + 0.25)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.5))
mesh = bpy.context.object
mesh.name = "Body"
mod = mesh.modifiers.new(name="Skin", type="ARMATURE")
mod.object = rig
groups = {b.name: mesh.vertex_groups.new(name=b.name) for b in rig.data.bones}
for vertex in mesh.data.vertices:
    groups["Arm" if vertex.co.z > 0 else "Foot"].add([vertex.index], 1.0, "REPLACE")


def key(name, frame, x):
    pose = rig.pose.bones[name]
    pose.location = (x, 0, 0)
    pose.keyframe_insert(data_path="location", frame=frame)


for frame, offset in [(1, 0), (4, 0.4), (7, 0)]:
    key("Arm", frame, offset)


def audit(*args):
    flags = "--rig Pilot --mesh Body --frames 1 7 --distance 0.01 --in-place --loop --plant Foot 1 7".split()
    return tool["audit"](tool["arguments"](flags + list(args)))


with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp) / "sheet.png"
    result = audit("--sheet", str(path), "--poses", "1", "4", "7")
    assert result["active_action"] and result["moving_weighted_bones"] == ["Arm"]
    assert not result["issues"], result
    image = bpy.data.images.load(str(path))
    assert tuple(image.size) == (576, 384)
    pixels = list(image.pixels[:])[::4]
    columns = [
        bytes(int(255 * pixels[y * 576 + x + n * 192]) for y in range(384) for x in range(192))
        for n in range(3)
    ]
    assert columns[0] == columns[2] != columns[1]
    assert min(columns[0]) < 40 and max(columns[0]) > 220
    bpy.data.images.remove(image)
    try:
        audit("--sheet", str(path), "--poses", "1")
    except FileExistsError:
        pass
    else:
        raise AssertionError("Existing visual evidence overwritten")

key("Foot", 1, 0)
key("Foot", 4, -0.3)
key("Foot", 7, 0)
slide = audit()
assert slide["issues"] == ["Foot: contact slide at 4"], slide
assert 0.29 < slide["plants"][0]["drift"] < 0.31
# A translating controller cancels this foot's backward phase.
key("Foot", 4, -0.125)
key("Foot", 7, -0.25)
compensated = audit("--velocity", "1", "0", "0", "--distance", "0.03")
assert list(compensated["loop"]) == ["Foot"], compensated
assert compensated["issues"] == ["Closing pose mismatch"], compensated

key("Root", 1, 0)
key("Root", 4, 0.1)
key("Root", 7, 0)
assert "In-place root drift" in audit()["issues"]
rig.animation_data_clear()
assert "No weighted bone moved relative to root" in audit()["issues"]
for group in groups.values():
    group.remove([0, 1, 2, 3])
groups["Root"].add([0], 1, "REPLACE")
groups["Arm"].add([2], 0.5, "REPLACE")
for name in ("Foot", "Arm", "Spine", "Hand", "Head"):
    groups[name].add([3], 0.2, "REPLACE")
defects = audit()["meshes"]["Body"]["defects"]
assert {k: v["examples"] for k, v in defects.items()} == {
    "root": [0],
    "unweighted": [1],
    "unnormalized": [2],
    "over_four": [3],
}, defects
mod.show_viewport = False
assert "binding" in audit()["issues"][0]
print(
    "Motion fixture passed | pose sheet, overwrite protection, slide, velocity, seam, root, static, skin, binding"
)
