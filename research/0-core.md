# Bucket 0: the global core

The core is what `bootstrap.sh --core` installs on every project. Unlike buckets 1 to 6, these weren't found by a research agent. They were picked first, then read in full and checked against the same bar in `RUBRIC.md`, and re-checked by the December 2026 independent review (`reviews/`). Every entry is pinned to the commit that was read, in `skills.lock`.

| Skill | Author (why credible) | What was checked | Risks found |
|---|---|---|---|
| tdd | Matt Pocock (Total TypeScript; skills repo with the most installs on skills.sh) | Full SKILL.md plus `tests.md`, `mocking.md`. Agrees test seams with the user before writing tests; one seam per cycle. | None. Depends on `codebase-design`; mentions `code-review`. |
| codebase-design | Matt Pocock | Full SKILL.md plus `DEEPENING.md`, `DESIGN-IT-TWICE.md`. Deep modules, seams, deletion test. | None. `DESIGN-IT-TWICE` may spawn parallel subagents. |
| domain-modeling | Matt Pocock | Full SKILL.md plus format files. Writes only `GLOSSARY.md` and `docs/adr/`. | skills.sh shows a Snyk Fail; the skill is markdown plus a display-name YAML with no scripts or network, so it reads as a false positive. |
| systematic-debugging | Jesse Vincent (Superpowers, 1M+ plugin installs) | Full SKILL.md plus companions. Root cause before fixes; stop after three failed fixes. | Example commands mention macOS keychain tools (illustration only). Ships `find-polluter.sh`, which runs `npm test` per file. |
| verification-before-completion | Jesse Vincent | Full SKILL.md. Run the proving command and read its output before any success claim. | None. |
| claude-md-improver | Anthropic (claude-plugins-official) | Full SKILL.md. Report first, edits CLAUDE.md files only after approval. tessl quality 92%. | Leans toward adding content; kickoff and retrofit give it a line budget. |
| frontend-design | Anthropic | Full SKILL.md. Asks to confirm subject and audience; token system before build. | None. |
| web-design-guidelines | Vercel design engineering | Full SKILL.md plus rules file (about 100 rules in a 191-line file). Explicitly forbids fetching rules from the network. | None. All three skills.sh audits pass. |
| emil-design-eng | Emil Kowalski (Sonner, Vaul, animations.dev) | Full SKILL.md (678 lines). tessl impact score 99 (1.17x across 3 evals). | Long; costs context when it loads. |
| reframe, sharpen, unslop | Lauren Tan (pstack, Cursor) | Full SKILL.md for each. All slash-only (`disable-model-invocation: true`). | reframe opens cited links to confirm terms (network). |
| create-verification-skill, maintain-verification-skill | Lauren Tan, via the backnotprop/pstack mirror | Full SKILL.md. Must run the generated harness end to end before handing over; maintain ships at most one PR of proven fixes and never edits product code. | Installed from a sponsored mirror because the official copies hard-code `.cursor/skills` paths. Pinned to a reviewed commit. |
| ast-grep-outline | ast-grep maintainers | Full SKILL.md. Prose only. | Needs the `ast-grep` CLI. No paired A/B test yet; a spot check showed outlines at 2 to 9% of file size. |
| impeccable (optional swap) | Paul Bakaus (jQuery UI, ex-Google Chrome DevRel) | See `5-design-frontend.md` and `reviews/2-security.md`. | Downloads a native engine; can write hooks; live mode injects a localhost script; Snyk Fail. Opt-in only. |
