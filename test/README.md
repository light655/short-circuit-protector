# Short-circuit protector tests

| File | Purpose |
|---|---|
| [setup/](setup) | KiCad 9 drawings of the test circuits |
| [plot_current_limit.py](plot_current_limit.py) | Plots the current limit against RV1 (datasheet Figure 2) from the datasheet equations |
| [data/rev1.0](data/rev1.0) | Measurements from April 2025 and the R scripts that plot them |

## Measurements

| Files | Test |
|---|---|
| `in_1u`, `in_10u`, `in_100u`, `in_220u` | Automatic startup with an RC circuit at the input; the name gives the capacitance in µF |
| `short`, `short_current` | Response to a short circuit at the output |

Files ending in `_clean` are the ones the scripts plot.

## Plotting

Needs R with ggplot2. Run the scripts from the data folder:

```bash
cd data/rev1.0 && Rscript plot_startup.r && Rscript plot_short.r
```

`plot_startup.r` makes `startup.png` and `plot_short.r` makes `short_current.png`.

The current-limit figure needs Python 3 with Matplotlib and NumPy. Run it from the repository root:

```bash
python3 test/plot_current_limit.py
```

It writes `docs/images/fig_current_limit.png`.
