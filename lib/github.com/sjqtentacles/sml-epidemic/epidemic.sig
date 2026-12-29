signature EPIDEMIC =
sig
  type sir  = { s:real, i:real, r:real }
  type seir = { s:real, e:real, i:real, r:real }

  (* SIR RK4 step: beta=transmission rate, gamma=recovery rate, dt=time step (days) *)
  val stepSIR : {beta:real, gamma:real, dt:real} -> sir -> sir

  (* Run SIR for given number of steps, returning full trajectory
     (steps + 1 states, starting with init). Raises Domain if steps < 0. *)
  val runSIR : {beta:real, gamma:real, dt:real, steps:int, init:sir} -> sir list

  (* SEIR RK4 step: sigma=incubation rate (1/incubation period) *)
  val stepSEIR : {beta:real, gamma:real, sigma:real, dt:real} -> seir -> seir

  (* As runSIR, for the SEIR model. Raises Domain if steps < 0. *)
  val runSEIR : {beta:real, gamma:real, sigma:real, dt:real, steps:int, init:seir} -> seir list

  (* Basic reproduction number *)
  val r0 : {beta:real, gamma:real} -> real

  (* Herd immunity threshold, a fraction of the population: 1 - 1/R0, or 0
     when R0 <= 1 (the infection dies out without any immunity) *)
  val herdImmunityThreshold : real -> real

  (* Find the time step index and value of peak infection in a trajectory *)
  val peakInfection : sir list -> {step:int, i:real}
end
