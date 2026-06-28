# sml-epidemic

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
