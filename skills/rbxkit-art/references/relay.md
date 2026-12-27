# Relay crystal lab

From a fresh copy of the skill folder, verify the trusted local CLI with `sculta --version` and `sculta spec`. The tested 0.5.1 CLI needs no API key for this job.

```sh
sculta eval --strict --scene --critique --profile visual --out relay.glb --render relay.png assets/relay.pipe
sculta inspect relay.glb
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python scripts/audit_glb.py -- relay.glb --meshes 3 --triangles 300 --height 1.44
```

The model is Z-up in meters. Expect an octagonal foot on the ground, a brass collar and a six-sided crystal. Overall dimensions are 1.44 m per axis. The 300-triangle ceiling is this exercise's budget. Distinguish source polygons from triangles after export. Blender converts glTF coordinates on import. Compare world-space size and inspect ground contact before applying scale.

For Sculta MCP inspect the available schema, use a private scene and restrict file output to the project. Inspect state, checkpoint if supported, request strict evaluation, inspect lint and render the whole scene. Roll back a failed edit. Never reset a shared scene for a prop. The CLI path is independent of MCP.

Troubleshoot in order. Missing part → export scope. Mirrored faces → negative transforms and normals. Wrong size → one calibration cube through the same importer. Invisible glow → preview Studio material and lights. High draw cost → profile slots and repeated mesh reuse before decimation. A simple collider often preserves silhouette better than simplifying gameplay geometry.
