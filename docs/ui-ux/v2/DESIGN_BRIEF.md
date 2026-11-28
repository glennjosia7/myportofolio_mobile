# MyPortfolio Mobile V2 Design Brief: Quiet Liquid Glass

**Baseline Verified:**
- Flutter `main`: `0a04ab3` (merges V1 `6872a5c` atop protected Assignment 9 baseline `0470022d71919f9dc7c64836ae3deae2d7695701`)
- Django `main`: `410287ed49cdc5950062e3ca55545d9f36c57ff3` (untouched; 3 historically deleted `docs/tugas-6/*` files preserved)
- Recommended manual V2 feature branch: `feat/premium-liquid-glass-ui`

**Anti-Slop Design Read:**
> Reading this as: personal mobile portfolio for technical recruiters and academic reviewers, in a Quiet Liquid Glass (Deep Navy & Mint-Teal editorial) style, dial **ENERGY 2 / RHYTHM 3 / MOTION 2**.

---

## 1. Root Cause of Local API Failure (C02) & Recovery

During manual Flutter Web testing (`http://localhost:55431`), Project List timed out (`TimeoutException`) and Certification List reported network failure (`ClientException`).

**Verified Root Causes:**
1. `lib/config.dart` defaulted `API_BASE_URL` to `http://10.0.2.2:8000` (the Android emulator host loopback alias), which is unroutable from Chrome on macOS and causes 15-second timeouts or connection failures when `--dart-define=API_BASE_URL` is omitted.
2. Local Django development server was not running on `127.0.0.1:8000` (`lsof -iTCP:8000` empty).

**Verified Backend & CORS Check (`127.0.0.1:8000`, `PRODUCTION=False DEBUG=True`):**
- `GET http://127.0.0.1:8000/api/v1/projects/` -> `HTTP 200 OK`, `application/json`, `[]`
- `GET http://127.0.0.1:8000/api/v1/certifications/` -> `HTTP 200 OK`, `application/json`, `[]`
- `OPTIONS` (`Origin: http://127.0.0.1:8080` and `http://localhost:55431`) -> `access-control-allow-origin` echoed with `authorization, content-type` allowed.
- `OPTIONS` (`Origin: https://evil.example`) -> no `access-control-allow-origin` header returned. Zero Django changes required.

**Recovery Fix (`lib/config.dart`):**
- `resolveApiBaseUrl()` keeps `--dart-define=API_BASE_URL` as highest priority, defaults non-release Flutter Web (`!kReleaseMode && kIsWeb`) to `http://127.0.0.1:8000`, and retains `http://10.0.2.2:8000` for non-web/unset release fallback (never hardcoding `127.0.0.1` in production builds and avoiding `dart:io`).

---

## 2. Visual Analysis of User-Provided References

All 7 user-uploaded design reference images were inspected directly alongside V1 screenshots (`/tmp/myportofolio-ui-ux-qa/flutter-cp4/`) and the Django website (`/tmp/myportofolio-ui-ux-qa/website/`):

| Reference | Tier | Pattern Adapted | Explicitly Excluded |
|---|---|---|---|
| Dark Navy/Teal Flight App (`uploaded_media_5`) | Primary | Deep navy-to-teal atmospheric gradient canvas, circular translucent header controls with 1px specular rims, airy medium-weight headlines, restrained teal rim luminescence on active/CTA surfaces | Flight routes, seat pickers, pricing, yellow accent cards |
| Tripio Liquid Glass Travel (`uploaded_media_6`) | Secondary | Selective frosted capsules with top-left specular rim highlight over atmospheric depth | Full-screen blur on every card, AI chat orb, travel photography |
| Dark Smart-Home Liquid Glass (`uploaded_media_1`) | Secondary | Smoked dark glass depth, tactile segmented active pills, restrained hairline iconography | Smart home device dials, CCTV feeds, orange accent |
| Dark Logistics App (`uploaded_media_0`) | Secondary | Compact top circular menu/profile controls, clean bold display greeting, floating pill dock with circular active indicator | Orange palette, shipment tracking, fake metrics |
| TripGlide Travel (`uploaded_media_3`) | Supporting | Centered floating bottom capsule navigation dock, rounded editorial hero cards, circular directional arrow cue (`->`) on primary destination | Light grey theme, booking/reviews UI |
| Editorial Food App (`uploaded_media_4`) | Supporting | Quiet editorial typographic contrast (strong title paired with light muted metadata) and unboxed detail pacing | Warm beige theme, e-commerce cart |
| DailyMe Nutrition (`uploaded_media_2`) | Supporting | Single focal point per screen, restrained floating dark capsule dock, calm breathing room | Blue sky gradients, fitness score rings |

**V1 Defects Identified in Actual Screenshots (`flutter-cp4/`):**
- Home (`home-390.png`): 5 visually identical square boxes with square icon tiles and a bright red `Logout` card competing with portfolio content; `assets/img/profile.png` (`720x1280`) centered on the bright green background screen instead of Glenn's portrait.
- Drawer (`drawer-390.png`): Mixed Indonesian (`KELOLA DATA`, `SESI`) and English (`PORTFOLIO`, `View Projects`).
- Error state (`projects-error-390.png`): Empty void with one isolated error box hiding page heading and navigation context.
- Forms (`certification-form-390.png`): Duplicate title in AppBar + body, 4 loud uppercase kickers, plain uniform boxes.

---

## 3. Internet Design Research & External Skills Audit

### Official References
- Apple HIG Materials & Adopting Liquid Glass (`developer.apple.com/design/human-interface-guidelines/materials`, `developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass`): Liquid Glass belongs to the **navigation and floating control layer** (floating dock, compact toolbar buttons, drawers, modals), while **content surfaces** (cards, descriptions, forms) remain solid/matte to protect legibility and respect Reduce Transparency / Increase Contrast / Reduce Motion.
- Lucide Icons (`lucide.dev`, `pub.dev/packages/lucide_icons_flutter` `4.0.5`, MIT): Single geometric outline icon family matching `Space Grotesk` stroke geometry; offline font-backed `IconData`, depends solely on `flutter`.

### External Skills Registry (Audited Upstream Before Use)
| Skill | Upstream Source | Revision / License | Mode | Concrete Decision Influenced |
|---|---|---|---|---|
| Anti-Slop | `miqdadbadjuber/anti-slop` | `v3.2.33` / `f07c5724` (MIT) | Installed locally in `~/.agents/skills/antislop*` (outside repo) + `contrast-check.py` executed | Glass dose cap (R-10), zero em dashes (R-02), asymmetric home hierarchy (R-05/R-14), computed composited contrast (R-25), context-preserving states (R-27) |
| UI/UX Pro Max | `nextlevelbuilder/ui-ux-pro-max-skill` | `11ca2b3b` (MIT) | Read-only (`stacks/flutter.csv`) | `StatelessWidget` + `const` widget discipline, small focused widget extraction, Provider state boundaries |
| Anthropic Frontend Design | `anthropics/skills` (`frontend-design`) | `e4bb5d96` | Read-only (`SKILL.md`) | Ground hero in real subject matter (Glenn's portrait + academic identity), avoid cliché stat rows |
| Impeccable | `pbakaus/impeccable` | `v4.11.1` / `2fc5e145` (Apache-2.0) | Read-only (`SKILL.md`) | Scale ambition to mode: expressive editorial home hero vs precision/restraint on forms and details |
| Taste Skill | `Leonxlnx/taste-skill` | `v2.5.1` / `952435f6` (MIT) | Read-only (`SKILL.md`) | Plain honest copy, quiet micro-interactions, real browser visual verification |
| Vercel Web Design Guidelines | `vercel-labs/agent-skills` | `5a37a632` | Read-only (`SKILL.md`) | Keyboard focus visibility, accessible names on icon controls, form error recovery |
| Dembrandt | `dembrandt.com/skills` | Web docs | Adapted guidance | Reused audited V1 website tokens directly without re-scraping; enforced single token sheet |
| AccessLint | `accesslint/claude-marketplace` | `2e9d7336` | Read-only (`README.md`) | Direct WCAG 2.2 checks, 48dp touch targets, semantics/keyboard/reflow verification |
| shadcn/ui | `ui.shadcn.com` | Web docs | Adapted guidance | Open composable Flutter primitives (`GlassSurface`, `FloatingNavDock`) with semantic state variants; zero React/Tailwind |
| Emil Kowalski Skills | `emilkowalski/skills` | `64eb3deb` (MIT) | Read-only (`apple-design`, `animate`) | `Curves.easeOutCubic`, instant press feedback (120ms), reduced-motion bypass, zero looping animations |
| Better Interface / Better UI | `jakubkrehel/skills` | `672ae44a` (MIT) | Read-only (`better-ui`, `better-motion`, `better-typography`) | Concentric corner radii (`outer = inner + padding`), weight >= 400 below 18px, crisp optical alignment |
| Figma Community AI Skills | `figma.com/community/ai-skills` | Web docs | Unavailable (no Figma connector authorized) | Documented honestly; Flutter source + live browser screenshots serve as visual source of truth |
| Mobile Agent Testers | `pierridotite/mobile-agent-testers` | `494a15ba` (MIT) | Adapted persona QA | Persona-driven independent subagent critique + headless Chrome CDP + Android emulator QA |

---

## 4. Token Architecture & Computed Contrast Proof

### Token Origin Separation
- **Original website tokens (`static/css/style.css`):** `paper` (`#071525`), `surface` (`#0D2236`), `surfaceElevated` (`#123750`), `accent` (`#36C2AE`), `accentPressed` (`#2AA896`), `ink` (`#F6F8FB`), `muted` (`#A9BBCA`), `line` (`#27455B`), `danger` (`#B42318`), `errorText` (`#FF9B8F`), `success` (`#22C55E`).
- **V1 accessibility adaptations:** `inputBorder` (`#4B7794`), `accentSlate` (`#1E4B66`), `warning` (`#F59E0B`).
- **New V2 mobile material tokens (derived from `#071525` + `#36C2AE`):**
  - `atmosphereTop` (`#0C2338`), `atmosphereGlow` (`#154656` @ 36% radial wash)
  - `glassFill` (`#132F46` @ 78%), `glassDockFill` (`#0B1F33` @ 84%), `glassSolidFallback` (`#0E253A`)
  - `glassEdgeTop` (`#FFFFFF` @ 18%), `glassEdgeTeal` (`#36C2AE` @ 28%), `glassEdgeBottom` (`#FFFFFF` @ 8%)

### Computed Composited WCAG Contrast (`contrast-check.py`)
| Pairing (Composited Worst Case) | Computed HEX | Ratio | WCAG Verdict |
|---|---|---|---|
| Ink on Glass (over atmospheric peak) | `#F6F8FB` on `#122E44` | `13.16:1` | AA/AAA PASS |
| Muted on Glass (over atmospheric peak) | `#A9BBCA` on `#122E44` | `7.10:1` | AA/AAA PASS |
| Accent on Floating Dock (over peak) | `#36C2AE` on `#0B2135` | `7.39:1` | AA/AAA PASS |
| Accent on Active Dock Pill (over peak) | `#36C2AE` on `#133E4B` | `5.22:1` | AA PASS |
| Muted on Floating Dock (over peak) | `#A9BBCA` on `#0B2135` | `8.30:1` | AA/AAA PASS |
| Paper on Primary Accent CTA | `#071525` on `#36C2AE` | `8.30:1` | AA/AAA PASS |
| Ink on Hero Portrait Scrim (82% navy over bright `#62D62B`) | `#F6F8FB` on `#173826` | `12.11:1` | AA/AAA PASS |
| ErrorText on Surface / Glass | `#FF9B8F` on `#0D2236` / `#122E44` | `7.96:1` / `6.89:1` | AA PASS |
| InputBorder on Surface | `#4B7794` on `#0D2236` | `3.36:1` | WCAG 1.4.11 UI PASS |

---

## 5. Key Architectural Decisions (One-Line Reasons per R-31)

1. **Atmospheric deep-navy radial wash (`AtmosphericCanvas`):** Gives translucent Liquid Glass controls subtle optical depth without animated blobs or heavy shaders.
2. **Selective `BackdropFilter` (`GlassSurface`):** Restricts real blur strictly to the floating dock, circular header controls, and modal overlays while keeping readable cards and forms matte (`#0D2236`), honoring Apple HIG and Anti-Slop R-10.
3. **Asymmetric Home hierarchy (`MyHomePage`):** Replaces 5 identical boxes with an editorial portrait hero (framed at `Alignment(0.0, 0.25)` so Glenn is centered, not the green screen), two distinct portfolio destinations (`Projects` flagship card + `Certifications` credential row), compact secondary management actions (`Add Project`, `Add Certification`), and a quiet session footer (`Sign out`).
4. **Floating Liquid Glass Navigation Dock (`FloatingNavDock`):** Provides thumb-reachable mobile navigation (`Home`, `Projects`, `Certifications`) centered at max width `340dp`, hidden on forms/details/login, and paired with `104dp + SafeArea` bottom scroll clearance so content is never obscured.
5. **Single Licensed Icon Set (`lucide_icons_flutter` 4.0.5, MIT):** Geometric outline strokes match `Space Grotesk` and `1px` specular edges; offline font glyphs avoid runtime network dependency.
6. **100% English Interface Chrome:** Eliminates Indonesian/English mixing across all screens, drawer labels, forms, dialogs, validation messages, and `ApiClient` errors while preserving user data and academic reflections.
7. **Original `MyPortfolio.` Monogram Branding:** Replaces Flutter default favicon/manifest/launcher icons with a `#071525`/`#36C2AE` `M.` monogram rather than copying third-party character art (`favicon.png`) from the website.
