# Reactor runaway safety study

[![MATLAB tests](https://github.com/jbl-jry3/reactor-runaway-safety/actions/workflows/matlab.yml/badge.svg)](https://github.com/jbl-jry3/reactor-runaway-safety/actions/workflows/matlab.yml)

A MATLAB model of a cooled batch reactor that finds the hottest coolant it can safely use, and how long operators have to react if the cooling fails.

![Peak reactor temperature against coolant temperature](figures/peak_temperature.png)

## Key results

- **The hottest safe coolant is 70 °C.** The reactor peaks at 116.7 °C, just under its 120 °C limit.
- **One degree more causes a runaway.** At 71 °C the peak jumps by 39.6 °C to 156.4 °C.
- **Cooler coolant buys time.** If the cooling fails after 1 hour, operators have about 2 minutes at 70 °C, 22 minutes at 65 °C and 41 minutes at 60 °C.

The reaction is illustrative, not a real chemical. See the [full report](REPORT.md) for the method, results and limitations.

## Why it matters

Some reactions give off heat. If the cooling cannot keep up, the mixture gets hotter, reacts faster and makes even more heat. This is a thermal runaway, and it can burst a reactor.

## Run it

You need MATLAB R2020a or later, with no extra toolboxes.

```matlab
reactor_safety    % run the study and save the graphs
runtests          % check the model
```

## Files

| File | What it does |
|---|---|
| `reactor_safety.m` | Runs the study and draws the graphs |
| `simulate_reactor.m` | Simulates one 24 hour batch with `ode45` |
| `reactor.m` | Mass and energy balance equations |
| `test_reactor.m` | Five checks, three against hand calculations |
| `REPORT.md` | Method, results and limitations |
