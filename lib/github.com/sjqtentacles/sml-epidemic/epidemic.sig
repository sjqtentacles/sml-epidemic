signature EPIDEMIC =
sig
  type sir  = { s:real, i:real, r:real }
  type seir = { s:real, e:real, i:real, r:real }

  (* SIR RK4 step: beta=transmission rate, gamma=recovery rate, dt=time step (days) *)
  val stepSIR : {beta:real, gamma:real, dt:real} -> sir -> sir

  (* Run SIR for given number of steps, returning full trajectory *)
  val runSIR : {beta:real, gamma:real, dt:real, steps:int, init:sir} -> sir list

  (* SEIR RK4 step: sigma=incubation rate (1/incubation period) *)
  val stepSEIR : {beta:real, gamma:real, sigma:real, dt:real} -> seir -> seir

  val runSEIR : {beta:real, gamma:real, sigma:real, dt:real, steps:int, init:seir} -> seir list

  (* Basic reproduction number *)
  val r0 : {beta:real, gamma:real} -> real

  (* Herd immunity threshold: 1 - 1/R0 *)
  val herdImmunityThreshold : real -> real

  (* Find the time step index and value of peak infection in a trajectory *)
  val peakInfection : sir list -> {step:int, i:real}
end
