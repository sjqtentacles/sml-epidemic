(* demo.sml - SIR/SEIR compartmental epidemic models via RK4 integration.
   Deterministic: fixed parameters and step counts, no wall clock, no
   randomness. Identical output on every run and both compilers. *)

structure Epi = Epidemic

fun fmtR n r =
  let val r = if Real.== (r, 0.0) then 0.0 else r
  in Real.fmt (StringCvt.FIX (SOME n)) r end

val () = print "Epidemic demo\n"

val beta  = 0.3   (* transmission rate *)
val gamma = 0.1   (* recovery rate *)
val dt    = 1.0   (* one-day step *)

val r0 = Epi.r0 { beta = beta, gamma = gamma }
val () = print ("R0                       = " ^ fmtR 4 r0 ^ "\n")
val () = print ("herd immunity threshold  = " ^ fmtR 4 (Epi.herdImmunityThreshold r0) ^ "\n")

val init : Epi.sir = { s = 0.99, i = 0.01, r = 0.0 }
val next = Epi.stepSIR { beta = beta, gamma = gamma, dt = dt } init
val () = print ("stepSIR once             = s " ^ fmtR 4 (#s next)
                ^ ", i " ^ fmtR 4 (#i next) ^ ", r " ^ fmtR 4 (#r next) ^ "\n")

val traj = Epi.runSIR { beta = beta, gamma = gamma, dt = dt, steps = 60, init = init }
val () = print ("SIR trajectory length    = " ^ Int.toString (List.length traj) ^ "\n")

val { step = peakStep, i = peakI } = Epi.peakInfection traj
val () = print ("peak infection           = step " ^ Int.toString peakStep
                ^ ", i " ^ fmtR 4 peakI ^ "\n")

val last = List.last traj
val () = print ("final SIR state          = s " ^ fmtR 4 (#s last)
                ^ ", i " ^ fmtR 4 (#i last) ^ ", r " ^ fmtR 4 (#r last) ^ "\n")

val sigma = 0.2   (* incubation rate *)
val initSEIR : Epi.seir = { s = 0.99, e = 0.0, i = 0.01, r = 0.0 }
val nextSEIR = Epi.stepSEIR { beta = beta, gamma = gamma, sigma = sigma, dt = dt } initSEIR
val () = print ("stepSEIR once            = s " ^ fmtR 4 (#s nextSEIR)
                ^ ", e " ^ fmtR 4 (#e nextSEIR) ^ ", i " ^ fmtR 4 (#i nextSEIR)
                ^ ", r " ^ fmtR 4 (#r nextSEIR) ^ "\n")

val trajSEIR = Epi.runSEIR { beta = beta, gamma = gamma, sigma = sigma, dt = dt,
                              steps = 60, init = initSEIR }
val () = print ("SEIR trajectory length   = " ^ Int.toString (List.length trajSEIR) ^ "\n")
