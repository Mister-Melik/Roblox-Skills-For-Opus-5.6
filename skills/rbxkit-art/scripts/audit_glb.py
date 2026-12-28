"""Inspect a trusted GLB in a new Blender process. Never saves the scene."""

import argparse
import json
import math
import sys
from pathlib import Path

import bpy


def main():
    if not bpy.app.background or bpy.data.filepath:
        raise RuntimeError("Start a new Blender background process without a blend file")
    parser = argparse.ArgumentParser()
    parser.add_argument("file", type=Path)
    parser.add_argument("--triangles", type=int, required=True, help="Total project budget")
    parser.add_argument("--meshes", type=int)
    parser.add_argument("--height", type=float)
    parser.add_argument("--require-rig", action="store_true")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1 :])
    if args.file.suffix.lower() != ".glb" or not args.file.is_file():
        parser.error("expected an existing .glb file")
    before = set(bpy.data.objects)
    if "FINISHED" not in bpy.ops.import_scene.gltf(filepath=str(args.file.resolve())):
        raise ValueError("import failed")
    graph = bpy.context.evaluated_depsgraph_get()
    lower, upper = [math.inf] * 3, [-math.inf] * 3
    meshes, rigs = [], []
    for obj in bpy.context.scene.objects:
        if obj in before:
            continue
        if obj.type == "ARMATURE":
            rigs.append({"name": obj.name, "bones": len(obj.data.bones)})
        if obj.type != "MESH":
            continue
        evaluated = obj.evaluated_get(graph)
        mesh = evaluated.to_mesh()
        try:
            mesh.calc_loop_triangles()
            count = len(mesh.loop_triangles)
            if not count:
                raise ValueError(f"empty mesh {obj.name}")
            meshes.append({"name": obj.name, "triangles": count, "slots": len(mesh.materials)})
            for vertex in mesh.vertices:
                for axis, value in enumerate(evaluated.matrix_world @ vertex.co):
                    if not math.isfinite(value):
                        raise ValueError("non-finite coordinate")
                    lower[axis] = min(lower[axis], value)
                    upper[axis] = max(upper[axis], value)
        finally:
            evaluated.to_mesh_clear()
    if not meshes:
        raise ValueError("no meshes")
    size = [round(b - a, 6) for a, b in zip(lower, upper)]
    total = sum(m["triangles"] for m in meshes)
    print(json.dumps(dict(meshes=meshes, triangles=total, dimensions=size, rigs=rigs)))
    if total > args.triangles or (args.meshes is not None and len(meshes) != args.meshes):
        raise ValueError("geometry budget or count mismatch")
    if args.height is not None and not math.isclose(size[2], args.height, abs_tol=0.001):
        raise ValueError("height mismatch")
    if args.require_rig and not any(r["bones"] for r in rigs):
        raise ValueError("missing armature")


if __name__ == "__main__":
    main()
