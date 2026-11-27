# Cosmic Lens — Permanent Workspace Rules

- **Source of Truth:** Always follow `@[cosmic_lens_complete_project_specification.md](cosmic_lens_complete_project_specification.md)` (v5.1) without inventing features or changing pipeline thresholds.
- **Rule R1 (Real Data Only):** Never generate synthetic, mock, or hardcoded candidate arrays in `backend/` or `frontend/`. Synthetic FITS fixtures are permitted only inside `pytest` `tmp_path` named `test_*_synthetic_fixture_*`.
- **Rule R3 & R4 (Honest States):** Never invent `FLAGS` bit names; display `FLAG BIT <n>`. Preserve verbatim status chips: `NOT DETECTED AT SNR >= THRESHOLD`, `UNKNOWN (OFFLINE)`, and `NO COVERAGE IN <release>`.
- **Code Discipline:** Use strict TypeScript (zero `any`) in `frontend/`, read colors from CSS variables in `globals.css`, and verify every milestone with `pytest` or `npm run build` before finishing a turn.