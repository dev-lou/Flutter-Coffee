# Editorial Sky: Lou Vincent Baroro Design System

Version 1.0 · December 2026

Source website: [louvincentbaroro.me](https://louvincentbaroro.me)

This is the portable brand and UI system for the Lou Vincent Baroro portfolio, hero section, and YouTube channel banner. Use it when a new project should feel like the same brand. Read this file before you design or write UI code.

Pack files:

| File               | Purpose                                                                |
| ------------------ | ---------------------------------------------------------------------- |
| `DESIGN_SYSTEM.md` | Rules, colors, typography, gradients, components, and AI agent brief.  |
| `tokens.css`       | Copy-paste CSS variables, Tailwind v4 mapping, gradients, and helpers. |

---

## 1. Start here: copy-paste brief for another AI agent

Paste this block into the other project's agent:

```text
Use the "Editorial Sky" design system from Lou Vincent Baroro's portfolio.

Visual direction:
- Light, airy ice-blue paper canvas (#f4f8fd), deep navy ink (#0e1a2b), one deep cobalt accent (#1d4f8f), and a pale sky highlight (#8ec5ff).
- Soft layered sky glows, a faint dot grid, delicate paper grain, hairline borders, and generous whitespace.
- Typography-led editorial layout: heavy condensed uppercase Bricolage Grotesque for big display words, Anybody Italic for a single accent word or surname, IBM Plex Mono for small spaced uppercase labels, and Newsreader for long editorial body copy.
- Calm, precise, confident. No purple gradients, no glassmorphism, no neon, no glossy 3D buttons, no rounded pill badges everywhere.
- The signature moment is a giant, faded backdrop word behind the main subject. Use opaque accent color, opacity 0.3, and a vertical mask fade. Never use a transparent text color on it, and never add a text shadow.
- Dark mode is the same system on deep navy (#070b12) with pale sky-blue accent (#8ec5ff).

Tokens:
--background #f4f8fd; --foreground #0e1a2b; --card #ffffff; --card-hover #eef5fd;
--border #d9e4f0; --accent #1d4f8f; --accent-hover #153b6d; --muted #e8f0f8;
--muted-fg #47586c; --tag-bg #e8f0f8; --tag-text #33475c; --ink #0c1626;
--paper #eef5fd; --ember #8ec5ff;
Dark: --background #070b12; --foreground #eaf1fa; --card #0e1622; --border #223149;
--accent #8ec5ff; --accent-hover #b6dcff; --muted #111b2a; --muted-fg #9db0c7;
--tag-bg #152133; --tag-text #cfdcec; --ink #0b1524; --paper #eaf1fa; --ember #8ec5ff;

Fonts:
Bricolage Grotesque (sans and display), Anybody Italic (accent words), IBM Plex Mono (labels and meta), Newsreader (article body and italic pull quotes).

Copy tokens.css from ../design-system/tokens.css into the project and import it in the global stylesheet. Load the four fonts. Follow the component and layout rules in DESIGN_SYSTEM.md.
```

---

## 2. Design idea

**Editorial Sky** feels like a calm printed journal placed on a bright morning sky. The page is mostly light ice-blue paper. Ink is deep navy, not black. One cobalt blue carries every accent. Movement is soft and slow, never busy.

The look comes from contrast between four type voices:

1. **Bricolage Grotesque**: heavy, condensed, uppercase display headings.
2. **Anybody Italic**: one expressive italic accent word, usually the surname or the second half of a title.
3. **IBM Plex Mono**: small, widely spaced uppercase labels, nav items, tags, and meta text.
4. **Newsreader**: editorial serif for article paragraphs and italic pull quotes.

Supporting layers are quiet: radial sky glows, a 24px or 44px dot grid, paper grain, thin borders, and one large faded backdrop word. Keep the page 90% calm and let one element carry the drama.

---

## 3. Color tokens

All values live in `tokens.css`. Light mode is the default. Add `.dark` to `<html>` (or use `[data-theme="dark"]`) for dark mode.

### Light mode

| Token             | Value                     | Use                                               |
| ----------------- | ------------------------- | ------------------------------------------------- |
| `--background`    | `#f4f8fd`                 | Page canvas, default surface                      |
| `--foreground`    | `#0e1a2b`                 | Headings, body text, primary buttons              |
| `--card`          | `#ffffff`                 | Lifted cards and panels                           |
| `--card-hover`    | `#eef5fd`                 | Card hover surface                                |
| `--border`        | `#d9e4f0`                 | Hairlines, card borders, dividers                 |
| `--accent`        | `#1d4f8f`                 | Links, accent words, active states, focus ring    |
| `--accent-hover`  | `#153b6d`                 | Accent hover and article links on hover           |
| `--accent-soft`   | `rgba(29, 79, 143, 0.09)` | Soft tinted backgrounds                           |
| `--muted`         | `#e8f0f8`                 | Subtle fills, secondary buttons, code backgrounds |
| `--muted-fg`      | `#47586c`                 | Secondary text, descriptions, metadata            |
| `--tag-bg`        | `#e8f0f8`                 | Tag background                                    |
| `--tag-text`      | `#33475c`                 | Tag text                                          |
| `--timeline-dot`  | `#1d4f8f`                 | Timeline markers                                  |
| `--timeline-line` | `#cfdceb`                 | Timeline rules                                    |
| `--avatar-bg`     | `#0e1a2b`                 | Avatar background                                 |
| `--avatar-text`   | `#eef5fd`                 | Avatar initials                                   |
| `--ink`           | `#0c1626`                 | Dark panels, footer surface, dark-code blocks     |
| `--paper`         | `#eef5fd`                 | Text and marks on top of `--ink`                  |
| `--ember`         | `#8ec5ff`                 | Pale sky highlight, especially on dark surfaces   |

### Dark mode

| Token             | Value                       |
| ----------------- | --------------------------- |
| `--background`    | `#070b12`                   |
| `--foreground`    | `#eaf1fa`                   |
| `--card`          | `#0e1622`                   |
| `--card-hover`    | `#152133`                   |
| `--border`        | `#223149`                   |
| `--accent`        | `#8ec5ff`                   |
| `--accent-hover`  | `#b6dcff`                   |
| `--accent-soft`   | `rgba(142, 197, 255, 0.12)` |
| `--muted`         | `#111b2a`                   |
| `--muted-fg`      | `#9db0c7`                   |
| `--tag-bg`        | `#152133`                   |
| `--tag-text`      | `#cfdcec`                   |
| `--timeline-dot`  | `#8ec5ff`                   |
| `--timeline-line` | `#223149`                   |
| `--avatar-bg`     | `#eaf1fa`                   |
| `--avatar-text`   | `#08101c`                   |
| `--ink`           | `#0b1524`                   |
| `--paper`         | `#eaf1fa`                   |
| `--ember`         | `#8ec5ff`                   |

Rules:

- Use only one accent color in a layout. Do not add extra blue, purple, or teal shades beside the tokens.
- In dark mode, never use pure black. `#070b12` is the darkest canvas.
- White text on `--accent` works in light mode (`#1d4f8f`). In dark mode, prefer `--background` text on `--accent`, or use `--accent` as text on dark surfaces.
- The site's dark footer and Uses card intentionally invert to a light surface with dark text. Treat that as an optional accent surface, not the default for every dark card.

---

## 4. Typography

### Families and roles

| Family                  | Role                       | Typical settings                                                                                                                                                                                            |
| ----------------------- | -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Bricolage Grotesque** | Display and UI sans        | Hero: weight 800, `wdth` 75, `opsz` 96, uppercase, line-height 0.86, tracking -0.045em. Section headings: weight 600, line-height 0.95, tracking -0.045em. Body: weight 400 to 500, line-height 1.6 to 1.8. |
| **Anybody Italic**      | One accent word or surname | Weight 800, `wdth` 100, italic, line-height 0.9, tracking -0.04em, color `--accent`. Use on 1 to 3 words only.                                                                                              |
| **IBM Plex Mono**       | Labels, nav, meta, tags    | Weights 400, 500, 600. Uppercase, 11 to 13px in UI, letter-spacing 0.12em to 0.19em, line-height 1.                                                                                                         |
| **Newsreader**          | Long editorial reading     | Article body 1.16rem / 1.82 line-height, max 64ch. Italic for pull quotes and optional section-title accents.                                                                                               |

### Load the fonts

Plain HTML or any framework:

```html
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link
  href="https://fonts.googleapis.com/css2?family=Anybody:ital,wdth,wght@1,50..150,100..900&family=Bricolage+Grotesque:opsz,wdth,wght@12..96,75..100,200..800&family=IBM+Plex+Mono:wght@400;500;600&family=Newsreader:ital,opsz,wght@0,6..72,200..800;1,6..72,200..800&display=swap"
  rel="stylesheet"
/>
```

Next.js App Router (the setup used by the site):

```tsx
import { Bricolage_Grotesque, Newsreader, IBM_Plex_Mono, Anybody } from "next/font/google";

const bricolage = Bricolage_Grotesque({
  variable: "--font-bricolage",
  subsets: ["latin"],
  axes: ["wdth", "opsz"],
});

const anybody = Anybody({
  variable: "--font-anybody",
  subsets: ["latin"],
  style: ["italic"],
  axes: ["wdth"],
});

const newsreader = Newsreader({
  variable: "--font-newsreader",
  subsets: ["latin"],
  style: ["normal", "italic"],
  preload: false,
});

const plexMono = IBM_Plex_Mono({
  variable: "--font-plex-mono",
  subsets: ["latin"],
  weight: ["400", "500", "600"],
});

// Put all four variable classes on <html>.
// className={`${bricolage.variable} ${anybody.variable} ${newsreader.variable} ${plexMono.variable}`}
```

`tokens.css` maps `--font-bricolage`, `--font-anybody`, `--font-newsreader`, and `--font-plex-mono` into `--font-display`, `--font-accent`, `--font-serif`, and `--font-mono`. It falls back to the Google family names when next/font is not used.

### Type patterns

**Signature name lockup.** First line in condensed uppercase Bricolage, surname in Anybody Italic accent:

```tsx
<h1 className="font-display text-[clamp(2.75rem,4.4vw,4.25rem)] font-extrabold uppercase leading-[0.86] tracking-[-0.045em] [font-stretch:75%]">
  <span className="block">Lou Vincent</span>
  <span className="hero-accent mt-1 block text-accent">Baroro.</span>
</h1>
```

```css
.hero-accent {
  font-family: var(--font-accent);
  font-style: italic;
  font-weight: 800;
  font-variation-settings:
    "wght" 800,
    "wdth" 100;
  font-size: 1.08em;
  line-height: 0.9;
  letter-spacing: -0.04em;
  text-transform: none;
}
```

**Section heading.** A spaced mono kicker above a semibold Bricolage heading. Optionally wrap one word in Newsreader italic accent:

```tsx
<p className="flex items-center gap-3 font-mono text-xs uppercase tracking-[0.16em]">
  <span className="text-accent">02</span>
  <span className="h-px w-8 bg-accent/50" />
  <span className="text-muted-fg">Selected work</span>
</p>
<h2 className="mt-6 font-display text-[2.7rem] font-semibold leading-[0.95] tracking-[-0.045em] sm:text-[3.1rem]">
  Things I <em className="font-serif font-normal italic tracking-[-0.02em] text-accent">shipped</em>
</h2>
```

**Page title.** Large Bricolage bold, tight tracking, with an optional serif italic dot or word:

```tsx
<h1 className="font-display text-[clamp(3.4rem,9vw,6.5rem)] font-bold leading-[0.86] tracking-[-0.055em]">
  Work <span className="font-serif font-normal italic tracking-[-0.02em] text-accent">.</span>
</h1>
```

**Small uppercase label.** Mono, uppercase, wide tracking:

```tsx
<p className="font-mono text-xs uppercase tracking-[0.16em] text-muted-fg">
  Based in Iloilo City, PH
</p>
```

**Article prose.** Newsreader at 1.16rem / 1.82, `--muted-fg`; headings inside articles switch back to Bricolage semibold. Inline code uses Plex Mono on `--muted` with a border.

---

## 5. Gradients, glow, and texture

All recipes are ready in `tokens.css`. Use a few layers together, never all at full strength.

### Page canvas

The body has three fixed, low-opacity radial sky gradients over `--background`:

```css
background-image:
  radial-gradient(1100px 760px at 82% -8%, rgba(147, 197, 253, 0.28), transparent 64%),
  radial-gradient(900px 640px at -4% 22%, rgba(191, 219, 254, 0.32), transparent 62%),
  radial-gradient(1000px 760px at 78% 102%, rgba(96, 165, 250, 0.1), transparent 66%);
background-attachment: fixed;
```

Dark mode uses `rgba(59, 130, 246, 0.16)`, `rgba(56, 189, 248, 0.08)`, and `rgba(37, 99, 235, 0.1)`.

### Ambient blobs and dots

Place these in a fixed, non-interactive layer behind the page content:

```html
<div class="pointer-events-none fixed inset-0 -z-10 overflow-hidden">
  <div class="ambient-a absolute -right-[18%] -top-[24%] h-[72vh] w-[72vw] rounded-full"></div>
  <div class="ambient-b absolute -left-[16%] top-[36%] h-[64vh] w-[56vw] rounded-full"></div>
  <div class="bg-dots absolute inset-0"></div>
  <div class="texture-paper absolute inset-0"></div>
  <div class="texture-vignette absolute inset-0"></div>
</div>
```

- `.ambient-a`: radial light blue glow at 42% opacity (22% in dark).
- `.ambient-b`: radial blue glow at 22% opacity (12% in dark).
- `.bg-dots`: 24px dot grid in `rgba(29, 79, 143, 0.24)`, faded with a radial mask; lighter blue dots on dark.
- `.texture-paper` and `.texture-fiber`: subtle fractal noise for paper feel.
- `.texture-vignette`: very soft darkening at the edges.
- `.hero-sky`: lifted sky panel with two radial glows and a white-to-ice linear gradient. Good for hero sections and banners.
- `.cloud-a`, `.cloud-b`: soft round cloud glows.

### Faded giant backdrop word

This is the signature hero and banner element. Use a **solid opaque** accent color, one opacity on the whole word, and a vertical mask for the fade:

```css
.hero-backdrop-word {
  color: var(--accent);
  opacity: 0.3;
  -webkit-mask-image: linear-gradient(
    180deg,
    #000 0%,
    rgba(0, 0, 0, 0.27) 78%,
    rgba(0, 0, 0, 0.27) 100%
  );
  mask-image: linear-gradient(180deg, #000 0%, rgba(0, 0, 0, 0.27) 78%, rgba(0, 0, 0, 0.27) 100%);
}
```

- **Do not** use a semi-transparent text color such as `color-mix(..., transparent)`. Overlapping letter shapes stack their alpha and show darker seams. Opaque color plus group opacity fixes that.
- **Do not** add `text-shadow` or `drop-shadow`. The depth comes from the fade and from the subject placed in front of the word.
- Place the word centered behind the portrait or main object, with `pointer-events: none` and `aria-hidden="true"`.
- Site scale: Bricolage Grotesque, weight 800, uppercase, `font-stretch: 72%`, `clamp(4.5rem, 25vw, 20rem)`, line-height 0.8, tracking -0.055em.
- Pair with `.hero-portrait-halo`: a radial `--accent` glow at 26% behind the subject.

### Other gradient details

- **Footer wordmark:** `.footer-wordmark` uses a vertical `--paper`/`--ink` mix gradient clipped to text, from 30% paper at top to 4% paper at bottom. Use only on very large display text.
- **Name underline:** `.about-name` adds a left-to-right accent gradient underline at `0.13em` height.
- **Dark card:** `linear-gradient(135deg, #13294d 0%, #0b1a33 45%, #060e1c 100%)` with a soft sky-blue radial glare and a faint 18px dot grid. Useful for business cards or feature panels.
- **Shimmer:** a 90deg text gradient from `--muted-fg` to `--foreground` and back for loading labels. Keep animation subtle.

---

## 6. Shape, cards, and buttons

### Surfaces

- Cards: `--card` fill, 1px border at 70% of `--border`, radius `2rem` mobile and `2.5rem` on `sm+`.
- Shadows are long, soft, low-opacity, and tinted navy. Examples from the site:
  - `0 36px 70px -58px rgba(15, 35, 70, 0.35)`
  - `0 44px 85px -68px rgba(25, 23, 16, 0.4)`
  - `0 44px 85px -58px rgba(7, 11, 18, 0.75)` on dark panels.
- Hairline dividers use 1px `--border` at 70% to 80% opacity.
- Radius language: large cards 2rem to 2.5rem; compact action links 0.75rem; tags 0.375rem; primary buttons full pill; small icon circles full round. Do not turn every label into a pill.

### Primary pill button

A dark pill with a small circular arrow on the right. The circle has its own light fill and a subtle border:

```tsx
<a
  href="#"
  className="group inline-flex h-[3.25rem] items-center justify-center gap-3 rounded-full bg-foreground pl-6 pr-2.5 text-base font-semibold text-background transition-colors hover:bg-accent hover:text-white"
>
  Download CV
  <span
    aria-hidden="true"
    className="grid h-8 w-8 place-items-center rounded-full border border-foreground/20 bg-background text-base text-foreground transition-transform group-hover:translate-y-0.5"
  >
    ↓
  </span>
</a>
```

### Compact action link

Use this for secondary links and cards. It has a 12px radius, muted fill, border, and a small diagonal or left arrow SVG:

```tsx
const BASE =
  "group inline-flex w-fit items-center gap-2 rounded-xl border border-border/60 bg-muted/70 font-semibold tracking-[-0.01em] text-foreground shadow-[0_1px_0_rgba(15,23,42,0.03)] transition-all duration-200 hover:-translate-y-0.5 hover:border-accent hover:bg-accent hover:text-background active:translate-y-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent/40 focus-visible:ring-offset-2 focus-visible:ring-offset-background";
// Sizes: sm = "h-9 px-3.5 text-[13px]", md = "h-10 px-4 text-sm", lg = "h-11 px-5 text-sm".
```

`tokens.css` includes pure CSS versions as `.ds-action`, `.ds-btn-primary`, `.ds-btn-icon`, `.ds-tag`, `.ds-card`, and `.ds-eyebrow`.

### Tags and small marks

Tags: mono 11px uppercase, 0.08em tracking, `--tag-bg` fill, 1px `--border` at 80%, 0.375rem radius. Small diagonal diamond markers (`h-1.5 w-1.5 rotate-45 bg-accent`) and 32px to 56px hairlines are the preferred decorative marks.

---

## 7. Hero section recipe

The homepage hero combines the layers above:

1. Full-width container, max-width `1400px`, padding `1rem` mobile to `2rem` desktop.
2. Top meta row: tiny mono location label with a small accent pin icon, bottom hairline.
3. Desktop three-column stage:
   - Left: short accent rule plus mono eyebrow, name lockup in Bricolage + Anybody italic, short role line with company name bold.
   - Center: cutout portrait in front of the giant faded "Portfolio" word, with a soft radial halo behind. Use a real photo with transparent or clean background.
   - Right: concise description, availability line with a small accent dot, primary pill button, then small action links (Blog, Uses, Services) in mono or compact buttons.
4. Bottom stats row: three columns above a hairline, with mono uppercase labels and short values.
5. Background: `.hero-sky` or the page canvas, plus `.bg-dots` and ambient glows.

Keep hero copy short. The white space and the layered word are the visual idea. Do not cover them with extra badges or cards.

---

## 8. YouTube banner recipe

The banner uses the same visual system, without a portrait. The channel avatar already shows the face.

**Canvas and safety**

- Export size: `2048 × 1152` px PNG.
- YouTube's center safe area is `1235 × 338` px. Keep all text and important graphics inside that box.
- Keep content roughly within the center `1160 × 300` px so the desktop crop still has margin on top and bottom.

**Background**

- Base `#f4f8fd` with the `44px` dot grid from `tokens.css` at low opacity (`rgba(29, 79, 143, 0.15)`).
- Soft radial glows: light blue `rgba(142, 197, 255, 0.5)` top right, deeper blue `rgba(29, 79, 143, 0.17)` bottom left, and a white glow near the bottom center.
- Giant faded "Portfolio" word behind, Bricolage Grotesque 800, `wdth` 72, about `470px`, opacity `0.08`, with the vertical mask fade. Keep it subtle.

**Layout (centered, no portrait)**

- Eyebrow: Plex Mono 500, 17px, uppercase, tracking `0.17em`, `--accent`, with a 48px accent rule on both sides.
- Title lockup on one line: "Lou Vincent" in Bricolage 800 condensed uppercase, 128px, `--foreground`, plus "Baroro." in Anybody italic 800, 142px, `--accent`.
- Role line: Bricolage 500, 26px, `--muted-fg`, with "Syntaxure Labs" in weight 700 `--foreground`.
- Footer line: Plex Mono 500, 17px; `louvincentbaroro.me` in `--foreground`, a 5px `--accent` dot, and `Iloilo City, PH` in uppercase `--muted-fg`.
- Keep the composition centered with generous top and bottom padding. Do not add a photo frame if there is no portrait.

Current file in this repo: `public/lou-vincent-baroro-youtube-banner.png`.

For social posts and video thumbnails, you can reuse the same palette, fonts, dots, and glows. For a video thumbnail, use real frames from the video and keep the title readable at small size.

---

## 9. Motion

- Primary easing: `cubic-bezier(0.16, 1, 0.3, 1)`.
- Page intro rise: opacity 0 to 1 and `translateY(18px)` to 0 over `0.65s`; stagger with 0.06s, 0.12s, and 0.18s delays.
- Hover transitions: 200ms ease for links and buttons; tiny `-2px` lift and arrow nudge.
- Avoid constant decorative motion. Limit looping motion to a slow ticker, and pause it on hover.
- Always respect `prefers-reduced-motion: reduce`: remove animation and smooth scrolling.

---

## 10. Voice and guardrails

**Do**

- Write plainly and concretely. Short sentences. Active voice.
- Use title-style headings, sentence-case descriptions, and uppercase mono labels.
- Keep one accent word in italic. Let the rest of the headline stay strong and simple.
- Use real facts, real projects, and real numbers only.
- Use real text rendered with the actual fonts. Do not bake exact copy into AI-generated artwork.
- Use real photos of people, not logos or random faces, when identity matters.

**Do not**

- Do not add purple or multi-color mesh gradients, glassmorphism, neon glows, or generic SaaS cards.
- Do not put text shadows on the faded backdrop word or use transparent text color on it.
- Do not add pills, badges, or emoji icons for decoration.
- Do not use gradient text on long headings; reserve gradients for the oversized wordmark, the name underline, and similar display details.
- Do not invent metrics, clients, testimonials, stacks, or logos.
- Do not use em dashes in website copy.
- Do not use pure black in dark mode or pure white as the light page background; the tokens keep the palette soft.

**Accessibility**

- Keep body text at `--foreground` or `--muted-fg` on `--background` or `--card` for contrast.
- Every interactive element needs a visible `:focus-visible` ring: 2px `--accent`, 3px offset.
- Images need descriptive `alt` text. Decorative layers need `aria-hidden="true"`.
- Keep motion subtle and respect reduced-motion settings.

---

## 11. Source of truth in this repository

If the website changes, update `design-system/tokens.css` and this file to match.

- `src/app/globals.css`: original color tokens, dark mode, gradients, textures, prose styles, motion.
- `src/app/layout.tsx`: font setup with next/font.
- `src/components/Header.tsx`: hero layout and primary button.
- `src/components/HeroStage.tsx`: portrait and faded backdrop word.
- `src/components/Backdrop.tsx`: ambient blobs, dots, texture layers.
- `src/components/SectionHeading.tsx`: numbered mono kicker and heading pattern.
- `src/components/ActionLink.tsx`: compact action link variants.
- `src/components/Footer.tsx`: inverted footer, gradient wordmark, and texture.
- `public/lou-vincent-baroro-youtube-banner.png`: banner reference.
