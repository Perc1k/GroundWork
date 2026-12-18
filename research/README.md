# Research

The evidence behind `skills/shop/catalog.md`.

## How this was made

These reports were produced with AI agents (Claude) in December 2026 and checked by the maintainer. Each research agent worked to the same written bar, `RUBRIC.md`: proven author, real evidence, the skill's instructions read in full, safe, maintained, and adding something new. The reviews in `reviews/` were done by separate agents that hadn't seen the work being built, each through one lens, under `reviews/BRIEF.md`.

What that means for you:

- **What was read is stated.** Each report says how skills were checked (for example, SKILL.md read from a fresh clone, names confirmed with `npx skills add -l`). Claims marked VERIFIED in the reviews were reproduced; SUSPECTED ones weren't.
- **Numbers are cited, not re-measured.** Install counts, stars, audit results and benchmark figures come from public registries (skills.sh, tessl.io) and the tools' own published results. Several reports note where those numbers are weak, such as bulk installs inflating counts or a study run by a tool's own author.
- **Judgment calls are visible.** Every report lists what was rejected and why, so you can disagree with the bar, not just the result.

If you find a claim that's wrong or out of date, please open an issue or a pull request (see `CONTRIBUTING.md`).

## Reports

| File | Covers |
|---|---|
| `RUBRIC.md` | The bar every candidate was held to |
| `0-core.md` | The global core that `bootstrap.sh --core` installs |
| `1-code-craft.md` | Language and framework skills |
| `2-architecture-backend.md` | API design, data, security, services |
| `3-mapping-context.md` | Code maps, feature maps, keeping projects context-aware |
| `4-token-efficiency.md` | What actually saves tokens (most tools didn't) |
| `5-design-frontend.md` | Design systems, UI craft, accessibility |
| `6-validation-loops.md` | Verification loops |
| `7-gstack.md` | Garry Tan's gstack |
| `8-verification-stages.md` | Verification by stage, after Cindy Sridharan's taxonomy |
| `9-final-sweep.md` | Last pass over forums, lists and registries |
| `10-security-audit.md` | Security audit of every pinned skill and the installer |
| `11-context-native.md` | Claude Code's own context and memory features, checked against current docs |
| `12-context-external.md` | Docs indexes, code maps, drift and context-rot evidence |
| `13-workflow-learning.md` | Learning a user's workflow: signals, evaluation, discovery, privacy |
| `reviews/` | Independent review of GroundWork itself |
