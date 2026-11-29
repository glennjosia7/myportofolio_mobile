# V2.2 Report — Automatic Technology Brand Icons

**Project:** `myportofolio_mobile` (V2.2 Automatic Technology Brand Icons)
**Base Baseline:** `main` (`29b33b8`, merging V2+V2.1 `abd920a`)
**Protected Assignment 9 Commit:** [`0470022d71919f9dc7c64836ae3deae2d7695701`](https://github.com/glennjosia7/myportofolio_mobile/commit/0470022d71919f9dc7c64836ae3deae2d7695701)
**Authoritative Django Backend:** [`myportofolio`](https://github.com/glennjosia7/myportofolio) (`410287ed49cdc5950062e3ca55545d9f36c57ff3`, read-only / untouched)
**Suggested Feature Branch:** `feat/automatic-tech-icons`

---

## 1. Scope & Academic Decision

Following Individual Assignment 9 requirements (Level 4 allows optional PATCH/DELETE **or** meaningful automated tests, and the app already ships comprehensive automated test coverage), Full CRUD (`PATCH`, `PUT`, `DELETE`, Edit/Delete UI) and Django schema/endpoint changes were explicitly deferred out of scope. V2.2 focuses strictly on client-side presentation enhancement: automatically resolving `Project.techStack` into recognizable, offline MIT-licensed technology brand marks across Project surfaces without modifying persisted strings, API payloads, Certification screens, or Lucide navigation chrome.

---

## 2. Previous Display vs V2.2 Enhancement

- **Before (V2.1):** Project List cards rendered `techStack` as plain teal text; Project Details & Project Success Dialog rendered generic `AppIcons.code` (`<>`) chips via `parseTechTags()`; Add Project offered a plain `Tech Stack` field without live visual confirmation.
- **After (V2.2):** Deterministic client-side lookup pairs recognizable vector brand marks with readable text labels across **Project List** (`compact` chips + `+N` overflow badge), **Project Details** (full stack in `detail` density), **Add Project** (`Detected technologies` live preview), and **Project Success Dialog** (server-returned `technologies` chips).

---

## 3. Source & Contract Audit

- Confirmed Django `main/models.py` and `main/serializers.py` define `tech_stack = CharField(max_length=255)` untouched from `410287e`.
- Confirmed `lib/models/project.dart` maps `techStack` cleanly with `json_serializable`.
- Reused `parseTechTags()` in `lib/utils/formatters.dart` (`[,;•|\n]+`) as the single delimiter parser and removed the empty-parts fallback so delimiter-only inputs (e.g. `", ;"`) return `[]`.

---

## 4. Selected Icon Renderer & Provider

- **SVG Renderer:** `flutter_svg: ^2.5.1` (MIT, Dart `^3.12.0`, Flutter `>=3.44.0`, verified offline `SvgPicture.asset` + `errorBuilder` fallback on both Flutter Web CanvasKit and Android Impeller). `pubspec.lock` stayed synchronized without upgrading unrelated packages.
- **Vector Source:** [`devicons/devicon`](https://github.com/devicons/devicon) release **`v2.18.0`**, pinned to commit SHA **`32fe1d3b3f36ad11f90ab94f7db59738139c2bf6`** (MIT License). Community-maintained Devicon SVGs were selected for recognizable color marks (`python-original.svg`, `javascript-original.svg`, `java-original.svg`, `flutter-original.svg`, etc.) alongside dark-surface monochrome adaptations.

---

## 5. Curated Technology Catalog & Dark-Surface Treatment

- **44 local SVG assets** + **45 canonical catalog definitions** in `lib/utils/technology_registry.dart` (`Django REST Framework` shares `django.svg` in the presentation layer to avoid bundling bloated 28–52 KB artwork):
  - **Tier A (19 SVG files + DRF):** `Python`, `JavaScript`, `TypeScript`, `Rust`, `Java`, `Go`, `C`, `C++`, `C#`, `Dart`, `Flutter`, `Django`, `Django REST Framework`, `React`, `Node.js`, `HTML5`, `CSS3`, `Docker`, `Git`, `GitHub`.
  - **Tier B + `.NET` (25 SVG files):** `Next.js`, `Vue.js`, `Angular`, `Svelte`, `Tailwind CSS`, `Bootstrap`, `Flask`, `FastAPI`, `Express`, `Spring Boot`, `PHP`, `Laravel`, `Ruby`, `Kotlin`, `Swift`, `PostgreSQL`, `MySQL`, `SQLite`, `MongoDB`, `Redis`, `Linux`, `Bash`, `Kubernetes`, `GitHub Actions`, `.NET`.
- **Dark-surface readability:** Dark monochrome or low-contrast assets use lightened `darkSurfaceColor` tints (`Rust`, `GitHub`, `Next.js`, `Flask`, `Express`, `Linux` -> `#F6F8FB`; `Django`/`DRF` -> `#44B78B`; `MySQL` -> `#4BA3D6`; `Bootstrap` -> `#8C68FF`; `.NET` -> `#A78BFA` at `5.53:1–5.94:1`), and `Bash` uses a subtle neutral `#EAF1F8` micro-backing (`lightBacking: true`). Upstream files containing `<filter>` (`bootstrap-original.svg`) or excessive size (`linux-original.svg` 194 KB) were explicitly avoided.

---

## 6. Asset Provenance, Trademark & Security Hygiene

- Full Devicon MIT text, community-vector disclaimer (not claiming official vendor ownership or endorsement), nominative trademark notices (PSF Python, Rust Foundation, Oracle America Java, Google Flutter/Dart), and per-file provenance table are recorded in [`assets/tech_icons/LICENSES.md`](../../../assets/tech_icons/LICENSES.md).
- Every bundled SVG has a valid `viewBox="0 0 128 128"` and was verified free of `<script>`, inline `on*` handlers, `<filter>`, `<style>`, `<foreignObject>`, `<image>`, `<use>`, `<!DOCTYPE>`/`<!ENTITY>`, `javascript:`, `data:`, and external HTTP links. No user input can resolve arbitrary asset paths (`kTechnologyCatalog` allowlist only).

---

## 7. Alias Resolution, Version Preservation & False-Positive Prevention

- Normalization collapses whitespace and lowercases strictly for exact lookup against 85 collision-free aliases (`python`/`py` -> `Python`, `js`/`ecmascript`/`es6` -> `JavaScript`, `ts` -> `TypeScript`, `golang` -> `Go`, `cpp` -> `C++`, `csharp` -> `C#`, `django drf`/`drf` -> `Django REST Framework`, `gh actions` -> `GitHub Actions`, `k8s` -> `Kubernetes`, `html 5` -> `HTML5`, `css 3` -> `CSS3`, `sqlite 3` -> `SQLite`, `.net`/`dotnet` -> `.NET`).
- Explicit strict guards prevent substring/sibling confusion (`Java` != `JavaScript` != `TypeScript`; `C` != `C++` != `C#`; `React Native`, `Cargo`, `GoKart`, `Algorithms`, `CI/CD`, `Python Script Helper` remain unknown).
- Unambiguous numeric version suffixes (`Python 3`, `python3`, `Python 3.12`, `Java 21`, `Rust 1.85`, `Flutter 3`, `Node.js 22`, `.NET 8`) keep visible versions while resolving the base mark.
- Presentation deduplication collapses alias duplicates (`Python, python, PY` -> `['Python']`) while preserving distinct versions (`Python 2.7, Python 3.12`) and never altering persisted `Project.tech_stack`.

---

## 8. Unknown Technology Fallback

- Unmatched tags preserve the exact user-entered label with neutral `AppIcons.code` (`<>`) in `AppColors.accent`.
- Missing/invalid asset bundles are safely caught by `SvgPicture.asset(..., errorBuilder: ...)` in `lib/widgets/technology_icon.dart` without throwing uncaught Flutter exceptions.

---

## 9. UI Integration Architecture (2 Complementary Icon Systems)

- **System A (App Chrome):** `LucideIcons300` (`AppIcons`) untouched across Home, Dock, Drawer, Forms, Certifications, Actions.
- **System B (Tech Stack Metadata):** Shared `TechnologyIcon` (`lib/widgets/technology_icon.dart`) + `TechnologyChip` / `TechnologyChipWrap` (`lib/widgets/technology_chip.dart`) integrated on all 4 Project surfaces:
  1. `lib/screens/project_list_screen.dart` (`compact`, `maxVisible: 4`, `+$count` overflow badge)
  2. `lib/screens/project_detail_screen.dart` (`detail`, full stack without truncation, decorative cover monogram clamped with `TextScaler.noScaling`)
  3. `lib/screens/project_form.dart` (`ValueListenableBuilder` live `Detected technologies` preview + helper text `helperMaxLines: 4`, zero extra gap when empty, raw payload preserved)
  4. `lib/widgets/portfolio_success_dialog.dart` (optional `technologies` list from server response alongside backward-compatible `tags` and untouched Certification layout)

---

## 10. Before / After Visual Evidence (Outside Git)

- **V2.1 Baseline:** `/tmp/myportofolio-ui-ux-v2.1-qa/{web,android}/`
- **V2.2 Web (`/tmp/myportofolio-ui-ux-v2.2-tech-icons-qa/web/`):** `flagwarden-detail-390.png`, `project-form-preview-390.png`, `project-success-{320,390,200scale}.png`, `projects-list-{320,390,430,768,1280}.png`, `project-detail-{320,multi-390,200scale}.png`.
- **V2.2 Android (`/tmp/myportofolio-ui-ux-v2.2-tech-icons-qa/android/`):** `android-projects-flagwarden.png`, `android-flagwarden-detail.png`, `android-add-project-preview.png`, `android-project-success.png`, `android-projects-list-multi.png`, `android-project-detail-multi.png`.

---

## 11. Independent Multi-Agent QC

- **Agent A (`Tech Brand and Asset Provenance Auditor`):** Verified Python, JS, Rust, Java accuracy, zero false positives, clean XML across all 44 SVGs, accurate `LICENSES.md`. Reported `0` P0, `0` P1, `1` P2 (`dotnet.svg` monochrome `#623697` contrast `1.79:1`–`1.92:1` -> fixed with `#A78BFA`), `4` P3 (`parseTechTags` delimiter-only fallback, `HTML 5`/`CSS 3`/`SQLite 3` normalization, stricter SVG test regex — all fixed; `java.svg` `#0074BD` `3.03:1` kept original & passing 3:1).
- **Agent B+C (`Visual Design & Regression QC Auditor`):** Verified Anti-Slop Delivery Gate across all 4 Project surfaces, 320–1280px & 200% scale reflow, native Android fidelity, Semantics deduplication, zero Django changes, and zero Full CRUD creep. Reported `0` P0, `0` P1, same `1` P2 (`dotnet.svg` -> fixed), `3` P3 (`helperMaxLines` `2` -> `4` fixed).

---

## 12. Automated, Web E2E & Android Runtime Verification

- **`build_runner`:** `dart run build_runner build` -> **PASS** (`25s`, `*.g.dart` untracked).
- **Formatting & Analysis:** `dart format --output=none --set-exit-if-changed lib test` (`39 files, 0 changed`), `flutter analyze --no-pub` (`No issues found!`, `3.0s`).
- **Tests:** `flutter test --no-pub --reporter expanded` -> **PASS** (**`92/92`**: 82 V2.1 baseline tests preserved + 10 focused V2.2 tests in `test/technology_registry_test.dart` and `test/technology_widget_test.dart`).
- **Live Chrome E2E (`127.0.0.1:8080` -> `127.0.0.1:8000`):** **PASS** (`W01`–`W12` all `true`, `externalUrls: []` proving zero CDN requests, `consoleErrors: []`, `exceptions: []`, user projects `FlagWarden` & `TraceWalker` preserved).
- **Native Android Emulator (`Medium_Phone_API_37.0`, `adb reverse tcp:8000 tcp:8000`):** **PASS** (`flagwarden_python_detail`, `add_project_preview`, `project_success_icons`, `project_detail_all_chips` all `true`, `fatal_logcat_count: 0`, user projects & accounts preserved).
- **Backend:** Django repository untouched (`410287e`; previously verified `111/111` tests).

---

## 13. Accessibility & Performance Summary

- Non-interactive chips use matte dark surfaces (`#10283E` / `#0D2236`), `1px` `#27455B` borders, zero `BackdropFilter` per chip, zero shadows, zero continuous animations, `#F6F8FB` text (`14.15:1` / `15.19:1`), `#A9BBCA` overflow count (`9.32:1`), and `#36C2AE` fallback icon (`6.80:1` / `7.30:1`).
- Decorative icons pass `decorative: true` (`excludeFromSemantics: true`), eliminating redundant screen-reader speech beside visible chip labels.

---

## 14. Bundle & APK Size Impact

- **Local SVG Assets (`assets/tech_icons/`):** `110,725` bytes across 44 files (largest: `postgresql.svg` at `9,178` bytes).
- **Web Build:** `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:8000` -> **PASS** (`33.5s`).
- **Release APK:** `54,611,299` bytes vs V2.1 baseline `53,010,647` bytes = **`+1,600,652` bytes** (`+1.53` MiB) covering `flutter_svg`/`vector_graphics` runtime + 44 bundled SVGs.

---

## 15. Remaining Limitations & Git Handoff

- Physical Android/iOS hardware, iOS Simulator (Xcode simulator/CocoaPods absent on host), and HTTPS PWS runtime were not exercised; `.NET` dark-surface tint was verified via contrast math and unit tests rather than a separate live screenshot after the post-QC fix.
- `devtools_options.yaml` (untracked host file) and Django's 3 historical `docs/tugas-6/*` deletions remain untouched outside staging. Zero Git mutations were run; stage files cleanly on `feat/automatic-tech-icons` via manual `git add -- <file>` commands.
