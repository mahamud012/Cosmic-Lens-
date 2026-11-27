# Cosmic Lens

### A moving picture of the infrared sky — SPHEREx multi-epoch discovery, with every number traceable to a FITS pixel

**2026 NASA Space Apps Challenge** · *"The Next Frontier" — Planet X and SPHEREx*

Cosmic Lens turns NASA/IPAC **SPHEREx Level 2 spectral images** into something a student can explore in 90 seconds and a scientist can audit line by line. Pick a field, watch the sky change between visits, click any star, and get its infrared spectrum, its brightness history, its catalog matches and the exact arithmetic behind each value.

It is inspired by NASA's **WiseView** blink workflow (the tool Backyard Worlds volunteers use to hunt for moving brown dwarfs) and adapted to SPHEREx's very different data: 102 wavelength channels from 0.75 to 5.0 µm that are *not* a conventional filter image.

> **One Truth, Three Depths.** The backend computes each value once. The interface shows it at three depths: **Story** (plain words), **Evidence** (numbers, units, checks) and **Expert** (formulas, FITS extensions, header keys, `MJD-OBS`). Switching depth never changes a measurement. It only changes how much of the working you see.

---

## Why this is hard: the SPHEREx Linear-Variable-Filter trap

SPHEREx observes through **Linear Variable Filters**. The wavelength seen by a pixel depends on *where it sits on the detector*, and each exposure samples a different slice of the spectrum. Two consequences trip up naive tools:

- **Subtracting two exposures is only valid when they sample the same wavelength.** Otherwise a red star simply looks "different" because you compared 1.4 µm to 2.0 µm.
- **A "co-add" of all bands is a detection image, not a spectrum.**

Cosmic Lens is built around those two facts.

## What we actually built

```mermaid
flowchart LR
  A[IRSA SIA2 + ibe cutouts<br/>or your own .fits] --> B[ingest/<br/>header-driven FITS adapter]
  B --> C[preprocess.py<br/>IMAGE − ZODI → µJy]
  C --> D[North-up TAN WCS<br/>reproject]
  D --> E[photometry.py<br/>detect · aperture · WCS-WAVE spectrum]
  E --> F[linker.py<br/>MOVER · VARIABLE · NON_DETECTION]
  F --> G[vetting.py + crossmatch.py<br/>9×9 stamps · 5 catalogs]
  G --> H[FastAPI /api/*]
  H --> I[Next.js UI<br/>Story · Evidence · Expert]
```

| Stage | Module | What it does |
| :-- | :-- | :-- |
| **Ingest** | `backend/ingest/` | Release registry (`releases.yaml`), header/extension mapping (`mapping.yaml`), IRSA SIA2 query with proper-motion propagation of the target to the 2026.5 epoch, `ibe` cutouts, local `.fits` / `.fits.fz` drop-in. Nothing is hard-coded to one release. |
| **Calibrate** | `pipeline/preprocess.py` | `F (µJy) = (IMAGE − ZODI) × Ω_pix × 10¹²`, with `Ω_pix` taken from each exposure's own WCS. Saturated star cores are inpainted so bright stars don't render as black holes. |
| **Align** | `pipeline/preprocess.py` | Every exposure is reprojected onto one **North-up TAN WCS** grid (`reproject`), so pixel `(x, y)` ↔ `(RA, Dec)` is the same everywhere in the app. |
| **Match wavelengths** | `pipeline/preprocess.py` | `discover_wavelength_matched_pairs` only offers epoch subtraction when **Δλ/λ < 5 %**, sorted by largest time baseline. If no pair qualifies the UI says `NO WAVELENGTH-MATCHED PAIR IN THIS DATA` instead of drawing a misleading difference. |
| **Spectroscopy** | `pipeline/photometry.py` | Reads the `WCS-WAVE` table at any clicked `(RA, Dec)`, runs forced aperture photometry (r = 1.5 px, background annulus 3–5 px) in every exposure and assembles the spectrum sorted by wavelength. The spectrum fills in as more exposures are loaded (up to the 102 channels). |
| **Link & classify** | `pipeline/linker.py` | `MOVER` (displacement > 2.5″, ≥ 5 d baseline, ≤ 15″/yr), `VARIABLE` (χ²ν ≥ 5 and ≥ 15 % amplitude, same detector band only) and `NON_DETECTION` as a first-class result, not an error. |
| **Vet** | `pipeline/vetting.py` | 9×9 native-pixel stamps with `FLAGS` bits shown as `FLAG BIT <n>` (we never invent flag names) and three checks: `pixel_flags`, `snr_consistency`, `neighbor_crowding`. |
| **Cross-match** | `pipeline/crossmatch.py` | Gaia DR3, WISE AllWISE, 2MASS, JPL Small-Body and **CSA NEOSSat via the CADC Argus TAP service**. Unreachable services report `UNKNOWN (OFFLINE)`. They are never silently treated as "no match". |
| **Report** | `pipeline/report.py` | One-click Markdown / print-ready HTML verification report carrying the full citation list and the mandatory SPHEREx acknowledgment. |

### Details that matter in the interface

- **Click anywhere, hit the star.** The sky canvas uses a single pair of inverse converters (`clientToGridPixel` / `gridPixelToCanvas`) for drawing, hover and click, plus an exact TAN projection. Clicking within 3 px of a source peak with SNR ≥ 4 (flux > median + 4·MAD) snaps the cyan crosshair to the **flux-weighted sub-pixel centroid**. Clicking empty sky samples exactly where you clicked.
- **`[i]` calculation receipts.** Every headline number opens a drawer with the formula, the FITS extensions used (`IMAGE`, `ZODI`, `VARIANCE`, `FLAGS`, `WCS-WAVE`), the header keys, pipeline version and parameters.
- **Honest states are verbatim.** `NOT DETECTED AT SNR >= THRESHOLD`, `UNKNOWN (OFFLINE)`, `NO COVERAGE IN <release>`. A field with no movers reads *"No movers or variables found in this field. That is a valid result."*
- **Real data only.** There are no mock or hard-coded candidate arrays anywhere in `backend/` or `frontend/`. Synthetic FITS exist only inside `pytest` temp directories.
- **Learn tab.** Three guided 90-second missions, an interactive parallax explainer, a searchable 3-depth glossary and a *"What about Planet X?"* card that says plainly what a 102-band survey can and cannot tell us.

---

## Verified benchmark results

Measured by running the real pipeline on the cutouts cached in `backend/data_cache/real_fits/`. Catalog queries were live. Reproduce with the commands under [Verification](#verification).

| Preset | Exposures · date span | Wavelength-matched pairs (longest baseline) | `CAND-001` | Headline measurement | Cross-match |
| :-- | :-- | :-- | :-- | :-- | :-- |
| **`barnards_star`** | 7 · 2025-08-15 → 2026-09-22 | 7 of 7 (**366.2 d**, D3) | `MOVER` | **8.97 ± 0.43 ″/yr**, PA 339.2°, 9.16″ total displacement, 21.0σ | Gaia DR3 4472832130942575872 (Barnard's Star); AllWISE J175746.84+044624.0; CSA NEOSSat obs 2019299192236 |
| **`r_draconis`** | 7 · 2026-05-16 → 2026-07-06 | 3 of 3 (27.5 d, D6) | `VARIABLE` | **104.3 %** brightness change, χ²ν = 278.5 (D6, 2 epochs) | Gaia DR3 1644156690546214784 (R Draconis) |
| **`rw_aurigae`** | 7 · 2026-09-02 → 2026-09-10 | 3 of 6 (7.8 d, D1) | `VARIABLE` | **20.6 %** brightness change, χ²ν = 12.0 (D1, 4 epochs) | Gaia DR3 3446032980512128512 (RW Aurigae); AllWISE; 2MASS |
| **`epsilon_indi_b`** | 7 · 2026-09-22 → 2026-09-28 | 5 of 11 (6.1 d, D3) | `NON_DETECTION` | `NOT DETECTED AT SNR >= THRESHOLD`; forced flux 131.4 ± 15.5 µJy; 5σ limiting depth 77.4 µJy | Gaia DR3 / AllWISE / 2MASS entry for Epsilon Indi B |
| **`wise_0855`** | 8 · 2025-05-05 → 2026-05-14 | 2 of 4 (185.8 d, D2) | `NON_DETECTION` | `NOT DETECTED AT SNR >= THRESHOLD`; forced flux 11.6 ± 15.4 µJy; 5σ limiting depth 77.0 µJy | AllWISE J085510.83-071442.5 (the target itself) |

**Also supported:**

- **Search Any Sky Position.** Enter `RA, Dec` (decimal or sexagesimal) and the backend queries IRSA live (`POST /api/data/fetch`). The URL becomes `?ra=…&dec=…`, and opening a shared link re-runs the fetch. Named presets use `?preset=…`.
- **Bring your own `.fits`.** Drop Level 2 files on the Targets tab (`POST /api/data/upload`). The header mapping is overridable with YAML, and results are labelled `YOUR OWN FITS FILE - not an official archive product`.

### Read these numbers honestly

- **Barnard's Star.** The accepted proper motion is ~10.4 ″/yr. Our 8.97 ± 0.43 ″/yr is lower. We measure it from 6.15″ pixels on a partly saturated core, so centroiding is the limiting factor. We report what we measured. The value also shifts a little as the cached exposure set changes.
- **`NON_DETECTION` depth.** `5σ limiting depth` is 5 × the forced-aperture noise, i.e. the faintest flux we could have detected. It is not a bound on the target's flux. For `epsilon_indi_b` the inverse-variance-weighted forced flux is ≈ 8.5σ, but no single exposure reaches SNR ≥ 5 at the target, so our rule keeps it as `NON_DETECTION`. Treat that verdict as *"not securely detected in individual exposures"* and open the `[i]` receipt for the per-exposure fluxes.
- **Offline catalogs.** In the run above, JPL Small-Body and several CSA NEOSSat queries returned `UNKNOWN (OFFLINE)`. The UI shows that state and does not read it as "no match".
- **Sparse spectra.** A cutout set of 4–8 exposures gives 4–8 spectral points, not 102. Coverage grows with the number of exposures loaded.
- **SPHEREx DR1.** DR1 is registered as a first-class release (`spherex_dr1`, placed right after QR3 in the search order) with its DOIs. The cached benchmark cutouts above come from QR2/QR3 files.
- **Planet X.** We do not claim to find one. The pipeline finds, and honestly vets, anything that moves or changes. No match in the catalogs we checked does not mean it is new.

---

## Datasets, archives and citations

All are registered in [`backend/ingest/dataset_registry.json`](backend/ingest/dataset_registry.json), served by `GET /api/datasets/registry` and shown in the in-app **Datasets & Citations** modal (`?`). Full tables: [`DATASETS.md`](DATASETS.md) · [`REFERENCES.md`](REFERENCES.md).

| Dataset / archive | Identifier |
| :-- | :-- |
| **SPHEREx Data Release 1 — Spectral Images** (0.75–5.0 µm, uniformly calibrated with QR3) | DOI [10.26131/IRSA678](https://doi.org/10.26131/IRSA678) |
| **SPHEREx DR1 Spectral All-Sky Cube** (102 nominal spectral channels) | DOI [10.26131/IRSA679](https://doi.org/10.26131/IRSA679) |
| **SPHEREx Quick Release 2** | DOI [10.26131/IRSA652](https://doi.org/10.26131/IRSA652) |
| **SPHEREx Quick Release 3** (wide + deep) | NASA/IPAC IRSA (no DOI in registry) |
| **ESA Gaia DR3** | [10.1051/0004-6361/202243940](https://doi.org/10.1051/0004-6361/202243940) |
| **WISE AllWISE** | [10.1088/0004-6256/140/6/1868](https://doi.org/10.1088/0004-6256/140/6/1868) |
| **2MASS Point Source Catalog** | [10.1086/498708](https://doi.org/10.1086/498708) |
| **JPL Small-Body Identification API** (`sb_ident`) | [ssd-api.jpl.nasa.gov](https://ssd-api.jpl.nasa.gov/doc/sb_ident.html) |
| **CSA NEOSSat via CADC** (Argus TAP, `collection='NEOSSAT'`) | [cadc-ccda.hia-iha.nrc-cnrc.gc.ca](https://www.cadc-ccda.hia-iha.nrc-cnrc.gc.ca/en/search/?collection=NEOSSAT) |
| **NASA WiseView** (hand-off link, WISE W1/W2 multi-epoch) | [byw.tools/wiseview](http://byw.tools/wiseview) |
| **CDS Aladin Lite / HiPS** (optional split sky view) | [aladin.cds.unistra.fr](https://aladin.cds.unistra.fr/AladinLite/doc/) |

**Mandatory SPHEREx acknowledgment** (also shown in the app and appended to every exported report):

> This publication makes use of data products from the Spectro-Photometer for the History of the Universe, Epoch of Reionization and Ices Explorer (SPHEREx), which is a joint project of the Jet Propulsion Laboratory and the California Institute of Technology, and is funded by the National Aeronautics and Space Administration.

---

## Quick start (from a fresh clone)

**Requirements:** Python 3.10+ (NumPy 2.x), Node.js 18.17+ (Next.js 14), Git and an internet connection (IRSA and catalog queries).

```bash
git clone <this-repo-url>
cd CosmicLens
```

Use **two terminals**, both opened in the repository root. The commands call the virtual-environment interpreter by path, so there is nothing to activate and no PowerShell execution-policy issue.

### Windows (PowerShell or CMD)

**Terminal 1 — backend (port 8000)**

```powershell
python -m venv backend\.venv
backend\.venv\Scripts\python.exe -m pip install -r backend\requirements.txt
backend\.venv\Scripts\python.exe -m uvicorn backend.main:app --port 8000
```

**Terminal 2 — frontend (port 3000)**

```powershell
cd frontend
npm install
npm run dev
```

### macOS / Linux / Git Bash

**Terminal 1 — backend (port 8000)**

```bash
python3 -m venv backend/.venv
backend/.venv/bin/python -m pip install -r backend/requirements.txt
backend/.venv/bin/python -m uvicorn backend.main:app --port 8000
```

*(Git Bash on Windows: use `python` and `backend/.venv/Scripts/python.exe` in place of `python3` and `backend/.venv/bin/python`.)*

**Terminal 2 — frontend (port 3000)**

```bash
cd frontend
npm install
npm run dev
```

Open **http://localhost:3000**, choose a preset on the **Targets** tab and the app moves to **Explore**. The frontend talks to `http://localhost:8000` by default (override with `NEXT_PUBLIC_API_URL`).

**Data on first run.** Loading a preset uses the cutouts cached in `backend/data_cache/real_fits/<preset_id>/` if present, otherwise it downloads real cutouts from IRSA automatically. To pre-download all five presets (run from the repo root, backend environment):

```powershell
backend\.venv\Scripts\python.exe -m backend.ingest.prefetch_targets
```
```bash
backend/.venv/bin/python -m backend.ingest.prefetch_targets
```

### Verification

```powershell
# Backend science + endpoint tests (from repo root)
backend\.venv\Scripts\python.exe -m pytest backend/tests -q --disable-warnings

# Frontend smoke tests, type-check and production build
cd frontend
npx vitest run
npx tsc --noEmit
npm run build
```
```bash
backend/.venv/bin/python -m pytest backend/tests -q --disable-warnings

cd frontend
npx vitest run
npx tsc --noEmit
npm run build
```

At the time of writing: `pytest` → **7 passed**, `vitest` → **4 passed**, `next build` and `tsc --noEmit` → no errors.

---

## API at a glance

`GET /api/status` · `GET /api/datasets/registry` · `POST /api/datasets/reload` · `POST /api/data/load-preset` · `POST /api/data/fetch` · `POST /api/data/upload` · `GET /api/exposures` · `GET /api/exposures/pairs` · `POST /api/pipeline/run` · `GET /api/pipeline/progress` · `GET /api/spectrum/extract` · `GET /api/candidates` · `GET /api/candidate/{track_id}` · `GET /api/report/{track_id}`

## Repository map

```
backend/
  main.py                FastAPI app and endpoints
  models.py              Pydantic v2 schemas (Candidate, Receipt/audit, ExposurePair…)
  ingest/                releases.yaml · mapping.yaml · targets.json · dataset_registry.json
                         fits_adapter.py · irsa_fetcher.py · prefetch_targets.py
  pipeline/              preprocess · photometry · linker · vetting · crossmatch · report · params
  tests/                 pytest suite (synthetic FITS only inside tmp_path)
frontend/
  app/                   Next.js 14 App Router (page.tsx, globals.css with theme variables)
  components/            BlinkViewer · OnTheFlySpectrum · StampVettingPanel · ReceiptDrawer
                         MoverTable · LearnTab · MissionRunner · ParallaxExplainer · Glossary …
  content/               missions · explain (3-depth glossary) · verdicts
  lib/                   api.ts (typed client) · urlState.ts (shareable URLs)
```

## Documentation

[`PROJECT_SPEC.md`](PROJECT_SPEC.md) (full specification) · [`DATASETS.md`](DATASETS.md) · [`REFERENCES.md`](REFERENCES.md)

*Dark theme "Night Sky" and light theme "Field Notebook"; astronomical images always sit in a dark "Night Window" so stars stay readable in both.*
