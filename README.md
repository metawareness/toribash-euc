# Toribash EUC Simulator

A physics-driven electric unicycle experiment for Toribash, with a jointed rider, motor balancing, suspension and continuous tire contact.

<!-- Add gameplay GIF or video here once community replays are available. -->

## Try it

**Experimental source preview (T62).** The complete rideable build depends on separately obtained rider, visual and firmware components. A full one-click riding release is not yet available.

For now, try two physics benchmarks (no firmware required):

1. Click **Code > Download ZIP** on GitHub and extract the ZIP.
2. Double-click **Install benchmarks.bat** and select your Toribash installation folder if asked.
3. Open Toribash Free Play.
4. Type **/ls euc_t54_contact.lua** for continuous tire contact or **/ls euc_t59_stop_lab.lua** for the suspension-stop comparison.

Both benchmarks automatically advance 400 physics frames. Results are saved in the game's data folder. These public packaging variants omit custom rider definitions and need a clean-install test; the published benchmark data comes from the original local builds.

## Share your replays

When the complete riding release is available, try aggressive turns, braking, jumps and recovery from falls. Share your replays and describe what felt natural or unrealistic. Include the revision, steps to reproduce and any telemetry.

## Technical details

- [Physics and validation](docs/PHYSICS.md)
- [Source and full-build dependencies](docs/BUILD.md)
- [Raw benchmark data](benchmarks/results/)
- [Third-party credits and redistribution status](docs/CREDITS.md)

T62 is an experimental development snapshot, not a validated representation of real-world EUC safety or performance. The continuous tire currently supports flat ground only.

## Contributing

Open an issue with reproducible observations. Physics, replay fidelity, rider biomechanics and terrain support are welcome areas for research.
