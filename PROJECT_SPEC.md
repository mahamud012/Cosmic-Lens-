# Cosmic Lens — Complete Project Specification & Autonomous Build Blueprint (v5.1)

**Canonical Project Name:** `Cosmic Lens` (Repository slug: `cosmic-lens`)  
**Target Challenge:** NASA Space Apps Challenge 2026 — *"Planet X and SPHEREx"*  
**Tagline:** *A Student-Friendly & Scientist-Ready Multi-Epoch Infrared Sky Explorer, 6-Detector Co-Add Comparator, and On-the-Fly 102-Band Spectral Discovery Platform for NASA's SPHEREx Mission.*  
**Purpose:** Canonical, zero-ambiguity execution blueprint for Antigravity. All architectural, scientific, educational UX, data-onboarding, citation, and UI decisions are locked for a complete end-to-end build.

---

## 1. Executive Summary & Core Product Philosophy

**Cosmic Lens** is a public-facing interactive web application and educational discovery platform built around real Level 2 spectral-image exposures from NASA's **SPHEREx** (Spectro-Photometer for the History of the Universe, Epoch of Reionization and Ices Explorer) mission. It is engineered specifically to bridge the gap between **students and space enthusiasts learning how astronomers explore the changing infrared sky** and **scientists vetting real multi-epoch astronomical data**.

### The Defining UX Philosophy: "One Truth, Three Depths"

Every screen in Cosmic Lens is powered by **one real scientific payload** from the backend, rendered dynamically across three user-selectable comprehension depths in the top context strip (`?depth=story|evidence|expert`):

| Depth Level | Target Audience | What It Shows | Example Rendering of the Same API Value |
| :--- | :--- | :--- | :--- |
| **1. Story** *(Default)* | Students, space enthusiasts, general public | Plain-English verdict headlines, interactive `<Term>` tooltips, guided 90-second space missions, visual check counters (`2 of 3 checks passed`), zero unexplained jargon | *"A known star on the move — shifted about 10.4 arcseconds per year across the sky."* |
| **2. Evidence** | Educators, amateur astronomers, judges | Exact measurements with uncertainties, error bars on light curves & spectra, $9 \times 9$ `FLAGS` bitmask stamps, explicit vetting rules | *"Proper motion: $10.37 \pm 0.04\text{ arcsec/yr}$ (PA $355.6^\circ$, SNR $42.1$, $3/3$ vetting checks passed)."* |
| **3. Expert** | Professional astronomers, developers | **Receipts (`[i]` provenance drawer)** showing exact equations, FITS extensions, `mapping.yaml` aliases, raw sortable photometry tables, `MJD-OBS`, and developer hot-reload tools | *"$\mu = 10.372 \pm 0.038\text{ arcsec/yr}$, derived from `IMAGE - ZODI` via `CRPIX1A/2A` cutout offset (`audit.pipeline_version = 5.1`)."* |

### Core End-to-End Workflow

$$\text{Targets Tab (5 Real Challenge Presets / Live IRSA Search / Local FITS)} \rightarrow \text{WCS Align, Zodi-Subtract \& Bitmask} \rightarrow \text{Explore Tab: Blink, Subtract } (E_b-R_{b/a}E_a), \text{ Add } (E_a+E_b) \text{ \& 6-Detector } (D_1\text{--}D_6) \text{ Co-Adds} \rightarrow \text{Click-Anywhere On-the-Fly 102-Band Spectrum \& Light Curve} \rightarrow \text{Plain-English Verdict Card + 9x9 Stamp Vetting + Expert Receipts} \rightarrow \text{Learn Tab (Guided Missions, Interactive Parallax SVG \& Planet X Explainer)}$$

### Primary Objectives

1. **Instant Pre-Cached Real Challenge Targets (Objective b):** Provide 1-click loading of real, unmodified NASA/IPAC IRSA SPHEREx Level 2 FITS cutouts cached locally (`backend/data_cache/real_fits/`) for the five mandatory official challenge benchmark targets: **Barnard's Star**, **Epsilon Indi B**, **WISE 0855**, **RW Aurigae**, and **R Draconis**.
2. **Live Coordinate Search, User-Selectable FOV & URL Embedding (Objective a):** Provide an interactive sky-position fetcher (`RA`, `Dec`, user-selectable `FOV` from $2'$ to $20'$, and data release selector) querying NASA/IPAC IRSA SIA2, plus full URL query-parameter state (`?ra=...&dec=...&fov=...&release=...&preset=...&depth=...&theme=...&embed=true`) so any view can be shared or embedded via `<iframe>`.
3. **Developer-First Dataset Extensibility (MUST):** Externalize all archive endpoints, SIA2 collections, and FITS extension/header aliases into `backend/ingest/releases.yaml` and `backend/ingest/mapping.yaml` with a hot-reload endpoint (`POST /api/datasets/reload`) so a developer can integrate new NASA SPHEREx data releases or custom FITS folders in under 60 seconds without modifying pipeline code.

---

## 2. Hard Scientific, Educational & Data Integrity Rules

1. **R1 — Real SPHEREx FITS Data Only:** No synthetic, mock, or hardcoded fake celestial objects may ever appear in any sky viewer, candidate list, spectrum, light curve, or report. When no FITS dataset is loaded, the app opens on the **Targets Tab (`NO DATA LOADED` state)** displaying the 5 official challenge target cards, the Live IRSA Coordinate Fetcher, and the Local FITS Dropzone (`Explore` tab is disabled with tooltip *"Load a target first"* until status is `READY`). *(Unit-test exception: tiny fixture FITS files may be generated strictly inside `pytest` `tmp_path` for unit tests named `test_*_synthetic_fixture_*`, never written to `data_cache/` or loadable by the UI).*
2. **R2 — Simplify Words, Never Facts (No Blended Heuristic Scores):** Every coordinate, surface brightness ($\text{MJy/sr}$), flux density ($\mu\text{Jy}$), wavelength ($\mu\text{m}$), proper-motion rate ($\text{arcsec/yr}$), and catalog match must come from loaded FITS arrays or live/cached queries to **Gaia DR3**, **WISE (AllWISE)**, **2MASS**, or **JPL Small-Body Identification (`sb_ident.api`)**. Do **not** invent arbitrary $0\text{--}100$ "interestingness" or "confidence" scores; display measured physical quantities and the 3 transparent vetting checks (`2 of 3 checks passed`).
3. **R3 — Verbatim Honest Status Chips at Every Depth:**
   - If an external catalog is unreachable or offline, display **`UNKNOWN (OFFLINE)`**.
   - If a release has zero exposures for a coordinate, display **`NO COVERAGE IN <release>`** with 1-click buttons to switch to the other releases.
   - If a faint target (such as *Epsilon Indi B*) has signal-to-noise below the detection threshold ($\text{SNR} < 5.0$), display the verbatim chip **`NOT DETECTED AT SNR >= THRESHOLD`** alongside a plain-English explanation and its measured $5\sigma$ upper limit ($\mu\text{Jy}$).
4. **R4 — Full Dataset & Literature Attribution:** Every dataset, archive URL, DOI, academic paper, and software library used in Cosmic Lens is served from `GET /api/datasets/registry`, reachable from the persistent footer **"Datasets & Citations"** modal on every screen and included in every exported report.
5. **R5 — Strict Scientific Language Guardrails:** Candidate cards and reports must never claim to have discovered *"Planet X"*, a *"new planet"*, or a *"new object"*. Every `UNMATCHED` catalog result must include the explicit clause: *"No match in the catalogs we checked. That does not mean it is new."*

---

## 3. Official Challenge Targets, Real SPHEREx Data Model & Pluggable Release Registry

### 3.1 The 5 Mandatory Challenge Benchmark Targets (`backend/ingest/targets.json`)

High-proper-motion stars and brown dwarfs shift by several arcminutes between J2000.0 and SPHEREx's 2025–2026 observation epochs (e.g., by 2026.5 Barnard's Star has moved $\sim 4.6'$ and WISE 0855 $\sim 3.6'$, which would place them outside a $5'$ J2000-centered cutout). `targets.json` stores the reference J2000 coordinates, proper motions, and 2026.5 propagated coordinates. During prefetch/fetch, `irsa_fetcher.py` uses `astropy.coordinates.SkyCoord.apply_space_motion` to propagate the target coordinate to each exposure's exact `MJD-OBS` (with an initial SIA2 search radius $\ge 8.0'$) before requesting the `ibe` cutout.

| Preset ID | Target Name | Physical Class | Reference J2000 (RA, Dec) | 2026.5 Propagated Cutout Center (RA, Dec) | Recommended FOV | Plain-English Science Banner (`Story` & `Explore` Header) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `barnards_star` | **Barnard's Star** | M4V red dwarf ($d = 1.83\text{ pc}$) | `269.452075, +04.693391` (`17h57m48.50s, +04d41m36.2s`) | `269.44618, +04.76961` | `5.0 arcmin` | *"Fastest-moving star in Earth's sky — watch it shift across the infrared field between visits while distant background stars stay fixed."* |
| `epsilon_indi_b` | **Epsilon Indi B (Ba/Bb)** | Binary T1/T6 brown dwarf ($d = 3.64\text{ pc}$) | `331.076458, -56.782639` (`22h04m18.35s, -56d46m57.5s`) | `331.12785, -56.80075` | `5.0 arcmin` | *"A pair of cool brown dwarfs orbiting Epsilon Indi — may be too faint for single survey exposures; Cosmic Lens reports what is actually measured, including a 5-sigma brightness upper limit."* |
| `wise_0855` | **WISE J085510.83-071442.5** | Coldest Y-dwarf brown dwarf ($d = 2.28\text{ pc}$) | `133.795129, -07.245147` (`08h55m10.831s, -07d14m42.53s`) | `133.73519, -07.24014` | `5.0 arcmin` | *"Coldest known brown dwarf (~250 K) outside our solar system — invisible in optical telescopes, glowing in SPHEREx's 3.8 to 5.0 micrometer thermal channels (D5/D6)."* |
| `rw_aurigae` | **RW Aurigae** | Classical T Tauri variable star | `076.956542, +30.401444` (`05h07m49.57s, +30d24m05.2s`) | `076.95658, +30.40129` | `4.0 arcmin` | *"Young star surrounded by a turbulent dusty disk — stays in the same place on the sky while its infrared brightness and dust emission change over time."* |
| `r_draconis` | **R Draconis** | Mira-type pulsating red giant ($P \approx 245.5\text{ d}$) | `248.163292, +66.755028` (`16h32m39.19s, +66d45m18.1s`) | `248.16301, +66.75479` | `4.0 arcmin` | *"Pulsating red giant star — expands and contracts over months, producing dramatic infrared brightness swings and shifting water-vapor absorption bands."* |

### 3.2 Real SPHEREx Level 2 Multi-Extension FITS (MEF) Structure

Real SPHEREx Level 2 spectral exposures are $2040 \times 2040$ pixel detector frames (descriptively $\sim 6.15\text{ arcsec/pixel}$, exact pixel scale and solid angle computed dynamically from each exposure's spatial WCS) across 6 detectors (`D1`–`D6`) spanning $0.75\text{--}5.00\,\mu\text{m}$ in 102 bands via Linear Variable Filters (LVFs):

* **Detector Array Wavelength Coverage & Plot Palette (`D1`–`D6`):**
  * `D1`: $0.75\text{--}1.09\,\mu\text{m}$ ($R \approx 41$) — Dark: `#0072B2` | Light: `#0072B2`
  * `D2`: $1.10\text{--}1.62\,\mu\text{m}$ ($R \approx 41$) — Dark: `#56B4E9` | Light: `#1E88C7`
  * `D3`: $1.63\text{--}2.41\,\mu\text{m}$ ($R \approx 41$) — Dark: `#009E73` | Light: `#00805F`
  * `D4`: $2.42\text{--}3.82\,\mu\text{m}$ ($R \approx 35$, covers $3.0\,\mu\text{m}$ $\text{H}_2\text{O}$ ice & $3.3\,\mu\text{m}$ organics) — Dark: `#E69F00` | Light: `#C77700`
  * `D5`: $3.83\text{--}4.41\,\mu\text{m}$ ($R \approx 110$, covers $4.27\,\mu\text{m}$ $\text{CO}_2$) — Dark: `#D55E00` | Light: `#C24A00`
  * `D6`: $4.42\text{--}5.00\,\mu\text{m}$ ($R \approx 130$, covers $4.67\,\mu\text{m}$ $\text{CO}$ & thermal IR) — Dark: `#CC79A7` | Light: `#A8507F`

* **Standard Level 2 MEF Extensions:**
  * `IMAGE`: Calibrated surface brightness in $\text{MJy/sr}$ (zodiacal light not subtracted), spatial WCS, observation time (`MJD-OBS`, `DATE-OBS`), detector ID (`DETECTOR`), and cutout offset keywords (`CRPIX1A`, `CRPIX2A`).
  * `FLAGS`: 32-bit per-pixel quality/contamination bitmap (rendered as `"FLAG BIT <n>"` — never invent flag bit names).
  * `VARIANCE`: Per-pixel variance in $(\text{MJy/sr})^2$.
  * `ZODI`: Modeled zodiacal foreground in $\text{MJy/sr}$ (must be subtracted from `IMAGE`).
  * `WCS-WAVE`: Lookup table mapping detector pixel coordinates $(x, y)$ to wavelength $\lambda$ ($\mu\text{m}$) and bandwidth $\Delta\lambda$ ($\mu\text{m}$).

### 3.3 Pluggable Release & Schema Registry (`releases.yaml` + `mapping.yaml`)

#### `backend/ingest/releases.yaml`
```yaml
default_release: "spherex_qr2"
preset_search_order:
  - "spherex_qr3"
  - "spherex_qr2"
  - "spherex_qr3_deep"
  - "spherex_qr2_deep"

sia2_service:
  endpoint: "https://irsa.ipac.caltech.edu/SIA"
  query_format: "COLLECTION={collection}&POS=circle+{ra_deg}+{dec_deg}+{radius_deg}"
  cutout_template: "?center={ra_deg},{dec_deg}&size={fov_deg}"

releases:
  spherex_qr3:
    label: "SPHEREx Quick Release 3 (Wide All-Sky)"
    tier: "wide"
    irsa_sia_collection: "spherex_qr3"
    ibe_root_url: "https://irsa.ipac.caltech.edu/ibe/data/spherex/qr3/"
    schema_profile: "spherex_l2_standard"
    docs_url: "https://caltech-ipac.github.io/spherex-archive-documentation/"
  spherex_qr2:
    label: "SPHEREx Quick Release 2 (Wide All-Sky, DOI: 10.26131/IRSA652)"
    tier: "wide"
    irsa_sia_collection: "spherex_qr2"
    ibe_root_url: "https://irsa.ipac.caltech.edu/ibe/data/spherex/qr2/"
    schema_profile: "spherex_l2_standard"
    docs_url: "https://caltech-ipac.github.io/spherex-archive-documentation/"
  spherex_qr3_deep:
    label: "SPHEREx Quick Release 3 (Deep Fields)"
    tier: "deep"
    irsa_sia_collection: "spherex_qr3_deep"
    ibe_root_url: "https://irsa.ipac.caltech.edu/ibe/data/spherex/qr3/"
    schema_profile: "spherex_l2_standard"
    docs_url: "https://caltech-ipac.github.io/spherex-archive-documentation/"
  spherex_qr2_deep:
    label: "SPHEREx Quick Release 2 (Deep Fields)"
    tier: "deep"
    irsa_sia_collection: "spherex_qr2_deep"
    ibe_root_url: "https://irsa.ipac.caltech.edu/ibe/data/spherex/qr2/"
    schema_profile: "spherex_l2_standard"
    docs_url: "https://caltech-ipac.github.io/spherex-archive-documentation/"
  custom_local_drop:
    label: "Custom Local FITS Folder (backend/data_cache/custom_fits/)"
    tier: "local"
    local_dir: "backend/data_cache/custom_fits"
    schema_profile: "spherex_l2_standard"
```

#### `backend/ingest/mapping.yaml`
```yaml
profiles:
  spherex_l2_standard:
    extensions:
      image: ["IMAGE", "SCI", "FLUX"]
      flags: ["FLAGS", "DQ", "MASK", "BITMASK"]
      variance: ["VARIANCE", "VAR", "ERR"]
      zodi: ["ZODI", "BACKGROUND", "SKY"]
      wcs_wave: ["WCS-WAVE", "WAVE-TAB", "WAVELENGTH"]
    headers:
      mjd_obs: ["MJD-OBS", "MJD_OBS", "OBSMJD", "MJD-AVG"]
      date_obs: ["DATE-OBS", "DATE_OBS", "UTDATE"]
      detector: ["DETECTOR", "DET_ID", "BAND", "ARRAY"]
      cutout_offset: ["CRPIX1A", "CRPIX2A"]
```

---

## 4. Streamlined Science Pipeline (`backend/`)

### Step 1: Data Fetching, Proper-Motion Cutout Centering & FITS Ingestion (`backend/ingest/`)
- **Proper-Motion Aware Cutout Fetching (`irsa_fetcher.py` & `prefetch_targets.py`):**
  - Query IRSA SIA2 (`https://irsa.ipac.caltech.edu/SIA?COLLECTION={col}&POS=circle+{ra}+{dec}+{radius_deg}`) around the target's epoch-propagated coordinate (search radius $\ge 8'$).
  - Search wide releases first (`spherex_qr3`, `spherex_qr2`), then deep (`spherex_qr3_deep`, `spherex_qr2_deep`). If a selected release returns 0 exposures, return state `"NO_COVERAGE"` with message `"NO COVERAGE IN <release>"` and list available alternative releases.
  - For each exposure, propagate the target position to `MJD-OBS` via `SkyCoord.apply_space_motion`, append `?center={ra_prop_deg},{dec_prop_deg}&size={fov_deg}` (plain decimal degrees, no `"d"` suffix) to `access_url`, and cache downloaded `.fits` files in `backend/data_cache/real_fits/{preset_id}/`.
- **Header-Driven FITS Adapter (`fits_adapter.py`):**
  - Resolves extensions and header aliases via `mapping.yaml` (recording which alias matched in an `audit` metadata dictionary for Expert Receipts).
  - Extracts `IMAGE`, `ZODI`, `VARIANCE`, `FLAGS`, spatial WCS, `MJD-OBS`, `DATE-OBS`, `DETECTOR` (`D1`–`D6`), and full-frame detector coordinates $x_{\text{orig}} = 1 + x_{\text{cut}} - \texttt{CRPIX1A}$, $y_{\text{orig}} = 1 + y_{\text{cut}} - \texttt{CRPIX2A}$.

### Step 2: Zodi Subtraction, WCS Alignment, 6-Detector Co-Adds & Wavelength-Matched Algebra (`backend/pipeline/preprocess.py`)
1. **Zodiacal Light Subtraction & Unit Conversion:**
   - Subtract zodiacal model: $I_{\text{clean}}(x, y) = \text{IMAGE}(x, y) - \text{ZODI}(x, y)$ ($\text{MJy/sr}$). *(If a custom uploaded FITS lacks `ZODI`, subtract a $3\sigma$-clipped median background and record `"ZODI_MISSING_USED_MEDIAN_BG"` in `audit`).*
   - Convert surface brightness to flux density per pixel ($\mu\text{Jy}$) using pixel solid angle $\Omega_{\text{pix}}$ (in steradians) computed dynamically from `astropy.wcs.utils.proj_plane_pixel_area(wcs)`:
     $$F_{\text{pix}}(\mu\text{Jy}) = I_{\text{clean}}(\text{MJy/sr}) \times \Omega_{\text{pix}}(\text{sr}) \times 10^{12}, \quad \sigma_{F,\text{pix}}(\mu\text{Jy}) = \sqrt{\text{VARIANCE}(x, y)} \times \Omega_{\text{pix}}(\text{sr}) \times 10^{12}$$
2. **WCS Reprojection & Display Layers:**
   - Reproject exposures onto a common North-up TAN WCS grid via `reproject.reproject_interp`.
   - **6-Detector Array SNR Co-Adds (`D1` through `D6`):** Separately inverse-variance co-add all exposures belonging to each detector (`D1`..`D6`) to improve SNR:
     $$F_{\text{coadd},D_i}(x, y) = \frac{\sum_{k \in D_i} w_k F_k}{\sum_{k \in D_i} w_k}, \quad w_k = \frac{1}{\sigma_{F,k}^2}$$
     Always label these co-adds **`"Detection image (not a spectral product)"`**.
   - **Wavelength-Matched Pair Discovery (`GET /api/exposures/pairs`) & Subtraction ($E_b - R_{b/a}\cdot E_a$):**
     - Evaluate all exposure pairs $(a, b)$ on the same detector array and compute fractional central wavelength difference $\Delta\lambda_{\text{frac}} = |\lambda_b - \lambda_a| / \bar{\lambda}$. Mark `matched = true` only when $\Delta\lambda_{\text{frac}} < 0.05$ ($5\%$).
     - The subtraction viewer only offers pairs with `matched == true`. If no pair meets $\Delta\lambda_{\text{frac}} < 0.05$, return `NO WAVELENGTH-MATCHED PAIR IN THIS DATA`.
     - For matched pairs, compute the median flux ratio $R_{b/a}$ of unflagged stationary sources detected in both frames, scale Exposure A by $R_{b/a}$, and compute $F_{\text{diff}} = F_{E_b} - R_{b/a} F_{E_a}$.
   - **Epoch Addition ($E_a + E_b$):** Inverse-variance co-addition of two user-selected exposures to boost faint sources and show two-epoch motion trails.

### Step 3: Fast Aperture Photometry & Click-Anywhere 102-Band Spectrum Extractor (`backend/pipeline/photometry.py`)
1. **Source Detection & Variance-Weighted Aperture Photometry:**
   - Detect local peaks with $\text{SNR} \ge 5.0$ on unmasked pixels.
   - Refine sub-pixel centroids $(x_0, y_0)$ via flux-weighted first moments in a $5 \times 5$ window and convert to ICRS $(\text{RA}, \text{Dec})$ via spatial WCS.
   - Measure circular aperture flux ($r_{\text{ap}} = 1.5\text{ px}$) with local background annulus subtraction ($r_{\text{in}} = 3.0\text{ px}, r_{\text{out}} = 5.0\text{ px}$) and propagated `VARIANCE` uncertainty $\sigma_f$.
   - **First-Class Non-Detection Outcome (`kind = "NON_DETECTION"`):** If a target preset's expected coordinate has peak $\text{SNR} < 5.0$, create a candidate record with `kind = "NON_DETECTION"`, status chip `"NOT DETECTED AT SNR >= THRESHOLD"`, forced-aperture flux $f_{\text{forced}} \pm \sigma_f$, peak `snr`, and $5\sigma$ upper limit `upper_5sigma_ujy` $= 5.0 \times \sigma_f$.
2. **On-the-Fly 102-Band Spectral Extractor (`extract_spectrum_at_coord(ra, dec)`):**
   - When a user clicks **any source or pixel** on the sky map, project $(\text{RA}, \text{Dec})$ (or a moving track's epoch coordinates) into each loaded exposure $k$, extract forced aperture flux $f_k \pm \sigma_{f,k}$, and look up pixel wavelength $\lambda_k \in [0.75, 5.00]\,\mu\text{m}$ from `WCS-WAVE` (via `WCS(header, fobj=hdul, key='W')` wrapped in a `try/except` fallback that interpolates the `WCS-WAVE` BinaryTableHDU directly at $(x_{\text{orig}}, y_{\text{orig}})$).

### Step 4: Mover & Variable Linking, Catalog Cross-Match & Stamp Vetting (`linker.py`, `crossmatch.py`, `vetting.py`)
1. **Mover & Variable Classification (`linker.py`):**
   - **Stationary Sources ($\Delta\theta \le 2.5''$ across epochs):** Compute multi-epoch mean flux, fractional variability `frac` $= (F_{\max} - F_{\min}) / \bar{F}$, and variability reduced $\chi^2_\nu$. Flag sources with $\chi^2_\nu \ge 5.0$ as `kind = "VARIABLE"` (e.g., *RW Aurigae*, *R Draconis*).
   - **Moving Tracks ($\Delta\theta > 2.5''$ across $N \ge 2$ epochs):** Link shifting detections along a consistent position angle, compute total displacement `total_arcsec` ($\Delta\theta$), linear proper-motion rate `rate_arcsec_per_yr` ($\mu$), position angle `pa_deg`, and motion significance $\Delta\theta / \sigma_{\text{pos}}$, classifying as `kind = "MOVER"` (recovering *Barnard's Star* and *WISE 0855*).
2. **Multi-Mission Catalog Overlays & Deep Links (`crossmatch.py`):**
   - Query and cache (in `backend/data_cache/catalog_cache.sqlite`) cone searches against **Gaia DR3** (`I/355/gaiadr3`), **WISE AllWISE** (`II/328/allwise`), **2MASS** (`II/246/out`), and **JPL Small-Body Identification** (`https://ssd-api.jpl.nasa.gov/sb_ident.api`).
   - Label each catalog check `KNOWN` (with `designation` and `separation_arcsec`), `UNMATCHED`, or `UNKNOWN (OFFLINE)`.
   - Provide 1-click external handoff links to **CDS SIMBAD**, **NASA/IPAC IRSA Finder Chart**, and **JPL Small-Body Identification**.
3. **3-Check Vetting & $9 \times 9$ Native Pixel Stamps (`vetting.py`):**
   - Extract real $9 \times 9$ native pixel cutouts (`IMAGE - ZODI` and `FLAGS` bitmap) centered on the candidate at each epoch.
   - Evaluate 3 transparent checks (`PASS`, `CAUTION`, `FAIL`, `UNKNOWN`):
     1. **`pixel_flags` (*"Any bad pixels at the target?"*):** Inspect `FLAGS` bitmap in the $5 \times 5$ core (`PASS` if all zero; `CAUTION` if non-zero bit present, displaying exact `"FLAG BIT <n>"`).
     2. **`snr_consistency` (*"Is the signal there in more than one look?"*):** Check whether signal is present across multiple exposures (`PASS` if detected at $\text{SNR} \ge 5$ in $\ge 2$ epochs; `CAUTION` if single-epoch spike).
     3. **`neighbor_crowding` (*"Is a brighter neighbor close by?"*):** Check Gaia/2MASS/WISE catalog for brighter stationary neighbors within $12''$ (`PASS` if uncrowded; `CAUTION` if brighter neighbor within $12''$).

---

## 5. Complete Dataset & Archive Reference Registry (`backend/ingest/dataset_registry.json`)

Every dataset used in Cosmic Lens must be listed in `DATASETS.md`, `backend/ingest/dataset_registry.json`, and the UI's **"Datasets & Citations"** modal with direct clickable URLs:

| Dataset ID | Official Dataset / Archive Name | Hosting Agency / Center | Direct Archive & Documentation URLs | Access Protocol in Cosmic Lens | Physical Units & Coverage | Official Citation / Acknowledgment |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `SPHEREX_L2_QR3` | **NASA SPHEREx Level 2 Spectral Images — Quick Release 3 (`spherex_qr3` & `spherex_qr3_deep`)** | NASA / JPL / Caltech IPAC (IRSA) | SIA2: `https://irsa.ipac.caltech.edu/SIA?COLLECTION=spherex_qr3`<br>IBE: `https://irsa.ipac.caltech.edu/ibe/data/spherex/qr3/`<br>Docs: `https://caltech-ipac.github.io/spherex-archive-documentation/` | IRSA SIA2 + `ibe` cutout (`?center=RA,Dec&size=FOV`) | Surface brightness in $\text{MJy/sr}$, $0.75\text{--}5.00\,\mu\text{m}$ (102 LVF bands, 6 detectors) | NASA/IPAC Infrared Science Archive (IRSA), Caltech/JPL. |
| `SPHEREX_L2_QR2` | **NASA SPHEREx Level 2 Spectral Images — Quick Release 2 (`spherex_qr2` & `spherex_qr2_deep`)** | NASA / JPL / Caltech IPAC (IRSA) | DOI: `10.26131/IRSA652`<br>SIA2: `https://irsa.ipac.caltech.edu/SIA?COLLECTION=spherex_qr2`<br>IBE: `https://irsa.ipac.caltech.edu/ibe/data/spherex/qr2/` | IRSA SIA2 + `ibe` cutout | Surface brightness in $\text{MJy/sr}$, $0.75\text{--}5.00\,\mu\text{m}$ | SPHEREx Quick Release 2, NASA/IPAC IRSA (`doi:10.26131/IRSA652`). |
| `ESA_GAIA_DR3` | **ESA Gaia Data Release 3 (Gaia DR3)** | European Space Agency (ESA) / CDS VizieR | Archive: `https://gea.esac.esa.int/archive/`<br>VizieR: `https://vizier.cds.unistra.fr/viz-bin/VizieR-3?-source=I/355/gaiadr3` | `astroquery.vizier` (`I/355/gaiadr3`) | ICRS $(\alpha, \delta)$, $\mu_{\alpha^*}, \mu_\delta$ ($\text{mas/yr}$), $\varpi$ ($\text{mas}$), $G$ mag | Gaia Collaboration, Vallenari et al. (2023), *A&A*, 674, A1. |
| `NASA_WISE_ALLWISE` | **NASA WISE All-Sky Source Catalog (AllWISE)** | NASA / JPL / Caltech IPAC / CDS VizieR | VizieR: `https://vizier.cds.unistra.fr/viz-bin/VizieR-3?-source=II/328/allwise`<br>IRSA: `https://irsa.ipac.caltech.edu/Missions/wise.html` | `astroquery.vizier` (`II/328/allwise`) | Mid-IR $W1 (3.4\,\mu\text{m}), W2 (4.6\,\mu\text{m}), W3 (12\,\mu\text{m}), W4 (22\,\mu\text{m})$ | Wright et al. (2010), *AJ*, 140, 1868; Cutri et al. (2013). |
| `UMASS_IPAC_2MASS` | **Two Micron All Sky Survey (2MASS Point Source Catalog)** | UMass / IPAC Caltech / NASA / NSF | VizieR: `https://vizier.cds.unistra.fr/viz-bin/VizieR-3?-source=II/246/out`<br>IRSA: `https://irsa.ipac.caltech.edu/Missions/2mass.html` | `astroquery.vizier` (`II/246/out`) | Near-IR $J (1.25\,\mu\text{m}), H (1.65\,\mu\text{m}), K_s (2.16\,\mu\text{m})$ magnitudes | Skrutskie et al. (2006), *AJ*, 131, 1163. |
| `JPL_SSD_SBIDENT` | **NASA/JPL Solar System Dynamics — Small-Body Identification API** | NASA Jet Propulsion Laboratory (Caltech) | Docs: `https://ssd-api.jpl.nasa.gov/doc/sb_ident.html`<br>Endpoint: `https://ssd-api.jpl.nasa.gov/sb_ident.api` | REST HTTPS JSON API (`httpx`) keyed by `MJD-OBS` & FOV | Apparent $(\alpha, \delta)$, angular rates, $V$ mag | Giorgini et al. (1996); JPL Solar System Dynamics Group. |
| `CDS_ALADIN_HIPS` | **CDS Aladin Lite v3 & HiPS Multi-Survey Sky Atlas** | Centre de Donnees astronomiques de Strasbourg (CDS) | Docs: `https://aladin.cds.unistra.fr/AladinLite/doc/`<br>CDN: `https://aladin.cds.unistra.fr/AladinLite/api/v3/latest/aladin.js` | Embedded interactive WebGL sky atlas (`CDS/P/2MASS/color`, `CDS/P/allWISE/color`) | Multi-resolution HEALPix HiPS image tiles | Boch & Fernique (2014), *ASPC*, 485, 277. |

---

## 6. Complete Academic, Mission, Target & Software Bibliography (`REFERENCES.md`)

1. **SPHEREx Quick Release 2 Dataset:** NASA/IPAC Infrared Science Archive (2025–2026), *"SPHEREx Quick Release 2"*, DOI: `10.26131/IRSA652`.
2. **SPHEREx Quick Release 1 Dataset (Historical):** NASA/IPAC Infrared Science Archive (2025), *"SPHEREx Quick Release 1"*, DOI: `10.26131/IRSA629`.
3. **SPHEREx Archive Documentation & Tutorials:** Caltech/IPAC IRSA (2025–2026), `https://caltech-ipac.github.io/spherex-archive-documentation/` and `https://caltech-ipac.github.io/irsa-tutorials/`.
4. **SPHEREx Mission & Instrument Overview:** Crill, B. P., Werner, M., Akeson, R., et al. (2020), *"SPHEREx: NASA's Near-Infrared Spectrophotometric All-Sky Survey"*, Proc. SPIE 11443, 114430I (`https://doi.org/10.1117/12.2567224`).
5. **SPHEREx Science Case:** Dore, O., Bock, J., Ashby, M., et al. (2014), *"Cosmology with the SPHEREx All-Sky Spectral Survey"*, arXiv:1412.4872 (`https://arxiv.org/abs/1412.4872`).
6. **Interstellar & Circumstellar Ices:** Boogert, A. C. A., Gerakines, P. A., & Whittet, D. C. B. (2015), *"Observations of the Icy Universe"*, ARA&A, 53, 541–581 (`https://doi.org/10.1146/annurev-astro-082214-122348`).
7. **WISE J085510.83-071442.5 Discovery:** Luhman, K. L. (2014), *"Discovery of a ~250 K Brown Dwarf at 2 pc from the Sun"*, ApJL, 786, L18 (`https://doi.org/10.1088/2041-8205/786/2/L18`).
8. **Epsilon Indi Ba/Bb Brown Dwarf Binary:** Scholz, R.-D., et al. (2003), *"$\varepsilon$ Indi B: A new benchmark T dwarf"*, A&A, 398, L29–L33 (`https://doi.org/10.1051/0004-6361:20021847`).
9. **Gaia Data Release 3:** Gaia Collaboration, Vallenari, A., et al. (2023), *"Gaia Data Release 3: Summary of the content and survey properties"*, A&A, 674, A1 (`https://doi.org/10.1051/0004-6361/202243940`).
10. **RW Aurigae Variability:** Rodriguez, J. E., et al. (2018), *"Multiple Dimming Events of RW Aurigae"*, ApJ, 859, 150 (`https://doi.org/10.3847/1538-4357/aac08f`).
11. **Astropy, Photutils, Reproject & Astroquery:** Astropy Collaboration et al. (2022), ApJ, 935, 167; Bradley et al. (2024), Zenodo; Robitaille et al. (2020), ascl:2011.023; Ginsburg et al. (2019), AJ, 157, 98.

---

## 7. Locked API Contracts & Student-Friendly / Scientist-Ready Frontend Specification

### 7.1 FastAPI Endpoints (`backend/main.py`)
Enable CORS for `["http://localhost:3000", "http://127.0.0.1:3000", "*"]`.

1. `GET /api/status`
   - Returns:
     ```json
     {
       "state": "NO_DATA_LOADED",
       "source_kind": "CACHED_IRSA",
       "active_target": null,
       "active_release": "spherex_qr2",
       "exposure_count": 0,
       "mjd_span": [],
       "date_span": [],
       "detectors_present": [],
       "fov_arcmin": 5.0,
       "available_releases": [],
       "cached_presets": [
         {"preset_id": "barnards_star", "cached_on_disk": true, "file_count": 6}
       ]
     }
     ```
   - `state` is `"NO_DATA_LOADED"`, `"NO_COVERAGE"`, or `"READY"`.
   - `source_kind` is `"CACHED_IRSA"`, `"IRSA_QUERY"`, or `"USER_FITS"` (when `USER_FITS`, the context strip displays `YOUR OWN FITS FILE - not an official archive product`).
2. `GET /api/datasets/registry`
   - Returns `releases.yaml`, `mapping.yaml`, `targets.json`, and `dataset_registry.json`.
3. `POST /api/datasets/reload`
   - Hot-reloads `releases.yaml`, `mapping.yaml`, and scans `backend/data_cache/real_fits/` and `backend/data_cache/custom_fits/`.
4. `POST /api/data/load-preset`
   - Body: `{"preset_id": "barnards_star", "release": "auto", "fov_arcmin": 5.0}`.
   - Loads cached real FITS cutouts from `backend/data_cache/real_fits/{preset_id}/` immediately if present; otherwise queries IRSA SIA2 live and caches them.
5. `POST /api/data/fetch`
   - Body: `{"ra_deg": 133.73519, "dec_deg": -7.24014, "fov_arcmin": 5.0, "release": "spherex_qr2"}`.
   - Queries IRSA SIA2 and fetches `ibe` cutouts (`?center={ra_deg},{dec_deg}&size={fov_deg}`).
6. `POST /api/data/upload`
   - Multipart upload accepting `.fits` / `.fits.fz` files plus optional `mapping.yaml` override. Sets `source_kind = "USER_FITS"`.
7. `GET /api/exposures?view_mode=single_epoch&epoch_a=0&epoch_b=1&detector=ALL`
   - Returns WCS-aligned 2D arrays (`flux_ujy`, `flags`, `wcs_bounds`, `mjd_obs`, `date_obs`, `detector`, `central_lambda_um`) for `"single_epoch"`, `"epoch_subtract"`, `"epoch_add"`, or `"detector_coadd"` (`ALL` or `D1`..`D6`, labeled `"Detection image (not a spectral product)"`).
8. `GET /api/exposures/pairs?detector=ALL`
   - Returns all exposure pairs with `{exposure_a, exposure_b, detector, mjd_a, mjd_b, central_lambda_a_um, central_lambda_b_um, delta_lambda_frac, matched: bool}`. The frontend Subtract mode only offers pairs where `matched == true`.
9. `POST /api/pipeline/run` & `GET /api/pipeline/progress`
   - `GET /api/pipeline/progress` returns an ordered `stages[]` list with plain-English labels (`[{"id": "fetch", "label": "Fetching SPHEREx images", "state": "done"}, {"id": "zodi", "label": "Subtracting zodiacal dust glow", "state": "done"}, {"id": "wcs", "label": "Aligning images to the sky grid", "state": "running"}, {"id": "phot", "label": "Measuring source brightness", "state": "pending"}, {"id": "link", "label": "Linking movers and variable stars", "state": "pending"}, {"id": "cat", "label": "Checking Gaia, WISE, 2MASS & JPL catalogs", "state": "pending"}, {"id": "stamps", "label": "Cutting out 9x9 verification stamps", "state": "pending"}]`).
10. `GET /api/spectrum/extract?ra_deg=...&dec_deg=...&track_id=...`
    - Extracts the on-the-fly 102-band LVF spectrum at `(ra_deg, dec_deg)` across all loaded exposures, returning `points[]` (`wavelength_um`, `bandwidth_um`, `flux_ujy`, `flux_err_ujy`, `detector`, `mjd_obs`, `flags`) plus an `audit` provenance dictionary.
11. `GET /api/candidates` & `GET /api/candidate/{track_id}`
    - Every candidate object follows this exact schema (fields not applicable to `kind` are `null`, never `0`):
      ```json
      {
        "track_id": "CAND-001",
        "kind": "MOVER",
        "positions": [
          {"epoch": 0, "mjd": 60800.1, "date_obs": "2025-05-05", "ra_deg": 269.4461, "dec_deg": 4.7695}
        ],
        "motion": {
          "total_arcsec": 5.18,
          "rate_arcsec_per_yr": 10.37,
          "rate_err_arcsec_per_yr": 0.04,
          "pa_deg": 355.6,
          "significance": 38.2
        },
        "variability": null,
        "nondetection": null,
        "crossmatch": [
          {"catalog": "Gaia DR3", "status": "KNOWN", "designation": "Gaia DR3 4472832130942575872 (Barnard's Star)", "separation_arcsec": 0.42}
        ],
        "checks": [
          {"id": "pixel_flags", "status": "PASS", "detail": "0 bad-pixel flags in 5x5 core across all epochs"},
          {"id": "snr_consistency", "status": "PASS", "detail": "Detected at SNR >= 5.0 in 4 of 4 exposures"},
          {"id": "neighbor_crowding", "status": "PASS", "detail": "No brighter stationary catalog star within 12.0 arcsec"}
        ],
        "stamps": [],
        "light_curve": [],
        "deep_links": {
          "simbad_url": "https://simbad.cds.unistra.fr/simbad/sim-coo?Coord=269.4461+4.7695&Radius=2&Radius.unit=arcmin",
          "irsa_finderchart_url": "https://irsa.ipac.caltech.edu/applications/finderchart/?__action=table.search&ra=269.4461&dec=4.7695&subsetsize=5.0",
          "jpl_sbident_url": "https://ssd.jpl.nasa.gov/tools/sb_ident.html"
        },
        "audit": {
          "release": "spherex_qr2",
          "exposure_ids": ["exp_001", "exp_002", "exp_003", "exp_004"],
          "fits_extensions_used": ["IMAGE", "ZODI", "VARIANCE", "FLAGS", "WCS-WAVE"],
          "header_keys_used": {"mjd_obs": "MJD-OBS", "detector": "DETECTOR", "cutout_offset": ["CRPIX1A", "CRPIX2A"]},
          "formula": "F_pix (uJy) = (IMAGE - ZODI) * Omega_pix (sr) * 1e12",
          "pipeline_version": "5.1.0",
          "parameters": {
            "snr_threshold": 5.0,
            "motion_threshold_arcsec": 2.5,
            "variability_chi2_threshold": 5.0,
            "aperture_px": 1.5,
            "background_annulus_px": [3.0, 5.0],
            "neighbor_radius_arcsec": 12.0,
            "stamp_px": 9
          }
        }
      }
      ```
12. `GET /api/report/{track_id}`
    - Returns downloadable Markdown and Light-theme print-ready HTML reports including full provenance and dataset citations.

---

### 7.2 Frontend Information Architecture & Visual Design (`frontend/`)

#### 1. Four-Zone Layout Architecture
Never crowd controls into a single top bar. Structure the application into 4 clean zones:
- **Zone 1 — Header (`TopControlBar.tsx`, ~64 px height):**
  - Left: `Cosmic Lens` wordmark + telescope icon.
  - Center: **3 Top-Level Tabs:** `Targets` | `Explore` (disabled with tooltip *"Load a target first"* until status is `READY`) | `Learn`. (Moves to a bottom navigation bar on mobile `< 768 px`).
  - Right: `ThemeToggle` button (sun/moon icon, keyboard shortcut `t`) + `Help (?)` drawer trigger.
- **Zone 2 — Context Strip (`ContextStrip.tsx`, slim bar directly beneath Header):**
  - Left: Live **Data-Status Badge** (`NO DATA LOADED` | `NO COVERAGE IN <release>` | `REAL SPHEREx DATA · <release> · <N> exposures` | `YOUR OWN FITS FILE`) + **Active Target Chip** (dropdown menu allowing quick switching across the 5 presets, *"Search coordinates..."*, or *"Use my own file..."*).
  - Right: **"How much detail?" Segmented Depth Switch:** **`Story` · `Evidence` · `Expert`** (synced with `?depth=story|evidence|expert`).
- **Zone 3 — Active Tab Workspace (`Targets`, `Explore`, or `Learn`).**
- **Zone 4 — Persistent Footer (`Footer.tsx`):**
  - Links for **Datasets & Citations Modal** (`DatasetsCitationsModal.tsx`), **Searchable Glossary**, **Keyboard Shortcuts**, and badge *"Built for NASA Space Apps 2026 — Planet X and SPHEREx"*.

#### 2. Dual Theme System: "Night Sky" (Dark) & "Field Notebook" (Light) with Dark "Night Window"
Define CSS variables in `app/globals.css` with an inline `<head>` script to prevent theme flash on load:

| Token | Dark Theme ("Night Sky") | Light Theme ("Field Notebook") |
| :--- | :--- | :--- |
| `--bg` | `#0A1020` | `#FAF7F2` (Warm Paper) |
| `--panel` | `#121A2E` | `#FFFFFF` |
| `--panel-2` | `#192341` | `#F3EEE6` |
| `--text` | `#E8ECF5` | `#1D2440` (Ink Navy) |
| `--muted` | `#A3ADC6` | `#5C6485` |
| `--border` | `#2A3558` | `#E6DFD2` |
| `--accent` | `#56B4E9` | `#2B59C3` |
| `--status-good` | `#009E73` | `#00704F` |
| `--status-caution` | `#E69F00` | `#8A5A00` |
| `--status-problem` | `#D55E00` | `#B83E00` |
| `--status-unknown` | `#8B93A7` | `#5C6485` |

- **The "Night Window" Rule for Astronomical Images:** Even when the user selects the warm-paper Light theme (`#FAF7F2`), the sky canvas (`BlinkViewer.tsx`) and the $9 \times 9$ pixel stamps (`StampVettingPanel.tsx`) always sit inside a rounded dark container (`#0A1020`, `20px` border-radius) so infrared astronomical stretches (`asinh`) read with accurate contrast.
- **Never Color Alone:** Every check status and catalog overlay uses a distinct **Icon/Shape + Text Label + Color**.

#### 3. Tab 1: `Targets` — The Mission Launchpad (`EmptyDataState.tsx`)
- **Hero Banner:** Two clear sentences for students & judges: *"SPHEREx is a NASA infrared space telescope that maps the entire sky in 102 infrared colors repeatedly. Cosmic Lens lets you compare visits over time to see what moved or changed."*
- **5 Official Challenge Target Cards (Populated from `targets.json`):**
  - Displays target name, physical class, and the **Plain-English Science Banner** from Section 3.1.
  - Displays a prominent green **`CACHED READY — Load Instant`** button when `cached_on_disk == true` (or **`FETCH FROM IRSA`** if uncached, showing the 7-stage plain-English progress checklist from `GET /api/pipeline/progress`).
  - At `Evidence` depth: reveals Reference J2000 vs. 2026.5 propagated cutout center, proper motion, and recommended FOV.
  - At `Expert` depth: reveals the exact SIA2 query URL and `targets.json` metadata.
- **"Search Any Sky Position" Card:**
  - `RA` (degrees or `hh:mm:ss`) and `Dec` (degrees or `dd:mm:ss`) inputs with live parsed coordinate preview.
  - **FOV Selector Pills:** `2'` | `5'` | `10'` | `20'` (showing note *"Bigger area, bigger download"* on `10'` and `20'`).
  - **Release Dropdown** (populated from `releases.yaml`) + **"Fetch from IRSA"** button.
- **"Use Your Own FITS File" Card:**
  - Drag-and-drop zone for `.fits` / `.fits.fz` + optional `mapping.yaml`.
- **Developer Tools Accordion (`Expert` depth only):**
  - **"Hot-Reload Datasets"** button (`POST /api/datasets/reload`) and read-only viewer for `releases.yaml`, `mapping.yaml`, and `custom_fits/`.

#### 4. Tab 2: `Explore` — The Interactive Sky Viewer & Candidate Drawer
- **Desktop Layout ($\ge 1200\text{ px}$):** Left/Center Interactive Sky Canvas (`BlinkViewer.tsx`) + Right Collapsible Candidate Drawer (`~440 px` width).
- **Collapsible Target Context Banner:** Shows the active target's plain-English science banner above the canvas.
- **Clean Canvas Toolbar (3 Primary Controls + View Popover):**
  1. **View Mode Segmented Switch:**
     - `Watch it change` (`single_epoch` Blink mode — play/pause at safe $\le 2\text{ fps}$, autoplay off by default, frame slider with date and wavelength labels).
     - `What changed?` (`epoch_subtract` $E_b - R_{b/a}E_a$ — uses `GET /api/exposures/pairs` to allow only wavelength-matched pairs with $\Delta\lambda/\bar{\lambda} < 5\%$; if none exist, shows **`NO WAVELENGTH-MATCHED PAIR IN THIS DATA`**).
     - `Combine two looks` (`epoch_add` $E_a + E_b$ co-addition).
     - `By camera section (D1–D6)` (`detector_coadd` — shows chips for `All`, `D1`..`D6` with wavelength ranges on hover and mandatory caption **`"Detection image (not a spectral product)"`**).
  2. **Layers Popover (`LayersPopover.tsx`):**
     - Toggleable overlays drawn by **both shape and color**: `Gaia DR3` (circles `#56B4E9` + proper-motion arrows), `WISE AllWISE` (diamonds `#E69F00`), `2MASS` (crosses `#009E73`), `JPL Small Bodies` (squares `#CC79A7`), `Bad-Pixel Map (FLAGS)` (hatched pixel overlay), and **Split View with CDS Aladin Lite v3** (`AladinOverlay.tsx`, loaded lazily when toggled).
  3. **Share Popover (`SharePopover.tsx`):**
     - Copies the synchronized URL (`?ra=...&dec=...&fov=...&depth=...`) or the `<iframe>` embed snippet (`&embed=true`).
- **Click-Anywhere On-the-Fly 102-Band Spectrum:**
  - Clicking any point on the sky canvas places a high-visibility cyan crosshair (`#56B4E9`) and calls `GET /api/spectrum/extract`, opening the extracted spectrum immediately in the drawer. Supports keyboard arrow keys + `Enter`.

#### 5. The Candidate Drawer (`MoverTable.tsx`, `CandidateCard.tsx`, `OnTheFlySpectrum.tsx`, `StampVettingPanel.tsx`)
- **Candidate Filter Bar:** `All` | `Movers` | `Variables` | `Not detected`. (If a field has 0 candidates, displays *"No movers or variables found in this field. That is a valid result."*).
- **Plain-Language Verdict Card (`CandidateCard.tsx`):**
  - Renders deterministic templates from `frontend/content/verdicts.en.json` using live API values:
    - `MOVER` + `KNOWN`: **"A known object that moved"** — *"It shifted {total_arcsec} arcseconds between {n_epochs} looks, about {rate} arcseconds per year. Matches {designation}."*
    - `MOVER` + `UNMATCHED`: **"Something moved"** — *"It shifted {total_arcsec} arcseconds between {n_epochs} looks, about {rate} arcseconds per year. No match in the catalogs we checked. That does not mean it is new."*
    - `VARIABLE`: **"A star that changes brightness"** — *"Its brightness changed by about {frac}% across {n_epochs} looks, while it stayed in the same place."*
    - `NON_DETECTION`: **"Too faint to see in this data"** + chip **`NOT DETECTED AT SNR >= THRESHOLD`** — *"We measured the spot where it should be. The signal was below our detection limit, so it cannot be brighter than {upper_5sigma_ujy} uJy and still be hidden."*
  - Shows visual check summary (`2 of 3 checks passed`) and a **"Go deeper"** expander.
  - At `Expert` depth: every metric displays an **`[i]` Receipt button** opening `ReceiptDrawer.tsx` with the exact formula, inputs, FITS extensions, `mapping.yaml` aliases, and pipeline parameters from the candidate's `audit` block.
- **Drawer Tab 1 — `Light & Color` (`OnTheFlySpectrum.tsx`):**
  - **102-Band Infrared Spectrum:** Plots wavelength ($0.75\text{--}5.00\,\mu\text{m}$) vs. flux ($\mu\text{Jy}$), colored by detector `D1`–`D6` with direct detector labels, shaded diagnostic zones for **Water Ice ($3.0\,\mu\text{m}$)**, **Carbon Dioxide ($4.27\,\mu\text{m}$)**, and **Carbon Monoxide ($4.67\,\mu\text{m}$)**, error bars at `Evidence`/`Expert` depth, a **"View as table"** toggle, and the mandatory caption: *"Each dot was measured at a slightly different time, so an object that changes can look jagged."*
  - **Multi-Epoch Light Curve:** Plots flux ($\mu\text{Jy}$) vs. observation date (`MJD-OBS` added at `Expert` depth).
- **Drawer Tab 2 — `Pictures & Checks` (`StampVettingPanel.tsx`):**
  - Renders the $9 \times 9$ native pixel stamps across epochs (`IMAGE - ZODI` inside the dark Night Window, plus the `FLAGS` bitmap row at `Evidence`/`Expert` depth showing exact `"FLAG BIT <n>"`).
  - Displays the 3 Vetting Check cards (`pixel_flags`, `snr_consistency`, `neighbor_crowding`) with icon + status word (`PASS`, `CAUTION`, `FAIL`, `UNKNOWN`) + plain-English explanation.
- **Drawer Tab 3 — `Learn More & Report` (`HandoffPanel.tsx` & `ReportModal.tsx`):**
  - Displays per-catalog cross-match status (`Gaia DR3`, `WISE AllWISE`, `2MASS`, `JPL Small-Body`).
  - 3 External Archive Handoff Buttons: **CDS SIMBAD** · **NASA/IPAC IRSA Finder Chart** · **JPL Small-Body Tool**.
  - **Report Export:** Opens `ReportModal.tsx` (rendered in clean Light theme) with **"Print / Save as PDF"** and **"Download Markdown"**.

#### 6. Tab 3: `Learn` — Guided Missions, Interactive Parallax & Planet X (`LearnTab.tsx`)
1. **Three 90-Second Guided Space Missions (`MissionRunner.tsx` + `content/missions.en.json`):**
   - **Mission 1 — *"Catch a star on the move"* (`barnards_star`):** Guides the student to load Barnard's Star, switch to *"What changed?"*, click the moving dipole, and read its sky drift speed, ending with a check-yourself question (*"Why do background stars stay fixed while Barnard's Star moves?"*).
   - **Mission 2 — *"Find a star that flickers"* (`r_draconis`):** Guides the user through R Draconis's pulsating infrared light curve and water-vapor spectrum bands.
   - **Mission 3 — *"Be honest about faint things"* (`epsilon_indi_b`):** Guides the user to inspect Epsilon Indi B and understand why a $5\sigma$ upper limit / non-detection is a real, valuable scientific measurement.
2. **Interactive SVG Parallax Explainer (`ParallaxExplainer.tsx`):**
   - *"Why do closer objects seem to wobble?"* — Interactive SVG with an **Earth Orbit Slider** (Month 1 to Month 12) and **Object Distance Slider** showing how Earth's orbital motion creates apparent parallax shift against distant background stars (`Story` shows plain words; `Expert` shows $\theta_{\text{arcsec}} = 206265 / D_{\text{AU}}$).
3. **Mandatory *"What about Planet X?"* Card:**
   - Static, prominent educational card stating:
     > *"Some astronomers have proposed that an undiscovered planet may orbit far beyond Neptune, often called Planet X or Planet Nine. It has not been found. SPHEREx images the whole sky again and again, so things that move or change between visits stand out. Cosmic Lens does not claim to find Planet X. The five targets here are real benchmark test cases showing how the tool recovers motion and brightness changes in NASA infrared data."*
4. **Searchable 3-Depth Glossary (`Glossary.tsx` + `content/explain.en.json`):**
   - Powers both inline `<Term id="...">` tooltips across the app and the searchable Glossary view, translating technical terms (`SNR`, `MJy/sr`, `uJy`, `ZODI`, `FLAGS`, `WCS`, `LVF`, `D1-D6`, `Co-add`) across `Story`, `Evidence`, and `Expert` depths.

---

## 8. Repository Structure

```text
cosmic-lens/
├── README.md
├── PROJECT_SPEC.md
├── REFERENCES.md
├── DATASETS.md
├── .gitignore
├── .env.example
├── start_dev.ps1
├── start_dev.sh
├── backend/
│   ├── requirements.txt
│   ├── main.py
│   ├── models.py
│   ├── ingest/
│   │   ├── releases.yaml
│   │   ├── mapping.yaml
│   │   ├── targets.json
│   │   ├── dataset_registry.json
│   │   ├── fits_adapter.py
│   │   ├── irsa_fetcher.py
│   │   └── prefetch_targets.py
│   ├── pipeline/
│   │   ├── preprocess.py
│   │   ├── photometry.py
│   │   ├── linker.py
│   │   ├── crossmatch.py
│   │   ├── vetting.py
│   │   └── report.py
│   ├── data_cache/
│   │   ├── real_fits/
│   │   ├── custom_fits/
│   │   └── catalog_cache.sqlite
│   └── tests/
│       ├── test_m1_ingest.py
│       ├── test_m2_photometry.py
│       └── test_m3_movers.py
└── frontend/
    ├── package.json
    ├── tsconfig.json
    ├── vitest.config.ts
    ├── tailwind.config.ts
    ├── content/
    │   ├── explain.en.json
    │   ├── verdicts.en.json
    │   └── missions.en.json
    ├── app/
    │   ├── layout.tsx
    │   ├── page.tsx
    │   └── globals.css
    ├── components/
    │   ├── TopControlBar.tsx
    │   ├── ContextStrip.tsx
    │   ├── Footer.tsx
    │   ├── DepthProvider.tsx
    │   ├── Term.tsx
    │   ├── EmptyDataState.tsx
    │   ├── BlinkViewer.tsx
    │   ├── LayersPopover.tsx
    │   ├── SharePopover.tsx
    │   ├── AladinOverlay.tsx
    │   ├── MoverTable.tsx
    │   ├── CandidateCard.tsx
    │   ├── OnTheFlySpectrum.tsx
    │   ├── StampVettingPanel.tsx
    │   ├── ReceiptDrawer.tsx
    │   ├── LearnTab.tsx
    │   ├── MissionRunner.tsx
    │   ├── ParallaxExplainer.tsx
    │   ├── Glossary.tsx
    │   ├── DatasetsCitationsModal.tsx
    │   └── ReportModal.tsx
    ├── __tests__/
    │   └── smoke.test.tsx
    └── lib/
        ├── api.ts
        └── urlState.ts
```

---

## 9. Milestones & Verification Suite

### M1 — Pluggable Release Registry, Proper-Motion Cutout Fetcher & FITS Adapter
- **Deliverables:** `releases.yaml`, `mapping.yaml`, `targets.json`, `dataset_registry.json`, `fits_adapter.py`, `irsa_fetcher.py`, `prefetch_targets.py`.
- **Verification (`pytest backend/tests/test_m1_ingest.py`):**
  1. Verify Barnard's Star 2026.5 propagated cutout center differs from J2000 by $4.4'\text{--}4.8'$ without network calls, and verify cutout URLs use `?center={ra},{dec}&size={fov}` without a `"d"` suffix.
  2. Verify `releases.yaml` and `mapping.yaml` load cleanly, `POST /api/datasets/reload` detects custom FITS files, and `fits_adapter.py` populates the `audit` dictionary with matched header/extension aliases.

### M2 — Zodi Subtraction, 6-Detector Co-Adds, Wavelength-Matched Pairs & On-the-Fly Spectra
- **Deliverables:** `preprocess.py`, `photometry.py`.
- **Verification (`pytest backend/tests/test_m2_photometry.py`):**
  1. Verify `IMAGE - ZODI` subtraction, WCS solid-angle $\text{MJy/sr} \rightarrow \mu\text{Jy}$ conversion, `D1`–`D6` detector co-adds (labeled `"Detection image (not a spectral product)"`), and `GET /api/exposures/pairs` wavelength matching ($\Delta\lambda/\bar{\lambda} < 0.05$).
  2. Verify circular aperture photometry, `"NOT DETECTED AT SNR >= THRESHOLD"` $5\sigma$ upper-limit output, and `extract_spectrum_at_coord(ra, dec)` 102-band `WCS-WAVE` lookup.

### M3 — Mover & Variable Linking, Catalog Cross-Match, 3-Check Stamp Vetting & FastAPI Server
- **Deliverables:** `linker.py`, `crossmatch.py`, `vetting.py`, `report.py`, `main.py`.
- **Verification (`pytest backend/tests/test_m3_movers.py`):**
  1. Verify mover linking ($\Delta\theta > 2.5''$) and variable classification ($\chi^2_\nu \ge 5.0$) populate the candidate schema and `audit` Receipt block.
  2. Verify $9 \times 9$ native pixel stamps, `pixel_flags` (`"FLAG BIT <n>"`), `snr_consistency`, and `neighbor_crowding` checks, and all 12 FastAPI endpoints.

### M4 — Frontend Core: 3-Depth Architecture, Dual Themes, Targets Launchpad & Sky Viewer
- **Deliverables:** `DepthProvider.tsx`, `explain.en.json`, `verdicts.en.json`, `TopControlBar.tsx`, `ContextStrip.tsx`, `EmptyDataState.tsx`, `BlinkViewer.tsx`, `LayersPopover.tsx`, `SharePopover.tsx`, `AladinOverlay.tsx`.
- **Verification:**
  1. Verify `Story` · `Evidence` · `Expert` depth switching and Dark ("Night Sky") / Light ("Field Notebook" with dark Night Window canvas) theme toggling work without page flash.
  2. Verify `BlinkViewer.tsx` supports all 4 view modes, blocks unmatched subtraction pairs, and triggers click-anywhere 102-band spectrum extraction.

### M5 — Candidate Drawer, Receipts, Learn Tab (Missions + Parallax SVG) & Final Verification
- **Deliverables:** `MoverTable.tsx`, `CandidateCard.tsx`, `OnTheFlySpectrum.tsx`, `StampVettingPanel.tsx`, `ReceiptDrawer.tsx`, `LearnTab.tsx`, `MissionRunner.tsx`, `ParallaxExplainer.tsx`, `Glossary.tsx`, `DatasetsCitationsModal.tsx`, `ReportModal.tsx`, `smoke.test.tsx`, `README.md`, `DATASETS.md`, `REFERENCES.md`.
- **Verification (`npx vitest run && npm run build`):**
  1. Verify Vitest smoke tests pass: (a) `NO_DATA_LOADED` renders the Targets Launchpad and disables `Explore`; (b) Verdict cards contain zero forbidden claims (`"Planet X"`, `"new planet"`, `"discovery"`) and include the honest `UNMATCHED` and `NOT DETECTED AT SNR >= THRESHOLD` chips; (c) URL state round-trips cleanly; (d) `Story`, `Evidence`, and `Expert` depths render numbers from the same API payload.
  2. Verify `npm run build` succeeds with zero TypeScript or Next.js errors.

---

## 10. Autonomous Execution Protocol & 90-Second Judge Demo Script

### 10.1 Autonomous Build Sequence for Antigravity
Execute **M1 through M5** in order:
1. Scaffold `backend/` (`fastapi`, `uvicorn`, `pydantic`, `numpy`, `scipy`, `astropy`, `reproject`, `photutils`, `astroquery`, `pyyaml`, `httpx`, `pytest`) and `frontend/` (Next.js 14 App Router, TypeScript, Tailwind CSS, `recharts`, `lucide-react`, `vitest`).
2. Build and test **M1**, **M2**, and **M3** in `backend/`; run `pytest backend/tests/ -q` and ensure all tests pass.
3. Run `python -m backend.ingest.prefetch_targets` (if network is available) to cache real SPHEREx cutouts for the 5 benchmark targets into `backend/data_cache/real_fits/`.
4. Build and test **M4** and **M5** in `frontend/`; run `npx vitest run` and `npm run build`.
5. Generate `README.md`, `DATASETS.md`, `REFERENCES.md`, and startup scripts (`start_dev.ps1` and `start_dev.sh`).

### 10.2 90-Second Judge Demo Script (Outcome-Aware)
1. **[0–15 s] Mission Launchpad & "One Truth, Three Depths":** Open on the **Targets** tab in warm-paper Light mode. Point out the 5 official NASA challenge targets with green **`CACHED READY`** badges and the **Story · Evidence · Expert** depth switch in the context strip.
2. **[15–35 s] Catching a Moving Star (`Barnard's Star`):** Click **Barnard's Star**. Watch it open in the dark **Night Window** sky canvas. Switch from *Watch it change* (Blink) to *What changed?* ($E_b - R_{b/a}E_a$ subtraction) and read the Story verdict card: *"A known object that moved — shifted about 10.4 arcseconds per year."*
3. **[35–55 s] Click-Anywhere 102-Band Spectrum & Variable Star (`R Draconis`):** Click directly on a source in the sky canvas to extract its **on-the-fly 102-band SPHEREx spectrum** colored by detectors `D1`–`D6` with shaded water-ice ($3.0\,\mu\text{m}$) and $\text{CO}_2$ ($4.27\,\mu\text{m}$) zones. Switch to **R Draconis** to show its pulsating multi-epoch light curve.
4. **[55–70 s] Scientific Honesty on Faint Targets (`Epsilon Indi B`):** Load **Epsilon Indi B** to show how Cosmic Lens handles faint targets honestly—displaying the verbatim **`NOT DETECTED AT SNR >= THRESHOLD`** chip and measured $5\sigma$ brightness upper limit rather than inventing a fake detection.
5. **[70–90 s] Expert Receipts & Student Learn Tab:** Switch the depth bar to **Expert** and click **`[i]`** on any flux or motion number to open its **Receipt** (formula, FITS extension, `CRPIX1A/2A` cutout offset, and `mapping.yaml` alias). Finish on the **Learn** tab showing the interactive **Parallax SVG Explainer** and the **"What about Planet X?"** card.