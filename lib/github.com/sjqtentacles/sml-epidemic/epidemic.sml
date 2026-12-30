structure Epidemic :> EPIDEMIC =
struct
  type sir  = { s:real, i:real, r:real }
  type seir = { s:real, e:real, i:real, r:real }

  (* ---------- SIR helpers ---------- *)

  fun sirAdd ({s=s1,i=i1,r=r1}:sir) ({s=s2,i=i2,r=r2}:sir) : sir =
    {s=s1+s2, i=i1+i2, r=r1+r2}

  fun sirScale k ({s,i,r}:sir) : sir = {s=k*s, i=k*i, r=k*r}

  fun sirDeriv beta gamma ({s,i,r}:sir) : sir =
    let val n = s + i + r
        val foi = if n < 1e~15 then 0.0 else beta * s * i / n
    in {s = ~foi, i = foi - gamma*i, r = gamma*i} end

  (* Use refs and split accumulation to work around Poly/ML asFPReg register bug *)
  fun stepSIR {beta, gamma, dt} (st : sir) : sir =
    let
      val h  = dt / 2.0
      val h6 = dt / 6.0
      val f  = sirDeriv beta gamma
      val rk1 = ref (f st)
      val rk2 = ref (f (sirAdd st (sirScale h (!rk1))))
      val rk3 = ref (f (sirAdd st (sirScale h (!rk2))))
      val rk4 = ref (f (sirAdd st (sirScale dt (!rk3))))
      val wk  = ref (sirAdd (sirScale 2.0 (!rk3)) (!rk4))
      val wk  = ref (sirAdd (sirScale 2.0 (!rk2)) (!wk))
      val wk  = ref (sirAdd (!rk1) (!wk))
    in sirAdd st (sirScale h6 (!wk)) end

  fun runSIR {beta, gamma, dt, steps, init} =
    let
      val () = if steps < 0 then raise Domain else ()
      val step = stepSIR {beta=beta, gamma=gamma, dt=dt}
      fun go 0 st acc = List.rev (st :: acc)
        | go n st acc = go (n-1) (step st) (st :: acc)
    in go steps init [] end

  (* ---------- SEIR helpers ---------- *)

  fun seirAdd ({s=s1,e=e1,i=i1,r=r1}:seir) ({s=s2,e=e2,i=i2,r=r2}:seir) : seir =
    {s=s1+s2, e=e1+e2, i=i1+i2, r=r1+r2}

  fun seirScale k ({s,e,i,r}:seir) : seir = {s=k*s, e=k*e, i=k*i, r=k*r}

  fun seirDeriv beta gamma sigma ({s,e,i,r}:seir) : seir =
    let val n   = s + e + i + r
        val foi = if n < 1e~15 then 0.0 else beta * s * i / n
    in {s = ~foi, e = foi - sigma*e, i = sigma*e - gamma*i, r = gamma*i} end

  fun stepSEIR {beta, gamma, sigma, dt} (st : seir) : seir =
    let
      val h  = dt / 2.0
      val h6 = dt / 6.0
      val f  = seirDeriv beta gamma sigma
      val rk1 = ref (f st)
      val rk2 = ref (f (seirAdd st (seirScale h (!rk1))))
      val rk3 = ref (f (seirAdd st (seirScale h (!rk2))))
      val rk4 = ref (f (seirAdd st (seirScale dt (!rk3))))
      val wk  = ref (seirAdd (seirScale 2.0 (!rk3)) (!rk4))
      val wk  = ref (seirAdd (seirScale 2.0 (!rk2)) (!wk))
      val wk  = ref (seirAdd (!rk1) (!wk))
    in seirAdd st (seirScale h6 (!wk)) end

  fun runSEIR {beta, gamma, sigma, dt, steps, init} =
    let
      val () = if steps < 0 then raise Domain else ()
      val step = stepSEIR {beta=beta, gamma=gamma, sigma=sigma, dt=dt}
      fun go 0 st acc = List.rev (st :: acc)
        | go n st acc = go (n-1) (step st) (st :: acc)
    in go steps init [] end

  fun r0 {beta, gamma} = beta / gamma

  fun herdImmunityThreshold r0v =
    if r0v <= 1.0 then 0.0 else 1.0 - 1.0 / r0v

  fun peakInfection traj =
    let
      fun go [] _ best = best
        | go ({s=_, i, r=_} :: rest) idx (bestIdx, bestI) =
            if i > bestI then go rest (idx+1) (idx, i)
            else go rest (idx+1) (bestIdx, bestI)
      val (step, i) = go traj 0 (0, 0.0)
    in {step=step, i=i} end
end
