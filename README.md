# Toribash EUC Simulator

Ride an electric unicycle in Toribash using a native articulated rider, physical suspension, continuous tire contact and locally emulated Begode firmware.

## Play — Alpha 0.1 (T82)

**Windows / Steam / Toribash 5.78 or later / single-player Free Play**

The playable installer is **Toribash-EUC-Alpha-0.1-T82-Discord.zip** (17.64 MB). Obtain the alpha archive from the community distribution or the repository's [Releases page](https://github.com/metawareness/toribash-euc/releases) when it is attached. Do not use GitHub's **Code > Download ZIP** for the playable installer.

1. Open Toribash and enter `/dl v8-alpha-handsonly4p.tbm` in chat.
2. Once the mod has downloaded, close Toribash.
3. Extract the alpha ZIP.
4. Inside the extracted folder, double-click **Install Toribash EUC + Firmware.bat**. Select your Toribash installation folder if prompted.
5. Open the newly created **Toribash EUC** desktop shortcut.
6. Choose Free Play and enter `/ls euc.lua` in chat.
7. Once initialized, adjust the rider's joints and start riding.

**Always use the desktop shortcut** to start the firmware emulator. Internet access is required for initial installation; Python is bundled. If the installer cannot locate the original V8 mod, place the downloaded TBM file beside the installer and retry.

Space advances 10 physics frames; Shift+Space (or N) advances one frame. Lean to accelerate or brake, maintain balance, and experiment with turns and jumps.

## Share your replays

Try turning, braking, jumping and recovering from falls. Share the revision, a replay or video, and what felt natural or unrealistic.

### Alpha limitations

Single-player only. Native ghost prediction does not include scripted firmware and contact forces; replay extrapolation may diverge after recorded frames. Pad clipping is possible, and shell and seat contact are incomplete. The installer and stock firmware boot passed isolated tests on the development PC, but installation on another physical computer has not yet been verified. This is not a validated real-world safety or engineering simulator.

## Technical details and development history

The earlier T62 source preview and benchmarks below are retained for developers and physics research. They are **not required to play Alpha 0.1**.

- [Physics and validation](docs/PHYSICS.md)
- [Source and full-build dependencies](docs/BUILD.md)
- [Raw benchmark data](benchmarks/results/)
- [Third-party credits and redistribution status](docs/CREDITS.md)

### Optional legacy benchmarks (no firmware required)

1. Click **Code > Download ZIP** on GitHub and extract the ZIP.
2. Double-click **Install benchmarks.bat** and select your Toribash installation folder if asked.
3. Open Toribash Free Play.
4. Type `/ls euc_t54_contact.lua` for continuous tire contact or `/ls euc_t59_stop_lab.lua` for the suspension-stop comparison.

Both benchmarks automatically advance 400 physics frames. Results are saved in the game's data folder. These historical packaging variants omit custom rider definitions and need a clean-install test; the benchmark data comes from the original local builds. The continuous tire model currently supports flat ground only.

## Credits and terms

Free noncommercial experimental build. Not an official Toribash, Begode or Grizzla release. EUC Studio by Tarik Caramanico; power-pad CAD by vitea_lxrd; V8 native-hands community rider acquired separately and adapted locally. The original manufacturer firmware and complete original V8 rider are not bundled. See the alpha package's credits and component licenses; outstanding attribution and licensing questions should be resolved before wider distribution.

## Contributing

Open an issue with reproducible observations. Physics, replay fidelity, rider biomechanics and terrain support are welcome areas for research.
