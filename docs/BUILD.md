# Full-build source

The current riding revision is T62. This source preview is not a complete installable riding release. The original wheel template, mount-position edits, Lua scripts, original pad meshes and relay/supervisor source are included. The local integrated TBM includes third-party V8 content and is intentionally not included.

To reproduce the integrated build, authorized access to the exact V8 rider mod (v8-modern-final.tbm), compatible scan-render assets, and a functioning native emulator/firmware service is needed. The bridge uses 256-byte checksummed file cells in data/euc_t25_launcher/<session>/q.dat and a.dat, with Q/R messages and 432000 guest cycles per step. The native session adapter, bridge executable, proprietary firmware and dependencies are not bundled. The launcher expects the existing service to create ready.txt. Source scripts preserve that interface; they do not supply a replacement controller.

The source/euc_t62_wheel.tbm file is a wheel-only template, not a playable mod. The mount positions JSON records project-specific changes only. Full assembly automation and a one-click riding installer remain pending dependency and redistribution review.

Original local controls: start in Free Play; /ls euc_t62_ride.lua; Space advances 10 frames, Shift+Space or N advances one. Use native Toribash joint controls for the rider.
