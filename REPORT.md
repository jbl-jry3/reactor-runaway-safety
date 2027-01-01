# Report: finding the safe cooling limit of an exothermic batch reactor

## Summary

This study models a batch reactor that is cooled by a jacket and must stay below 120 °C. The hottest coolant that meets the limit is 70 °C, but it leaves a margin of only 3.3 °C. Raising the coolant to 71 °C causes a thermal runaway with a peak of 156.4 °C. A coolant temperature of 65 °C is a safer choice: it peaks at 74.7 °C and gives operators about 22 minutes to respond if the cooling fails after 1 hour.

## Aim

1. Find the hottest coolant that keeps the reactor below 120 °C.
2. Find how long operators have to respond if the cooling fails.

## Model

Reactant A turns into product B in a well-mixed batch reactor. The reaction is first order and gives off heat.

- Reaction rate: `r = k0 · exp(−Ea/RT) · C`
- Mass balance: `dC/dt = −r`
- Energy balance: `dT/dt = [(−ΔH) · r − UA · (T − Tc)] / ρcp`

| Input | Symbol | Value |
|---|---|---|
| Starting concentration | C0 | 3,000 mol/m³ |
| Rate constant at infinite temperature | k0 | 8.7 × 10⁷ 1/s |
| Activation energy | Ea | 80 kJ/mol |
| Heat of reaction | ΔH | −100 kJ/mol |
| Heat capacity of the mixture | ρcp | 1.8 × 10⁶ J/m³K |
| Cooling strength per unit volume | UA | 2,000 W/m³K |
| Temperature limit | | 120 °C |

Each batch starts at the coolant temperature and runs for 24 hours. MATLAB's `ode45` solves both balances together, with a relative tolerance of 10⁻⁸ because small errors matter near the runaway point.

## Checking the model

| Check | Expected |
|---|---|
| No cooling | Temperature rises by 166.7 °C, from (100,000 × 3,000) ÷ 1,800,000 |
| Energy balance, no cooling | Heat gained equals heat released at every time step |
| Very strong cooling | Concentration follows `C0 · exp(−kt)` within 1% |
| 70 °C and 71 °C coolant | Below 120 °C, then above 150 °C |
| Cooling failure at 65 °C | Passes 120 °C only after the cooling stops |

These run automatically in MATLAB every time the code changes.

## Results

### Safe coolant temperature

![Peak reactor temperature against coolant temperature](figures/peak_temperature.png)

Up to about 69 °C, hotter coolant raises the peak gently. Beyond that, the reaction makes heat faster than the jacket can remove it, and the peak climbs sharply.

![Reactor temperature over time](figures/temperature_profiles.png)

### Cooling failure after 1 hour

![Reactor temperature after the cooling fails](figures/cooling_failure.png)

| Coolant | Normal peak | Time to 90% conversion | Peak after failure | Time to reach 120 °C |
|---|---|---|---|---|
| 60 °C | 65.0 °C | 22.1 h | 212.4 °C | 41 min |
| 65 °C | 74.7 °C | 12.9 h | 205.8 °C | 22 min |
| 70 °C | 116.7 °C | 1.2 h | 169.8 °C | 2 min |

All three batches run away when the cooling fails, even though each one is safe in normal operation. The 70 °C batch reaches a lower peak because it has already used up more of its reactant by then, but it leaves almost no time to act.

## Conclusion

The reactor should not run at its 70 °C limit. Coolant at 65 °C keeps the normal peak 45 °C below the limit and gives about 22 minutes to respond to a failure. The cost is a slower batch: 90% conversion takes 12.9 hours instead of 1.2. Lower temperatures are safer still, but slower.

No coolant temperature tested removes the danger of a cooling failure, so a real reactor would also need protection such as a high temperature alarm, backup cooling or a relief system.

## Limitations

- The reaction and its values are illustrative, not measured data for a real chemical.
- The mixture is assumed to be perfectly mixed, with constant properties.
- Coolant temperature and cooling strength stay constant until the failure.
- Side reactions, boiling and pressure are not modelled.

## Next steps

- Use published data for a real reaction.
- Test how fouling, which weakens the cooling, moves the safe limit.
- Compare adding the reactant slowly with adding it all at the start.
