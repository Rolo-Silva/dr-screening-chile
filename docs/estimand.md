# DR screening coverage from REM: operational definition

**Decision (2026-12-09, Rolando):** the per-exam report/classification fraction r is not used
to adjust coverage, because missing results cannot be separated from incomplete recording.
Main estimand: screening contact coverage (retinography or fundus examination taken).
r and its decomposition are reported as a finding about the recording system.

## Main estimand
    C_taken = P / D
P = persons under PSCV control with a fundus evaluation in the last 12 months (P4, December
cut-off); D = population with diabetes. Exam counts from A29 section F (UAPO only) are used to
describe volume and the exam/person excess, not to replace P.

## Secondary: recording completeness (descriptive)
- r = R / E by year, platform (HD vs local) and facility pattern (zero results,
  results exceeding captures, other). Not a coverage adjustment.
- Person-level bounds on P_R / P and the C2 cascade below are kept as a sensitivity analysis
  showing how far coverage could fall if missing results were true non-classification.

---

Name: report-adjusted screening coverage. It is an upper bound on conclusive
screening coverage, not effective (process) coverage: a report can state that
the image is ungradable.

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

## Screening cascade (persons, share of D)
| Step | Quantity | Observed in REM? |
|---|---|---|
| C0 contact | persons with exam taken (P) | P4 (persons), A29 F (exams) |
| C1 reported | persons with >= 1 reported exam (P_R) | bounded only (above) |
| C1b result delivered | results delivered to the person (A29 F 29101700/01; 29201017/18 in 2025), exams not persons | yes, as counts |
| C2 conclusive | persons with a conclusive outcome by the rule below (P_G) | no; ungradable share u external |
| C3 referred if positive | screen-positive or ungradable persons referred | no |
| C4 seen | referred persons seen by ophthalmology | no |

Person-level conclusive rule (C2), from the NHS DESP action ordering
(R3AM1 > R3AM0 > R3SM1 > R2M1 > R1M1 > R2M0 > U > R3SM0 > R1M0 > R0M0;
the most urgent eye sets the action):
- conclusive if both eyes are gradable, or if any gradable eye shows
  referable disease (ranked above U);
- not conclusive if one eye is ungradable and the gradable eye shows no
  referable disease (the person's outcome is U: repeat imaging or slit lamp).
Chilean guidance (GES 31 quick guide 2016) does not define ungradable handling.

C2 = C1 * (1 - u), with u the share of persons whose outcome is U. Sensitivity range for u from external sources only:
DART clinical validation 20/1123 exams ungradable (1.8%, selected sample;
Arenas-Cavalli 2021, doi:10.1038/s41433-020-01366-0); Diabetic Eye Screening
Wales 6.4-9.0% of participants per year 2021-22 to 2023-24 (PHW annual
statistical report 2023-24). Ungradable results are usually referred or
recalled, so they are a failure of C2 but not necessarily of C3.

## Not effective coverage
C_rep adjusts contact coverage for one process step (exam read). It does not
adjust for gradability (C2), referral (C3), attendance (C4), treatment, or
visual outcome. Effective process coverage would require at least C2 and C3.
Effective coverage of DR care is outcome-anchored (visual acuity) and is out of scope.

## Exam definitions (REM A29 section F, audited 2026-12-09)
| Item | 2023 | 2024 | 2025 |
|---|---|---|---|
| Retinography captured | 29101695 | 29101695 | 29201016 |
| Fundus exam by ophthalmologist (no / with alteration) | 29101693/94 | 29101693/94 | 29201014/15 |
| Reports received (HD and local; no / with suspected alteration) | 29101696-99 | 29101696-99 | 29101696-99 |
| Total column | Col01 | Col01 | Col01 |
| P4 persons with current fundus exam (Dec cut-off, Col01) | P4190950 | P4190950 | P4190950 |

- Report fraction (per exam): definition A, retinography only (the only modality with a taken/reported split).
- Person bounds: definition B, retinography + ophthalmologist exam, because P4 counts persons
  with any fundus evaluation. Both still omit fundus exams outside A29 section F, so the
  alignment assumption (A2) fails where E < P (2025 nationally).

## Meaning of "reported" (REM manual 2025-2026, Series A, A29 section F)
- Section F covers diabetic retinopathy screening of persons with DM2 **in UAPO** only.
- Retinographies are uploaded to Hospital Digital or a local platform, where AI or an
  ophthalmologist classifies them as without alteration or with suspected alteration; the
  suspected ones must be read by an ophthalmologist. The two rows per platform therefore count
  uploaded-and-classified images, not ophthalmologist reports. R/E is an upload-and-
  classification fraction.
- The manual states that a result is valid for one year "or the period the specialist deems
  appropriate according to the findings". Only the 2025-2026 manual was checked.
