# PEMFC Chemical Degradation Model

MATLAB implementation of a zero-dimensional kinetic model for PFSA membrane chemical degradation in proton exchange membrane fuel cells (PEMFCs).

## Features

- 23-reaction degradation mechanism
- Peroxide generation
- Fenton chemistry
- Side-chain degradation
- Polymer backbone unzipping
- Membrane property degradation
- 5000-hour lifetime simulation
- Mechanism ranking
- Parameter sensitivity analysis
- Interaction network generation

## Project Structure

```text
parameters/
mechanisms/
ode/
studies/
figures/
results/
```

## Requirements

- MATLAB R2023a or later

## Running

Run

```matlab
main
```

to reproduce all simulations and figures.

## References

- Chen et al. (2024)
- Frühwirt et al. (2020)
- Karpenko-Jereb et al. (2016)
- Shah et al. (2009)