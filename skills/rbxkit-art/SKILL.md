---
name: rbxkit-art
description: "Create and validate Roblox 3D assets with Sculta (sometimes called Sculpta), Blender, rigs and animation. Use for mesh budgets, scale, skinning or import failures."
---

# Sculta modeling and Blender handoff

1. Record dimensions in studs and authoring units, forward and up, pivot, ground plane, collision, part count, triangle budget, materials and camera. Check rights and whether this is an in-experience mesh or an avatar item. Avatar categories have separate requirements.
2. For procedural hard surfaces start with Sculta. Verify the actual executable and dialect. For organic topology, UV seams, skinning or keyframes use Blender or the existing DCC. With only Studio, block out bounds and attachment points and report the missing export step. Do not infer a Sculpta endpoint or claim a rig from a static GLB.
3. [Build the relay](references/relay.md) with [relay.pipe](assets/relay.pipe). Inspect silhouette at gameplay size, contact, normals and material breaks. Run [audit_glb.py](scripts/audit_glb.py) in a new Blender background process on a trusted self-contained GLB. It measures evaluated triangles, dimensions, slots and armatures. A local budget pass cannot verify Studio acceptance.
4. For articulated assets use the [motion lab](references/motion.md). For static props choose simple collision proxies, a deliberate pivot and a snap grid. Prefer reuse over unique large textures. Record triangle and draw costs after import. Pair effects with rbxkit-effects and collision tests with rbxkit-world.
5. Preview in the intended sandbox. Verify bounding box against a reference block, orientation, materials, shadow, collision, origin and scale after re-import. Upload and permission changes require separate authorization and appropriate ownership. Keep credentials out of scripts. Save editable source, tool versions, preview and measured discrepancies.

Example — “The lantern exports as a gemstone alone.” Compare the source part list to GLB meshes. Sculta 0.5.1 exports the most recently modified part by default. Use --scene and verify the three meshes before touching Studio.

[Sculta](https://github.com/devutilities/sculta-3d) · [Roblox specifications](https://create.roblox.com/docs/art/modeling/specifications) · [Export settings](https://create.roblox.com/docs/art/modeling/export-requirements)
