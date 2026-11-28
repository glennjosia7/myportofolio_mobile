# V2.1 Final Visual Polish Report — MyPortfolio Mobile

**Project:** `myportofolio_mobile` (V2.1 Targeted Visual Polish, Human Design Refinement & Anti-Slop Quality Gate)
**Base Design System:** Quiet Liquid Glass V2 ([DESIGN_BRIEF.md](DESIGN_BRIEF.md), [FINAL_REPORT.md](FINAL_REPORT.md))
**Authoritative Django Backend:** [`myportofolio`](https://github.com/glennjosia7/myportofolio) (`410287ed49cdc5950062e3ca55545d9f36c57ff3`, untouched)
**Protected Assignment 9 Baseline:** [`0470022d71919f9dc7c64836ae3deae2d7695701`](https://github.com/glennjosia7/myportofolio_mobile/commit/0470022d71919f9dc7c64836ae3deae2d7695701)

---

## 1. User Feedback Resolution (P1–P3)

| ID | User Complaint | Root Cause in V2 | V2.1 Resolution |
|---|---|---|---|
| **P1** | AI-generated copywriting & typography (`Universitas Indonesia · Information Systems`, redundant `Name` label, repetitive heading punctuation, `"published"` counts) | Homepage identity paired program/university with a decorative interpunct (`·`) and placed a redundant `Name` label above `Glenn Josia Devano`; list headers added trailing dots (`Projects.`, `Certifications.`) and `"1 published"` wording. | Stacked `Glenn Josia Devano` -> `Information Systems` (accent) -> `Universitas Indonesia` (muted), removed redundant `Name` label while retaining `NPM` (`2506614712`) and `Class` (`PBP F`). Kept `MyPortfolio.` brand period only; changed list headers to `Projects` / `Certifications` and counts to `1 project` / `N projects` and `1 certification` / `N certifications`. Verified `0` `·` or `—` characters across `lib/`. |
| **P2** | Project & Certification success dialogs resembled flat Material `AlertDialog` text dumps | Both forms opened a stock `AlertDialog` with left-aligned raw `Key: Value` text lines, ISO dates (`2026-11-28`), and flat text buttons. | Built shared `PortfolioSuccessDialog` (`lib/widgets/portfolio_success_dialog.dart`): translucent `GlassSurface` container (`blurSigma: 18`), circular radial-tinted check medallion, concise heading (`Project added` / `Certification added`), supporting line (`Your portfolio has been updated.`), solid structured inner card (`#0D2236`) showing actual server response values (parsed tech chips for projects; human `DD Mon YYYY` / `No expiration` dates for certifications; omitting empty optional URL rows), primary full-width `FilledButton` (`View Projects` / `View Certifications`), quiet `Close` `TextButton`, reduced-motion-safe entrance animation, and `Scrollbar` + `Divider` boundary on compact (`320px`) / `200%` text-scale viewports. |
| **P3** | Sparse Project Details (`FlagWarden`, `Python`, `For CTF Gameplay`, no image/URL) looked unfinished with large dead space | `ProjectDetailScreen` omitted the media container when no image existed and rendered three flat text blocks at the top of an empty background. | Redesigned `ProjectDetailScreen` (`lib/screens/project_detail_screen.dart`): valid remote images use `_ImageProjectHero` (`16:10` framed container with loading/error fallback), while media-free entries render `_EditorialProjectCover` — a clean deep-navy (`#102B44` -> `#091B2E`) cover with soft top-right teal wash, `AppIcons.projects` badge, subtle deterministic `FW` monogram watermark (`projectMonogram()`), and bottom-left anchored project title — followed by open editorial `Overview`, wrapped `Technology` chips (`parseTechTags()`), and a conditional `Project link` card omitted when empty. |

---

## 2. Additional Visual Findings & Refinement Passes

- **Certification Details Cohesion (`lib/screens/certification_detail_screen.dart`):** Upgraded to `_CredentialHero` matching `_EditorialProjectCover`'s visual weight and surface hierarchy, formatted dates via `formatDisplayDate()` (`29 Nov 2026`, date-only with zero timezone shift), kept all 6 server fields + copy actions + `SelectionArea` outside the `Back` header row.
- **Floating Navigation Dock & Drawer (`lib/widgets/floating_nav_dock.dart`, `lib/widgets/left_drawer.dart`, `lib/theme/app_tokens.dart`):** Raised `maxDockWidth` to `368px` so full `Certifications` displays at `>= 360px` (`Certs` fallback with `semanticLabel: 'Certifications'` only `< 360px`); softened selected border via `AppColors.glassActiveBorder` (`0xA636C2AE`, `4.01:1` vs dock); removed intermediate dividers inside `LeftDrawer`.
- **Project List & Login Polish (`lib/screens/project_list_screen.dart`, `lib/screens/login_screen.dart`, `lib/widgets/state_views.dart`):** Added compact `40×40` monogram tile (`FW`) on imageless list cards; prevented `IntrinsicHeight` from stretching imageless cards next to image cards in 2-column desktop rows (`projects-list-1280.png`); added monogram gradient fallback when a remote preview image fails to load; simplified `LoginScreen` by placing `MyPortfolio.` beside the `Back` button and removing nested card clutter; removed trailing period on default error title.
- **Safe `View Projects` Navigation Parity (`lib/screens/project_form.dart`):** Added `fromList` parameter matching `CertificationFormPage`, ensuring `View Projects` pops and triggers list refresh without stacking duplicate routes.
- **High-Contrast Focus Preservation (`lib/widgets/glass_surface.dart`):** Kept `AppColors.accent` focus ring intact under `MediaQuery.highContrastOf(context)` instead of overwriting it with resting `AppColors.inputBorder`.

---

## 3. Skills, Research & Design Decisions

- **Skills Applied:** `antislop` v`3.2.33` (`antislop`, `antislop-ui`, `antislop-copywriting`, `antislop-human`, `antislop-layoutmobile`, `antislop-code`), `ponytail` (`full`), `caveman`, plus Mobile Agent Testers persona framing (`pierridotite/mobile-agent-testers`).
- **Apple HIG Modality Guidance:** Avoided glass-on-glass inside `PortfolioSuccessDialog` (translucent outer modal chrome + solid `#0D2236` inner content card for `15.19:1` text legibility), honored `disableAnimationsOf` (reduced motion) and `highContrastOf` (solid `#0E253A` fallback), and kept concurrent `BackdropFilter` layers strictly `<= 2`.
- **Verified Composited Contrast (WCAG 2.x):** `glassActiveBorder` vs dock **`4.01:1`** (>= 3.0:1); `ink` on `coverTop`/`coverBottom` **`13.60:1`–`16.34:1`**; `accent` on `coverTop` **`6.54:1`**; `ink` / `muted` on `dialog_glass` **`15.86:1` / `8.56:1`**; `ink` / `muted` / `accent` on `surface` **`15.19:1` / `8.20:1` / `7.30:1`**; `paper` on `accent` **`8.30:1`**.

---

## 4. Independent Anti-Slop Visual QC & Defect Closure

An independent read-only visual QC subagent inspected actual V2 (before) vs V2.1 (after) Web & Android screenshots alongside `lib/` source against all 7 review questions and Blocks 1–4 of the `antislop` Delivery Gate:

1. **Initial Audit (`NEEDS FIX`, `0` P0, `2` P1):**
   - **P1-1 (Anti-Slop R-07 FAIL):** Initial `_EditorialProjectCover` drew a repeating 36px graph-paper grid (`_CoverGeometryPainter`) that sliced behind `FlagWarden` and broke visual cohesion with `_CredentialHero`.
   - **P1-2 (320px / 200% scale dialog):** `PortfolioSuccessDialog` clipped summary text at 320px/200% scale without a visible scroll cue and left-aligned wrapped `"View\nCertifications"` inside `FilledButton`.
2. **Fixes Applied & Re-Verified (`PASS`, `0` P0, `0` P1):**
   - Removed `_CoverGeometryPainter` and unused `AppColors.coverPattern`, updated cover badge to `AppIcons.projects` (eliminating adjacent duplicate `<>` glyph with the `Python` chip).
   - Added managed `ScrollController` + `Scrollbar(thumbVisibility: true)`, hairline `Divider(height: 1)` scroll boundary and compact 44px emblem in tight (`compact || largeText`) modes, and `textAlign: TextAlign.center` on both CTA labels.
   - Rebuilt, re-captured Web & Android PNGs, and obtained independent **PASS** across all 4 Anti-Slop Delivery Gate blocks.

---

## 5. Verification Matrix (Post-Final-Edit)

| Gate | Command / Target | Result | Evidence |
|---|---|---|---|
| Codegen | `dart run build_runner build` | **PASS** | `Built with build_runner/aot in 6s` (`*.g.dart` untracked) |
| Formatter | `dart format --output=none --set-exit-if-changed lib test` | **PASS** | `Formatted 34 files (0 changed) in 0.23 seconds.` |
| Static Analysis | `flutter analyze --no-pub` | **PASS** | `No issues found! (ran in 3.0s)` |
| Flutter Tests | `flutter test --no-pub --reporter expanded` | **PASS** | `00:18 +82: All tests passed!` (`82/82`, preserving 78 V2 tests + 4 focused V2.1 suites) |
| Flutter Web Build | `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:8000` | **PASS** | `✓ Built build/web` (`31.4s`, zero font warnings) |
| Debug Android APK | `flutter build apk --debug --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:8000` | **PASS** | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` (`7.5s`) |
| Release Android APK | `flutter build apk --release --no-pub` | **PASS** | `✓ Built build/app/outputs/flutter-apk/app-release.apk` (**`53,010,647` bytes**, `23.1s`) |
| Headless Chrome E2E | `node .../scratch/v21_e2e_capture.mjs` (against live `127.0.0.1:8000`) | **PASS** | All checks `true`, `consoleErrors: []`, `exceptions: []`, `23` PNGs captured (`320`, `390`, `430`, `768`, `1280`, `200%` scale); `FlagWarden` & existing users preserved (`remaining_qa_users: 0`) |
| Native Android Emulator QA | `python3 .../scratch/v21_android_qa.py` (`Medium_Phone_API_37.0`, `adb reverse tcp:8000 tcp:8000`) | **PASS** | All checks `true` (`home_human_copy`, `flagwarden_listed`, `flagwarden_detail`, `project_success_dialog`, `cert_success_dialog`, `cert_detail_refined`), `fatal_logcat_count: 0`, `9` PNGs captured, user data preserved |
| Django Backend | Live `GET /api/v1/projects/` & DB integrity check (backend source unchanged from `410287e`, `111/111` verified) | **PASS** | Live server returned real `FlagWarden` (`Python`, `For CTF Gameplay`); zero residual QA records or users |

---

## 6. Before / After Evidence Archive (Outside Git)

- **Before (V2):** `/tmp/myportofolio-ui-ux-v2-qa/{web,android}/`
- **After (V2.1 Web — 23 PNGs):** `/tmp/myportofolio-ui-ux-v2.1-qa/web/` (`home-{320,390,390-manage,430,768,1280}.png`, `drawer-390.png`, `login-390.png`, `projects-list-{390,1280}.png`, `project-detail-flagwarden-390.png`, `project-detail-with-image-390.png`, `project-form-390.png`, `project-success-{320,390}.png`, `certifications-empty-390.png`, `certifications-list-390.png`, `certification-detail-390.png`, `certification-form-390.png`, `datepicker-390.png`, `certification-success-{320,390,200scale}.png`)
- **After (V2.1 Android — 9 PNGs):** `/tmp/myportofolio-ui-ux-v2.1-qa/android/` (`android-home.png`, `android-drawer.png`, `android-projects-list.png`, `android-flagwarden-detail.png`, `android-login.png`, `android-project-form.png`, `android-project-success.png`, `android-cert-success.png`, `android-cert-detail.png`)

---

## 7. Remaining Limitations & Git Handoff

- **Not tested:** Physical Android/iOS hardware, iOS Simulator (Xcode simulator/CocoaPods absent on host), live HTTPS PWS deployment, and 320px/200%-scale PNG captures for Login/Form routes (verified via widget tests `82/82` and code inspection).
- **Acceptable minor P2 notes:** Mobile portrait still shows part of the original photo's overhead projector banner (avoided zooming to keep face framing centered); scrollbar thumb slightly overlaps the inner card's right hairline when scrolling at 320px; stock `showDatePicker` internal chevrons remain framework-rendered.
- **Git handoff:** Both V2 and V2.1 changes remain uncommitted on `main` (`0a04ab3`) so the user can consolidate them into one clean feature branch commit (`feat/premium-liquid-glass-ui`, message `feat(ui): deliver premium liquid glass portfolio experience`) using single-file `git add -- <file>` commands while excluding untracked `devtools_options.yaml` and preserving unrelated Django changes.
