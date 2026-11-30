# taste-skill-plugin

Third-party skills, repackaged as a Claude plugin marketplace so they can be added in Claude under Customize → Plugins → Add marketplace. Each plugin lives in its own folder with its own `plugin.json`.

| Plugin | Folder | Upstream | Skills |
|---|---|---|---|
| `taste-skill` | `plugin/` | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | design-taste-frontend |
| `imagegen-skills` | `imagegen/` | [Leonxlnx/imagegen-skills](https://github.com/Leonxlnx/imagegen-skills) | imagegen-frontend-web, imagegen-frontend-mobile, brandkit, image-to-code |
| `img2threejs` | `img2threejs/` | [img2threejs/img2threejs](https://github.com/img2threejs/img2threejs) (latest stable release) | img2threejs |
| `web-design-guidelines` | `web-design-guidelines/` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills/tree/main/skills/web-design-guidelines) | web-design-guidelines |
| `rampstack-brand` | `brand/` | [rampstackco/claude-skills](https://github.com/rampstackco/claude-skills) (selected skills) | brand-discovery, brand-ideation, brand-archetype-system, brand-identity, logo-design, brand-style-guide, brand-voice |
| `awwwards` | `awwwards/` | [juliobsz/skills](https://github.com/juliobsz/skills) | awwwards |
| `jury` | `jury/` | [juliobsz/skills](https://github.com/juliobsz/skills) | jury |
| `site-clone` | `site-clone/` | [cth9191/site-clone](https://github.com/cth9191/site-clone) | clone-site, dom-clone, remix-site, shader-extract |
| `oil-motion` | `oil-motion/` | [oil-oil/oil-motion](https://github.com/oil-oil/oil-motion) | oil-motion |

Skill content belongs to its authors: taste-skill and imagegen-skills by Leonxlnx (MIT, see `LICENSE` and `imagegen/LICENSE`), img2threejs by img2threejs (Apache-2.0, see `img2threejs/LICENSE`), web-design-guidelines by Vercel (MIT, as stated in the vercel-labs/agent-skills README), brand skills by RampStack (MIT, see `brand/LICENSE`), awwwards and jury by juliobsz (MIT, see `awwwards/LICENSE` and `jury/LICENSE`), site-clone by Chase Hannegan (MIT, see `site-clone/LICENSE`), oil-motion by Lin Zhihuang (MIT, see `oil-motion/LICENSE`). Nothing in the skills is changed.

## Updates

A GitHub Action (`.github/workflows/sync-upstream.yml`) runs daily, copies the latest skills from the upstream repositories (for img2threejs, the newest stable `vX.Y.Z` release tag; awwwards, jury, site-clone and oil-motion have no upstream versions, so theirs is built from the upstream commit time and hash), updates the versions and commits only when something changed. Each upstream is synced on its own: if one fails, its half-finished changes are rolled back, the others are still committed, and the run is marked as failed so GitHub reports it. It can also be run by hand from the Actions tab. The `.upstream-commit*` files record where each plugin's content came from.

## Install

- Claude (chat and Claude Code via account sync): Customize → Plugins → Add → Add marketplace → `FastCut/taste-skill-plugin`, with Sync automatically on, then install the plugins.
- Claude Code CLI: `/plugin marketplace add FastCut/taste-skill-plugin`, then `/plugin install taste-skill@taste-skill-plugin`, `/plugin install imagegen-skills@taste-skill-plugin`, `/plugin install img2threejs@taste-skill-plugin`, `/plugin install web-design-guidelines@taste-skill-plugin`, `/plugin install rampstack-brand@taste-skill-plugin`, `/plugin install awwwards@taste-skill-plugin`, `/plugin install jury@taste-skill-plugin`, `/plugin install site-clone@taste-skill-plugin` and `/plugin install oil-motion@taste-skill-plugin`. img2threejs needs Python 3.10+ (stdlib only) on the machine that runs it; awwwards and jury need Node 20+ and install Playwright and axe-core when they first need them; site-clone needs Node 18+ and a browser the session can drive (Playwright or a Chrome MCP).
