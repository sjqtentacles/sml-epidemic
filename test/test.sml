structure Tests =
struct
  open Harness
  fun close name (e, a, eps) = check name (Real.abs (e - a) <= eps)

  fun run () =
  let
    val () = section "R0 and herd immunity"
    val () = close "R0=beta/gamma" (2.5, Epidemic.r0 {beta=0.5, gamma=0.2}, 1e~12)
    val () = close "herd at R0=4" (0.75, Epidemic.herdImmunityThreshold 4.0, 1e~12)

    val () = section "SIR conservation"
    val n = 1000.0
    val init : Epidemic.sir = {s=999.0, i=1.0, r=0.0}
    val traj = Epidemic.runSIR {beta=0.3, gamma=0.1, dt=0.5, steps=100, init=init}
    val () = List.app (fn {s, i, r} =>
      close "S+I+R=N" (n, s+i+r, 0.001)) traj

    val () = section "SIR non-negativity"
    val () = List.app (fn {s, i, r} => (
      check "S >= 0" (s >= 0.0);
      check "I >= 0" (i >= 0.0);
      check "R >= 0" (r >= 0.0))) traj

    val () = section "peak infection"
    val {step, i=iMax} = Epidemic.peakInfection traj
    val () = check "peak step >= 0" (step >= 0)
    val () = check "peak i > 0" (iMax > 0.0)
    val () = check "peak i > init i" (iMax > 1.0)

    val () = section "SEIR conservation"
    val initSEIR : Epidemic.seir = {s=999.0, e=0.0, i=1.0, r=0.0}
    val trajSEIR = Epidemic.runSEIR {beta=0.3, gamma=0.1, sigma=0.2,
                                     dt=0.5, steps=100, init=initSEIR}
    val () = List.app (fn {s, e, i, r} =>
      close "S+E+I+R=N" (n, s+e+i+r, 0.01)) trajSEIR

  in Harness.run () end
end
