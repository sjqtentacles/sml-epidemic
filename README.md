# sml-epidemic

[![CI](https://github.com/sjqtentacles/sml-epidemic/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-epidemic/actions/workflows/ci.yml)

Zero-dependency Standard ML library for compartmental epidemic modelling (SIR/SEIR) with RK4 integration.

## API

```sml
signature EPIDEMIC =
sig
  type sir  = { s:real, i:real, r:real }
  type seir = { s:real, e:real, i:real, r:real }

  val stepSIR  : {beta:real, gamma:real, dt:real} -> sir -> sir
  val runSIR   : {beta:real, gamma:real, dt:real, steps:int, init:sir} -> sir list

  val stepSEIR : {beta:real, gamma:real, sigma:real, dt:real} -> seir -> seir
  val runSEIR  : {beta:real, gamma:real, sigma:real, dt:real, steps:int, init:seir} -> seir list

  val r0                    : {beta:real, gamma:real} -> real
  val herdImmunityThreshold : real -> real
  val peakInfection         : sir list -> {step:int, i:real}
end
```

## Worked example

```sml
(* SIR model: 1000 people, 1 infected, R0=3 *)
val init : Epidemic.sir = {s=999.0, i=1.0, r=0.0}
val traj = Epidemic.runSIR {beta=0.3, gamma=0.1, dt=0.5, steps=200, init=init}

(* Find peak infection *)
val {step, i=iMax} = Epidemic.peakInfection traj

(* Herd immunity threshold for R0=3 *)
val hit = Epidemic.herdImmunityThreshold 3.0  (* 0.667 *)
```

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
runs a single RK4 step and a 60-day trajectory for both the SIR and SEIR
models, plus R0, herd immunity threshold, and peak-infection lookup (output
is byte-identical under MLton and Poly/ML):

```
Epidemic demo
R0                       = 3.0000
herd immunity threshold  = 0.6667
stepSIR once             = s 0.9867, i 0.0122, r 0.0011
SIR trajectory length    = 61
peak infection           = step 27, i 0.3036
final SIR state          = s 0.0683, i 0.0405, r 0.8912
stepSEIR once            = s 0.9872, e 0.0026, i 0.0093, r 0.0010
SEIR trajectory length   = 61
```

## Scope and limitations

- Uses frequency-dependent (standard incidence) transmission: force of infection = β·S·I/N.
- RK4 integrator; use small dt (≤ 0.5 day) for accuracy.
- Does not model demographics, age structure, spatial spread, or stochastic effects.
- SEIR adds an exposed (latent) compartment with rate σ = 1/incubation period.
- `peakInfection` scans the SIR trajectory; for SEIR, extract the `i` field manually.

## Build and test

Requires [MLton](http://mlton.org/) and Poly/ML in PATH.

```
make all-tests
```
