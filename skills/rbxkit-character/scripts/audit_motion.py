"""Audit a skinned export copy in a disposable Blender background process."""

import argparse
import json
import math
import struct
import sys
import zlib
from pathlib import Path

import bpy
from mathutils import Vector


def arguments(argv):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--rig", required=True)
    p.add_argument("--mesh", action="append", required=True)
    p.add_argument("--frames", nargs=2, type=int, required=True, metavar=("START", "END"))
    p.add_argument("--loop", action="store_true", help="Expect duplicate closing pose")
    p.add_argument("--in-place", action="store_true", help="Expect a stationary root head")
    p.add_argument("--plant", nargs=3, action="append", default=[], metavar=("BONE", "FROM", "TO"))
    p.add_argument(
        "--velocity", nargs=3, type=float, default=[0, 0, 0], help="Controller units per second XYZ"
    )
    p.add_argument("--distance", type=float, required=True, help="Position tolerance in Blender units")
    p.add_argument("--degrees", type=float, default=1.0, help="Loop orientation tolerance")
    p.add_argument("--sheet", type=Path, help="New PNG for inspecting the exported silhouette")
    p.add_argument("--poses", nargs="+", type=int, default=[])
    a = p.parse_args(argv)
    start, end = a.frames
    if not 1 <= end - start <= 2000:
        p.error("Choose 2 to 2001 consecutive frames")
    if len(set(a.mesh)) != len(a.mesh):
        p.error("Duplicate mesh")
    if not all(map(math.isfinite, [a.distance, a.degrees, *a.velocity])) or min(a.distance, a.degrees) < 0:
        p.error("Tolerances must be nonnegative, all parameters finite")
    try:
        a.plant = [(name, int(first), int(last)) for name, first, last in a.plant]
    except ValueError:
        p.error("Expected plant frame numbers")
    if any(not start <= first < last <= end for _, first, last in a.plant):
        p.error("Each plant needs two or more samples inside the clip")
    if bool(a.sheet) != bool(a.poses) or (a.sheet and a.sheet.suffix.lower() != ".png"):
        p.error("Specify both --sheet example.png and --poses FRAME ...")
    if a.poses and (
        len(a.poses) > 12 or a.poses != sorted(set(a.poses)) or min(a.poses) < start or max(a.poses) > end
    ):
        p.error("Choose up to 12 increasing, unique poses within the frame range")
    return a


def skin(mesh, rig, root, issues):
    modifiers = [m for m in mesh.modifiers if m.type == "ARMATURE" and m.show_viewport]
    if (
        len(modifiers) != 1
        or modifiers[0].object != rig
        or not modifiers[0].use_vertex_groups
        or modifiers[0].use_bone_envelopes
        or modifiers[0].vertex_group
    ):
        issues.append(f"{mesh.name}: expected one enabled, unmasked vertex-group binding to {rig.name}")
    if not mesh.data.polygons:
        issues.append(f"{mesh.name}: empty geometry")
    deform = {b.name for b in rig.data.bones if b.use_deform}
    by_index = {g.index: g.name for g in mesh.vertex_groups}
    used, defects = set(), {}

    def flag(kind, index):
        record = defects.setdefault(kind, {"count": 0, "examples": []})
        record["count"] += 1
        if len(record["examples"]) < 6:
            record["examples"].append(index)

    for v in mesh.data.vertices:
        weights = {by_index.get(g.group): g.weight for g in v.groups if g.weight > 0}
        if root in weights:
            flag("root", v.index)
        active = {b: w for b, w in weights.items() if b in deform}
        used.update(active)
        if not active:
            flag("unweighted", v.index)
        elif not math.isclose(sum(active.values()), 1.0, abs_tol=1e-4):
            flag("unnormalized", v.index)
        if len(active) > 4:
            flag("over_four", v.index)
    if defects:
        issues.append(f"{mesh.name}: inspect vertex defects")
    return used, {"vertices": len(mesh.data.vertices), "defects": defects}


def geometry(objects, graph):
    """Take evaluated vertices only at requested poses, including skin and modifiers."""
    points, faces = [], []
    for obj in objects:
        evaluated = obj.evaluated_get(graph)
        mesh = evaluated.to_mesh()
        try:
            base = len(points)
            points.extend(tuple(evaluated.matrix_world @ v.co) for v in mesh.vertices)
            mesh.calc_loop_triangles()
            faces.extend(tuple(base + i for i in tri.vertices) for tri in mesh.loop_triangles)
        finally:
            evaluated.to_mesh_clear()
    if not faces:
        raise ValueError("Empty evaluated geometry")
    return points, faces


def silhouettes(path, snapshots):
    """CPU-only orthographic masks. Share scale and centering so drift stays visible."""
    size = 192
    width = size * len(snapshots)
    rows = [bytearray([247]) * width for _ in range(2 * size)]
    bounds = [
        (min(p[k] for pts, _ in snapshots for p in pts), max(p[k] for pts, _ in snapshots for p in pts))
        for k in range(3)
    ]
    center = [(lo + hi) / 2 for lo, hi in bounds]
    scale = (size - 16) / max(hi - lo for lo, hi in bounds)
    for col, (points, faces) in enumerate(snapshots):
        for axis in (0, 1):
            projected = [
                (
                    (col + 0.5) * size + scale * (p[axis] - center[axis]),
                    (axis + 0.5) * size - scale * (p[2] - center[2]),
                )
                for p in points
            ]
            for face in faces:
                a, b, c = sorted((projected[i] for i in face), key=lambda p: p[1])
                # Intersect the scanline at pixel center with the long edge and one short edge.
                for y in range(math.ceil(a[1] - 0.5), math.ceil(c[1] - 0.5)):
                    level = y + 0.5
                    lo, hi = (a, b) if level < b[1] else (b, c)
                    x1 = a[0] + (level - a[1]) * (c[0] - a[0]) / (c[1] - a[1])
                    x2 = lo[0] + (level - lo[1]) * (hi[0] - lo[0]) / (hi[1] - lo[1])
                    left, right = sorted((math.ceil(x1 - 0.5), math.ceil(x2 - 0.5)))
                    rows[y][left:right] = bytes([26]) * (right - left)

    def chunk(kind, payload):
        return (
            struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload))
        )

    header = struct.pack(">IIBBBBB", width, len(rows), 8, 0, 0, 0, 0)
    raw = b"".join(b"\x00" + r for r in rows)
    with path.open("xb") as dest:
        dest.write(
            b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(raw))
            + chunk(b"IEND", b"")
        )


def delta(start, end):
    p1, q1, s1 = start.decompose()
    p2, q2, s2 = end.decompose()
    angle = math.degrees(q1.rotation_difference(q2).angle)
    return (p1 - p2).length, min(angle, 360 - angle), (s1 - s2).length


def audit(a):
    scene = bpy.context.scene
    rig = scene.objects.get(a.rig)
    meshes = [scene.objects.get(name) for name in a.mesh]
    if not rig or rig.type != "ARMATURE" or any(not m or m.type != "MESH" for m in meshes):
        raise ValueError("Check object names, types and active scene")
    roots = [b for b in rig.data.bones if not b.parent]
    if len(roots) != 1 or any(name not in rig.pose.bones for name, _, _ in a.plant):
        raise ValueError("Expected one root and existing plant bones")
    root = roots[0]
    fps = scene.render.fps / scene.render.fps_base
    start, end = a.frames
    issues = []
    action = rig.animation_data.action if rig.animation_data else None
    report = dict(
        rig=a.rig,
        active_action=action.name if action else None,
        frames=a.frames,
        fps=fps,
        duration=(end - start) / fps,
        issues=issues,
        meshes={},
        plants=[],
        poses=a.poses,
    )
    if root.head_local.length > 1e-5:
        issues.append("Root rest head is offset from armature origin")
    used = set()
    for mesh in meshes:
        names, report["meshes"][mesh.name] = skin(mesh, rig, root.name, issues)
        used.update(names)
    samples = used | {root.name} | {b for b, _, _ in a.plant}
    contacts = [dict(bone=name, frames=[first, last], drift=0, peak=first) for name, first, last in a.plant]
    originals, snapshots = {}, []
    root_drift, changed = 0.0, set()
    for frame in range(start, end + 1):
        scene.frame_set(frame)
        graph = bpy.context.evaluated_depsgraph_get()
        evaluated = rig.evaluated_get(graph)
        pose = {n: evaluated.matrix_world @ evaluated.pose.bones[n].matrix for n in sorted(samples)}
        if any(not math.isfinite(x) for m in pose.values() for row in m for x in row):
            raise ValueError(f"Non-finite bone transform at frame {frame}")
        if frame == start:
            initial = pose
        root_drift = max(root_drift, (pose[root.name].translation - initial[root.name].translation).length)
        # Remove root movement so a sliding rigid rig doesn't count as articulation.
        for name in used - changed:
            before = initial[root.name].inverted() @ initial[name]
            current = pose[root.name].inverted() @ pose[name]
            if any(abs(x - y) > 1e-5 for r, s in zip(before, current) for x, y in zip(r, s)):
                changed.add(name)
        for index, (name, first, last) in enumerate(a.plant):
            if first <= frame <= last:
                head = pose[name].translation + Vector(a.velocity) * ((frame - first) / fps)
                if frame == first:
                    originals[index] = head
                drift = (head - originals[index]).length
                if drift > contacts[index]["drift"]:
                    contacts[index].update(drift=drift, peak=frame)
        if frame in a.poses:
            snapshots.append(geometry(meshes, graph))
    report.update(root_drift=root_drift, moving_weighted_bones=sorted(changed), plants=contacts)
    if not changed:
        issues.append("No weighted bone moved relative to root")
    if a.in_place and root_drift > a.distance:
        issues.append("In-place root drift")
    for c in contacts:
        if c["drift"] > a.distance:
            issues.append(f"{c['bone']}: contact slide at {c['peak']}")
    if a.loop:
        seam = {name: delta(initial[name], pose[name]) for name in sorted(samples)}
        report["loop"] = {
            name: dict(distance=d, degrees=r, scale=s)
            for name, (d, r, s) in seam.items()
            if d > a.distance or r > a.degrees or s > 1e-4
        }
        if report["loop"]:
            issues.append("Closing pose mismatch")
    if a.sheet:
        silhouettes(a.sheet, snapshots)
    return report


def main():
    if not bpy.app.background or not bpy.data.filepath:
        raise RuntimeError("Run in a new Blender background process with a trusted .blend file")
    report = audit(arguments(sys.argv[sys.argv.index("--") + 1 :]))
    print(json.dumps(report, sort_keys=True, allow_nan=False))
    if report["issues"]:
        raise ValueError("Motion audit failed")


if __name__ == "__main__":
    main()
