# page-publisher

Universal landing-page publisher: each page is **one YAML file**, built to plain static HTML with [Astro](https://astro.build) + Tailwind, deployable to **any** hosting provider. No lock-in — the output is just a `dist/` folder of HTML/CSS.

```
content/pages/*.yaml   →   npm run build   →   dist/   →   any provider
```

## Quick start

```bash
npm install
npm run dev        # preview at localhost:4321
npm run build      # static output in dist/
```

Example pages included (one per use case):

| File | Use case | URL path |
|---|---|---|
| `content/pages/index.yaml` | Waitlist / coming soon | `/` |
| `content/pages/saas.yaml` | SaaS launch + pricing | `/saas` |
| `content/pages/leadgen.yaml` | Lead-gen / service business | `/leadgen` |
| `content/pages/event.yaml` | Event / conference + tickets | `/event` |

## Creating a page

Add a YAML file to `content/pages/`. The filename becomes the URL path (or set `slug:` explicitly; `slug: index` = site root). A page is a list of sections rendered top to bottom:

```yaml
slug: my-page
title: Page <title> and og:title
description: Meta description
brand:
  name: Acme            # shown in nav/footer
theme:
  accent: "#7c3aed"     # any CSS color
  dark: true            # optional dark palette
sections:
  - type: hero
    headline: ...
  - type: features
    items: [...]
  - type: footer
```

### Section types

| Type | Purpose | Key fields |
|---|---|---|
| `nav` | Header bar | `links[{label,href}]`, `cta{label,href}` |
| `hero` | Above the fold | `badge`, `headline`, `subheadline`, `meta[]` (event date/place lines), `cta`, `secondaryCta`, `form`, `bullets[]` |
| `features` | Benefit grid | `heading`, `subheading`, `columns` (2\|3), `items[{icon,title,text}]` (icon = emoji) |
| `steps` | How it works / agenda | `heading`, `items[{label,title,text}]` (`label` overrides the number, e.g. a time) |
| `stats` | Number row | `items[{value,label}]` |
| `pricing` | Plan cards | `heading`, `plans[{name,price,period,description,features[],cta,highlight}]` |
| `testimonials` | Quote cards | `heading`, `items[{quote,name,role}]` |
| `faq` | Accordion | `heading`, `items[{q,a}]` |
| `cta` | Closing banner | `heading`, `text`, `cta` and/or `form` |
| `footer` | Footer | `note`, `links[]` |

`form` fields (`hero` and `cta`): `placeholder`, `buttonLabel`, `note`, and `action` — the POST endpoint. For static hosting use a form service ([Web3Forms](https://web3forms.com), [Formspark](https://formspark.io), [Formspree](https://formspree.io)) or your own endpoint; without `action` the form is inert.

Adding a section type = one `.astro` file in `src/components/sections/` + one line in the registry in `src/pages/[...slug].astro`. Unknown types fail the build with a clear error.

## Deploying

The build is provider-agnostic. Three targets are wired up:

### Cloudflare Workers Static Assets (recommended default)
Unlimited free static requests; best free tier of any provider.
```bash
npx wrangler login      # once
npm run deploy:cloudflare
```
Custom domain: Cloudflare dashboard → your Worker → Settings → Domains & Routes (domain must be on Cloudflare DNS; SSL automatic).

### Netlify
Pure-API deploy, no CLI — `deploy/netlify.sh` zips `dist/` and uploads it.
```bash
export NETLIFY_AUTH_TOKEN=...   # app.netlify.com/user/applications
npm run deploy:netlify          # creates a site; prints NETLIFY_SITE_ID to reuse
```
Custom domain: site settings → Domain management (SSL automatic). Note: the free plan is credit-metered since 2025.

### GitHub Pages
Push to `main` — `.github/workflows/deploy-pages.yml` builds and deploys (enable once: repo Settings → Pages → Source → GitHub Actions). For a project site under `/<repo>/`, set `ASTRO_BASE=/<repo>` in the workflow.

### Vercel
```bash
npm run deploy:vercel   # needs `npx vercel login` once
```
⚠️ Vercel's free Hobby tier prohibits commercial use.

### Anything else
`dist/` is plain static files — S3+CloudFront, Firebase Hosting (`firebase deploy`), Render, Surge (`npx surge dist`), or any web server.

## Custom domains, generally

- Cheapest robust setup: register the domain anywhere, put DNS on **Cloudflare** (free), point it at whichever provider hosts the page. SSL is automatic on all providers above.
- One repo = one site by default. For separate pages on separate domains, either use path-based pages on one domain, or duplicate the repo / build per-page (`content/pages/` with a single file) and deploy each to its own provider project.
