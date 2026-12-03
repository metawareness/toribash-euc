# Physics and validation

## Architecture

Toribash handles articulated rigid bodies and native joint constraints. A per-frame external controller interface exchanges eight sensor values and motor torque. The physics bridge applies motor and ground-contact wrenches through force couples rather than repositioning the rider or wheel. Step: 6 ms; length scale: 1.4 game units per metre; mass scale: 0.001 game mass units per kg.

## Continuous tire

A circular toroidal envelope is evaluated against a flat ground plane; major radius = 0.26446/1.4 m, minor radius = 0.05698/1.4 m. Normal force is a unilateral spring-damper (100000 N/m, 700 Ns/m). Tangential force uses regularized slip with friction coefficient 0.9 and 900 Ns/m slip damping. These are provisional parameters, not measured tire properties. Contact force acts at the hub with a moment distributed over four rotor nodes; motor torque is included in the same force couple with equal/opposite chassis reaction.

T54 isolated bench: 400 samples; up to 800 N external load plus rotor weight; +/-20 Nm drive pulses. Peak normal force 980.5 N; penetration 9.74 mm; slip 0.0616 m/s; maximum node deviation 2.22 mm. No claim about high-speed performance.

## Suspension

Native parallelogram guide hinges plus scripted spring, damping, bump and rebound forces. T59 tested six passive limit configurations under up to 500 N in both directions. Selected B9_86 measured -1.372 to 94.456 mm compression in the original 400-frame bench, versus -12.822 to 101.055 mm for B0. Native stops are finite-accuracy constraints, not guaranteed rigid under every impact. T60 integrates these limits. T62 changes pad visuals only.

## Rider and pad geometry

T62 mounts a community V8 articulated rider with native foot and pad contacts and grabbed hand assemblies. Body-mass estimates in telemetry are not validated runtime anthropometric measurements. Rounded pad meshes follow collision box extents; decorative mount necks do not collide. The model uses 24 environment joints, the locally observed active constraint budget.

## Limitations

- Flat-plane continuous contact only, not ramps or complex terrain.
- Full rider high-speed and impact testing remains incomplete.
- Replays may extrapolate beyond recorded externally driven frames without scripted forces. Native stops improve retention but cannot restore missing controller and tire forces.
- No quantified comparison against real EUC measurements.
- Public benchmarks remove offscreen custom rider blocks and have not been retested on a fresh installation.
