# data-raw

## rem_extract/
Rows filtered from the verified single copy in ~/Documents/SERIES REM (see rem_sources.csv for path,
MD5 and DEIS version; all 2023-2025 files are preliminary). Produced by extract_year() in
R/source.R, which checks MD5 first; equivalent to (with CR removed):

    grep -E ';(29101695|29201016|29101696|29101697|29101698|29101699);' SerieA<year>  > a29_<year>.txt
    grep -E ';(29101693|29101694|29201014|29201015);'                   SerieA<year>  > expl_<year>.txt
    grep -E ';(P4190950|P4150602);'                                     SerieP<year>  > p4_<year>.txt

Columns: Mes;IdServicio;Ano;IdEstablecimiento;CodigoPrestacion;IdRegion;IdComuna;Col01..Col50.
A29 section F: 2910169x = retinography captured (2023-24), 29201016 (2025);
29101696-99 = reports received (HD / local, without / with suspected alteration);
29101693-94, 29201014-15 = fundus examination by ophthalmologist (without / with alteration).
P4190950 = persons under PSCV control with fundus exam in the last 12 months at cut-off.

## verified_national.csv
Figures verified by hand on 2026-12-08 (excess there uses definition B: retinography + fundus examination).

## Release used (audit 2026-12-09)
- 2025 SerieA: DEIS release dated 2026-10-22 (inside SERIE_REM_2025.zip, 7,127,194 lines).
  An earlier extract dated 2026-06-08 had ~25% fewer rows per month and is not used.
- 2023 SerieA: file dated 2024-06-19; 2024 SerieA: file dated 2025-07-31. Later DEIS
  releases for these years have not been checked.
- SerieP2025 is identical in both 2025 releases (same MD5).
