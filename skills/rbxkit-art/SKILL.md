---
name: rbxkit-art
description: "Model and audit Roblox 3D assets with Sculta (Sculpta) and Blender. Use for materials, PBR textures, pivots, moving assemblies, mesh budgets, scale and import failures."
---

# Sculta modeling and Blender handoff

1. Record dimensions in studs and authoring units, forward and up, pivot, ground plane, collision, part count, triangle budget, materials and camera. Check rights and whether this is an in-experience mesh or an avatar item. Avatar categories have separate requirements.
2. For procedural hard surfaces use the project's current tools or try Sculta. Verify the actual executable and dialect. For organic topology, UV seams, skinning or keyframes use Blender or the existing DCC. With only Studio, block out bounds and attachment points and report the missing export step. Do not infer a Sculpta endpoint or claim a rig from a static GLB.
3. Inspect silhouette at gameplay size, contact, normals and material breaks. Run [audit_glb.py](scripts/audit_glb.py) in a new Blender background process on a trusted self-contained GLB. It measures evaluated triangles, dimensions, slots and armatures. A local budget pass cannot verify Studio acceptance.
4. For material response, seams or reusable architecture use the [surface and assembly lab](references/surfaces.md). For skinning and articulated export use the [motion lab](references/motion.md) and rbxkit-character. Pair effects with rbxkit-effects and collision tests with rbxkit-world.
5. Preview in the intended sandbox. Check against a reference block, orientation, roughness in grazing light, pivot after re-import, actual triangle and draw costs, and collisions through full travel. Upload and permission changes require separate authorization and appropriate ownership. Keep credentials out of scripts. Save editable source, tool versions, preview and measured discrepancies.

Optional calibration fixtures stay outside the player's project. Use the [export test](references/relay.md) and [relay.pipe](assets/relay.pipe) to isolate missing meshes. Sculta 0.5.1 exports the most recently modified part by default. Use --scene and check all three meshes. For pivot and clearance testing see [gate.pipe](assets/gate.pipe).

[Sculta](https://github.com/devutilities/sculta-3d) · [Roblox specifications](https://create.roblox.com/docs/art/modeling/specifications) · [Export settings](https://create.roblox.com/docs/art/modeling/export-requirements)
