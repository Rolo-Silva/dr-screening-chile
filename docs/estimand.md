# Report-adjusted DR screening coverage: operational definition

## Estimand
Proportion of the population with diabetes (D) who had a diabetic retinopathy
screening retinography that was reported (graded) in the reference period:

    C_rep = P_R / D

P_R (persons with >= 1 reported exam) is not observed in REM.

## Observed quantities (REM, 2023 onward)
- E: diabetes retinographies taken (A29 section F; diabetes-specific since 2023).
- R: diabetes retinographies reported (A29 section F; taken/reported split since 2023).
- P: persons with a current fundus exam (P4).
- D: population with diabetes (population-based denominator; program-based as secondary).
- r = R / E: per-exam report fraction. k = E / P - 1: exam/person excess.

## Exam-level (point) estimate
    C_rep_point = (P / D) * r
Requires A1: reporting is independent of whether an exam is a repeat or a
counting-unit artifact (non-differential reporting within the unit).

## Person-level bounds (no A1)
Under A2 (alignment: every exam in E belongs to a person in P, every person in P
has >= 1 exam in E, same period):

    max(0, R - (E - P)) <= P_R <= min(R, P)
    in fractions of P:  max(0, r(1+k) - k) <= P_R / P <= min(1, r(1+k))

Computed per facility and summed (tighter than pooled bounds), then divided by D.

## Zero-report facilities
16-19% of captures occur in facilities recording zero reports. Two scenarios:
- as_recorded: zero means not reported (lower).
- registration_gap: impute the network report fraction (upper sensitivity).

## Not effective coverage
C_rep adjusts contact coverage for one process-quality step (exam read). It
does not adjust for referral completion, treatment, or visual outcome.
Effective coverage of DR care is outcome-anchored (visual acuity) and is out of scope.
