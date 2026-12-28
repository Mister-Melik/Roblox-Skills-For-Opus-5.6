# Surface and assembly lab

## Fix a rock that looks like wet plastic

Keep the camera, lighting and graphics settings constant. Capture the suspect surface beside a matte reference at normal and glancing angles. Disable one map at a time on a private copy.

| Symptom | Controlled experiment | Correction |
| --- | --- | --- |
| Bright uniform streak | Replace metalness with black, roughness with a high value and normal with flat. Restore maps one at a time. | For dry stone try 0 metalness and 0.8 roughness as a starting swatch. Check for inverted gloss, packed channels or data treated as color. Preserve a narrower highlight only where wet, polished or worn. |
| Relief looks dented | Compare the baked normal with a neutral RGB 127 / 127 / 255 map. Move a directional light across a known raised edge. | Use OpenGL tangent-space normals. Convert a known DirectX source once. Inspect mirrored islands and triangulation before flipping channels. |
| Bright seams at distance | Compare full and reduced texture resolutions under the same light. | Dilate UV island borders into unused pixels. Match the final triangulation to the bake. Repaint UV and mirrored edges and test again at a lower graphics setting. |
| Doubled shadows | Compare the unlit source color to the lit result at two sun angles. | Remove baked directional highlights and shadows from albedo. Reserve edge wear for actual contact points. Check mesh tint multiplication. |

[Studio PBR behavior](https://create.roblox.com/docs/art/modeling/surface-appearance) · [Texture specifications](https://create.roblox.com/docs/art/modeling/texture-specifications)

## Build a family of reusable assets

1. Measure the largest on-screen size during normal movement. Put silhouette breaks in geometry. Sculpt fractures in planes that follow material grain. Use a broad bevel where a highlight explains an edge. Keep micro-detail in texture maps if it remains visible.
2. Duplicate the high mesh for baking. Retopologize around the outline, opening, sockets and contact edges. Apply the intended triangulation. Inspect face orientation, zero-area triangles, open borders and UV stretching with a checker. Set color textures to sRGB and numerical maps to Non-Color in Blender. Bake the low mesh from the high with a cage and check for projection through neighboring surfaces.
3. Put modular building pivots on one snap grid. Use shared trim for window frames, roof seams and sills. Vary roofline, shutter state and facade depth before adding scattered clutter. Place handles, thresholds and light consistently where a player can enter. Give sealed buildings a distinct shutter or barrier. Revisit the farthest house with the camera right against its door.
4. Reuse assets by ID and compare loaded texture memory and draw cost along the same route. For distant silhouettes collapse invisible interior detail. Preserve nearby collision during detail transitions. Compare a slow approach, fast return and low graphics setting for disappearing walls, floating props and duplicate shadows.

## Test a doorway before import

From the art skill directory use new output paths and a trusted local Sculta 0.5.1 CLI.

```sh
sculta eval --strict --scene --critique --profile visual --out gate.glb --render gate.png assets/gate.pipe
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python scripts/audit_glb.py -- gate.glb --meshes 7 --height 2.38 --triangles 200
```

The GLB has seven mesh objects and 188 triangles. The leaf, rails and handle share a moving group. Its intended hinge is at (0, 0.045, 0) in Z-up meters. Each of the four moving parts is checked against all three fixed parts at 37 angles from closed to 90°. The 2 cm margin is a design choice. Sampling can miss collisions between angles. For a regression test move the right post from X 1.33 to 1.24 in a scratch copy. Expect an invariant failure mentioning the leaf and right post. A bare `assert swing_clear(...)` can return success for a negative distance on this CLI. Compare against a positive margin explicitly.

This exports geometry. Verify the hinge and grouping after coordinate conversion. In Studio use a single owner for motion, one simple moving blocker and fixed jamb collision. Have the server validate reach, lock and current state, then replicate the transition. Reopen or pause if the player obstructs closing. Check two clients interacting together, camera clearance, both approaches, a late join and streaming the door out and back in. Confirm that the visible opening and traversable opening agree at each step.
