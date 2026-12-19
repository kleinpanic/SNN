# Spiking Neural Network Simulation

[![CI](https://github.com/kleinpanic/SNN/actions/workflows/ci.yml/badge.svg)](https://github.com/kleinpanic/SNN/actions/workflows/ci.yml)

A small spiking neural network (SNN) in C with a live terminal UI built on ncurses. Ten leaky integrate-and-fire neurons get scheduled external pulses and random background noise, and talk to each other through randomly wired synapses with conduction delays, neurotransmitter depletion and spike-timing dependent plasticity (STDP). You watch every neuron's membrane potential, firing and refractory state update in the terminal.

## Requirements

- GCC (or any C99 compiler) and `make`
- ncurses development headers
- The math library (`-lm`, part of glibc)

```bash
# Debian/Ubuntu
sudo apt-get install libncurses-dev

# Fedora
sudo dnf install ncurses-devel
```

## Build

```bash
make          # builds ./snn
make debug    # clean rebuild with -g
make clean
```

## Usage

```bash
./snn
```

The simulation runs for 1000 simulated ms, one step per ms, redrawing every 30 ms of wall time (about 30 seconds in total). It needs a real terminal of at least 80 columns by 24 rows.

Each neuron gets one row:

- `FIRING!` (green) on the step it spikes, `Refractory` (red) while it recovers
- a `[####      ]` bar filled in proportion to its potential over the threshold
- `V=` its membrane potential and `Spikes=` its spike count so far

Press `q` to stop early. At the end a summary screen lists each neuron's spike count and its external pulse interval; press any key to exit.

The random seed comes from the clock, so the wiring and noise differ on every run.

## The model

All parameters are `#define`s at the top of `SNN.c`; change them and rebuild.

**Neurons** (10, discrete-time leaky integrate-and-fire, 1 ms step)

| Parameter | Value |
|---|---|
| Threshold | 1.0 |
| Reset potential | 0.0 |
| Refractory period | 5 ms (inputs are ignored while refractory) |
| Leak | potential × 0.95 every step it does not fire |

Each step a neuron adds its delayed synaptic input, its external pulse and any noise, then fires if its potential is at or above threshold and it is not refractory. Firing resets the potential and starts the refractory period.

**Inputs**

- External pulses: +1.0 (enough to fire on its own) every N ms, with N = 100, 90, 110, 80, 120, 70, 130, 60, 140, 50 ms for neurons 0 to 9.
- Noise: each neuron has a 5% chance each ms of a +0.2 pulse.

**Synapses** (20, random pre → post pairs, no self-connections)

- Initial weight uniform in 0 to 0.5, clamped to 0 to 1.
- Conduction delay of 1 to 5 ms, held in a circular delay buffer.
- Delivered current = weight × available neurotransmitter. A spike uses up all the neurotransmitter; it recovers by 0.01 per ms (full again after about 100 ms).

**STDP** (pair-based, nearest spikes, applied once when a spike happens)

- Post fires Δt ms after pre (0 < Δt < 50): Δw = 0.01 · e^(−Δt/20)
- Pre fires Δt ms after post (0 < Δt < 50): Δw = −0.012 · e^(−Δt/20)

STDP uses the times the neurons fire, not the delayed arrival times. Weights are not shown in the UI.

## License

GPL-3.0. See [LICENSE](LICENSE).
