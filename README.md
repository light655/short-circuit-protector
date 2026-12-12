# Adjustable & Resettable Short-Circuit Protector

Goes between a 3–5 V supply and your project, and cuts the power on a short circuit or overload. Set the trip current with a potentiometer and reset with a push button.

Product page: <https://light655.github.io/Product/short-circuit-protector.html>

Current hardware: **Rev 1.1**. See [CHANGELOG.md](CHANGELOG.md) for revision history.

![Typical application of the protector module](docs/images/fig_typical_application.png)

## Key features

- Adjustable current limit (trip current), 0.1–2.9 A
- Latches off on a fault, with a red LED; push-button reset
- 8 ms deglitch, so short start-up surges don't trip it
- 60 mΩ (typical) MOSFET switch
- Based on the Texas Instruments TPS25200 eFuse IC

## Specifications

| Parameter | Condition | Value |
|---|---|---|
| Input voltage | | 3–5 V |
| Current limit | Set by RV1 | 100 mA to 2.9 A, nominal |
| Deglitch time | | 8 ms |
| Switch resistance | | 60 mΩ typical |
| Automatic startup | Input rise time constant | ≤ 100 µs; start with the button if slower |
| Board size | | 40 × 19.5 mm |

Current limit for some RV1 settings:

| Resistance of RV1 | Min. | Nominal | Max. |
|---:|---:|---:|---:|
| 0 kΩ | 2770 mA | 2950 mA | 3120 mA |
| 5.9 kΩ | 2340 mA | 2500 mA | 2660 mA |
| 15.6 kΩ | 1860 mA | 2000 mA | 2140 mA |
| 31.7 kΩ | 1380 mA | 1500 mA | 1620 mA |
| 64.0 kΩ | 908 mA | 1000 mA | 1100 mA |
| 160.6 kΩ | 435 mA | 500 mA | 571 mA |
| 289.1 kΩ | 247 mA | 300 mA | 358 mA |
| 930.2 kΩ | 61 mA | 100 mA | 141 mA |

These limits are calculated, not measured on the module. See the [datasheet](docs/datasheet_r1-1.pdf) for the equations and test results.

## Connectors

| Ref | Function |
|---|---|
| J1 | Input screw terminal (pin 1 GND, pin 2 IN+) |
| J2 | Output screw terminal (pin 1 GND, pin 2 OUT+) |
| J101 | Logic pins (pin 1 GND, pin 2 EN, pin 3 FAULT, active-low) |
| JP1 | Measure RV1 here with the power off. Shorting it bypasses RV1 and sets the limit to 2.9 A |
| RV1 | Current-limit adjustment |
| SW1 | Reset / manual start |
| D1 (red) | Fault |

## Warnings

- 3–5 V inputs only. Do not use it with higher voltages.
- Don't add a capacitor at the input. Put any bulk capacitance between the module and the load.
- Wiring inductance causes a voltage spike at the input when the module shuts off. Twisting the two supply wires together reduces it.

## Repository layout

| Folder | Contents |
|---|---|
| [hardware/](hardware) | KiCad project (needs KiCad 10) and fabrication outputs (BOM, positions, Gerbers) |
| [docs/](docs) | Datasheet, schematic PDF, images; older documents in [docs/archive](docs/archive) |
| [test/](test) | Test circuits, measurement data and plot scripts |

## License

| Part | License |
|---|---|
| Hardware design files ([hardware/](hardware)) | [CERN-OHL-S v2](LICENSE) (strongly reciprocal) |
| Test scripts ([test/](test)) | [MIT](test/LICENSE) |
| Documentation and images ([docs/](docs)) | [CC BY 4.0](docs/LICENSE) |

Figure 2 (current-limit threshold graph) in datasheet versions 1.1.1 and earlier, including those in [docs/archive](docs/archive), is taken from the Texas Instruments TPS25200 datasheet. It is © Texas Instruments and is not covered by CC BY 4.0.

Copyright © 2025–2026 Chen, Liang-Yu.
