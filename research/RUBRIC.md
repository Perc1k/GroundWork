# Shared brief for every research agent

## Context
GroundWork (github.com/Perc1k/GroundWork) is a personal Claude Code foundation. At project start, a /shop skill picks a small, vetted loadout of agent skills (Agent Skills format: skills/<name>/SKILL.md) from a curated catalog. We are building that catalog bucket by bucket. Owner: a senior product designer who vibe-codes serious side projects and wants elite, no-slop code.

Already in the catalog (don't re-propose unless you find something clearly better):
- mattpocock/skills: tdd, codebase-design, code-review, improve-codebase-architecture, diagnosing-bugs, prototype, handoff, grill-with-docs
- obra/superpowers: systematic-debugging, verification-before-completion, writing-plans, subagent-driven-development, using-git-worktrees, test-driven-development
- backnotprop/pstack (Lauren Tan / poteto): reframe, sharpen, unslop, poteto-mode
- anthropics/skills: frontend-design, webapp-testing
- GroundWork's own: kickoff, shop, craft

## The bar (be ruthless; most candidates should fail)
A skill is INCLUDED only if it clears ALL of these:
1. Proven author: a recognized practitioner or org (framework/library maintainers, well-known engineers, Anthropic, Vercel, Stripe, Cloudflare, GitHub, etc.) OR an exceptional track record visible in the repo. Anonymous content farms and "1000 skills" mega-dumps fail.
2. Real evidence: meaningful adoption (installs on skills.sh, stars, use in serious repos), quality scores (tessl.io registry), evals, or endorsements by credible engineers. SEO listicles alone are NOT evidence.
3. You read the actual SKILL.md (raw.githubusercontent.com) and it is specific, actionable, opinionated, and ideally has a verification/feedback step. Generic "follow best practices" fluff fails.
4. Safe: no instructions to skip confirmations, no unexplained network calls, credential access, or writes outside the project. Note any scripts it ships and what they do.
5. Works in Claude Code (SKILL.md format), maintained within roughly the last 6 months.
6. Adds something the existing catalog doesn't already cover.

## Method
- Search widely: skills.sh, tessl.io registry, Skillselion, GitHub search, official repos of major frameworks/companies, posts by respected engineers (Dec 2026 is now). Use WebSearch and WebFetch. You cannot browse GitHub UI pages reliably; fetch raw files.
- Read every finalist's SKILL.md before rating it. Never rate a skill you didn't read.
- Prefer depth over breadth: 10 well-read candidates beat 40 skimmed ones.

## Output
Write ONE markdown file to the path given in your task, with:
1. **Include: core** (max 4): skills worth installing globally for almost every project.
2. **Include: situational** (max 8): great when the project needs them; say exactly when.
For each included skill: name | repo + path | author & why they're credible | evidence (numbers with source) | what it does in 2 lines | trigger (auto or slash-only: check disable-model-invocation) | dependencies on other skills | safety notes | exact install command: `npx -y skills add <owner/repo> -s <skill> -a claude-code -y` (confirm the skill name exists via `npx -y skills add <owner/repo> -l` in Bash if possible).
3. **Watchlist** (promising but not yet proven), one line each.
4. **Rejected** notable candidates, one line each with the reason (this matters: it shows the bar).
5. **Overlaps** with the existing catalog or with each other.
Keep it under ~1500 words. Your final reply to me: 5 lines max summarizing the includes and the file path.
