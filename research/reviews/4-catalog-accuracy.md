# Review 4: Catalog accuracy and internal consistency

**Verdict:** Ready after fixes. Every skill name is real and every trigger label is correct. The remaining problems are provenance, missing dependencies, and a few claims that overstate the evidence.

Method: ran `npx -y skills add <repo> -l` for all 31 source repos, shallow-cloned each one, read the frontmatter of every catalog skill, grepped for links between skills, and checked the numbers against `research/`, the upstream sources and the Figma docs.

## BLOCKER

**B1. The pstack provenance is muddled across three sources, and the attribution is misleading.** VERIFIED
- catalog.md:28-29, bootstrap.sh:102-106: the core installs from `backnotprop/pstack`. That repo's README calls itself a "standalone mirror" of cursor/plugins/pstack, "Sponsored by Plannotator". Two of the five core skills are not the same as upstream: `create-verification-skill` and `maintain-verification-skill` were rewritten to write `<skills>/` rather than `.cursor/skills/`.
- README.md:42 and :89 credit and link Lauren Tan / `cursor/plugins`, but nothing installs from there.
- catalog.md:157 gives `poteto-mode` the source "cursor/plugins pstack". Upstream's copy is Cursor-only: it writes `.cursor/skills` paths and assumes `cursor-team-kit`.
- catalog.md:159 recommends a third source, `michael-denyer/pstack-claude`. That repo has "named policy forks", a Buy-Me-a-Coffee badge and 70 skills. It is never mentioned in `research/`, so it is unvetted.
- **Fix:** use one source, `backnotprop/pstack`, everywhere. Add a line: "Third-party mirror of cursor/plugins/pstack (Lauren Tan), maintained by backnotprop; adapted for non-Cursor harnesses." Credit both in the README. Delete the pstack-claude pack line, or vet it in research first.

**B2. The catalog's "every skill was vetted" claim is false for the global core.** VERIFIED
- catalog.md:3 says "Every skill here was read in full and held to the bar… The full reports… live in research/". skills/shop/SKILL.md:31 repeats this.
- RUBRIC.md:6-11 explicitly told the researchers *not* to re-propose the skills already in the catalog. Those are tdd, codebase-design, code-review, improve-codebase-architecture, diagnosing-bugs, prototype, handoff, grill-with-docs, the five superpowers skills, reframe/sharpen/unslop/poteto-mode, frontend-design and webapp-testing.
- None of these has an evidence entry in any report. They are also exactly what `bootstrap.sh --core` installs globally on colleagues' machines.
- **Fix:** add `research/0-core.md`, held to the same rubric. Or reword line 3: "Sections 1-6 were vetted in research/; section 0 and section 7 are the owner's picks, read in full but not benchmarked."

## SHOULD-FIX

**S1. Several skills are listed without the skills they need.** VERIFIED
- catalog.md:74 `improve-codebase-architecture` calls the Skill tool for `grilling` (SKILL.md:64). `grilling` is not global. Add: "Needs `grilling`."
- catalog.md:138 lists six evals skills, but `evals-start` routes to `generate-synthetic-data`, `build-review-interface` and `evaluate-rag` (evals-start SKILL.md:21-23). The "set" as listed has dead routes. Fix: list all nine, or use `-s '*'`.
- catalog.md:144 mattpocock `code-review` says to run `/setup-matt-pocock-skills` when no issue tracker is configured (line 13). Note this.
- catalog.md:157 `poteto-mode` needs `/setup-pstack`. That writes `~/.claude/rules/pstack-models.md`, which is global and outside the project. Add this as a flag.

**S2. `grilling` takes over kickoff's trigger.** VERIFIED
- `grilling` is auto-invoked and its description says "uses any 'grill' trigger phrases". kickoff/SKILL.md:3 also triggers on "grill me".
- Installing `grill-with-docs` (catalog.md:88) or `improve-codebase-architecture` puts `grilling` in the project. The two skills then compete, and `grilling` asks numbered rounds while kickoff asks one question at a time.
- This contradicts catalog.md:164 ("Interview: `kickoff`, not `grill-me`").
- **Fix:** add the conflict to "Pick one per job". Or install `grilling` with `--rename` (the skills CLI supports it).

**S3. Some "pick one" rules contradict the global core.** VERIFIED
- catalog.md:84 says to use agents-md "instead of claude-md-improver, not with it". But improver is installed globally (catalog.md:24), so a per-project "instead of" isn't possible.
- catalog.md:145 says `diagnosing-bugs` is an alternative to the global `systematic-debugging` and to "pick one". A per-project install of it gives two auto-invoked debugging skills.
- The whole-pack lines at catalog.md:159 conflict too. Superpowers brings `test-driven-development` and a second `systematic-debugging`. pstack ships its own `tdd`, which has the same name as the global mattpocock `tdd`.
- **Fix:** tell the user what to disable globally, or drop these as per-project options.

**S4. The Figma limit is wrong.** VERIFIED
- catalog.md:117 says "Lower Figma seats are capped at 6 tool calls a month".
- Figma's own [rate-limits page](https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/) says View and Collab seats get "Up to 20 per month" on every plan.
- **Fix:** "View/Collab seats: ~20 read calls a month (check Figma's rate-limits page)."

**S5. "~190 testable UI rules" counts lines, not rules.** VERIFIED
- catalog.md:26: `references/command.md` is 191 lines long and has about 104 bullet rules. research/5:31 says "about 190 lines".
- **Fix:** "~100 testable UI rules".

**S6. Evidence numbers are stated more strongly than the research supports.** VERIFIED
- README.md:38 says "95% eval impact". In research/2:15 that is tessl's *impact score* across 3 scenarios, not a 95% improvement. By the same scale, Emil's skill scores 99% for a 1.17x lift (research/5:40). Fix: "tessl impact score 95 (3 evals)", or drop it.
- README.md:40 gives "−18% median cost" with no caveat. Upstream EXPECTED-RESULTS says the same-day v5 run measured −10.0% (p=0.169), and "the skill's floor is ~−10%". research/4:18 adds "probably less on Opus at high effort". Fix: "−10 to −18% in JetBrains' Sonnet tests".

**S7. `iterate-pr` runs on its own but pushes code.** VERIFIED
- Its frontmatter has `disable-model-invocation: false`, so Claude can start it without the user typing it. It commits, pushes and posts GitHub replies.
- research/6:89 recommends "Keep it slash-only". catalog.md:143 doesn't say that it's auto.
- **Fix:** add "auto-invoked" to the bold flag.

**S8. The README's bucket highlights point at the wrong sections.** VERIFIED
- README.md:40-42 highlights claude-md-improver and domain-modeling under bucket 3, ast-grep outlines under 4, and the verification harness under 6. All of these live in catalog section 0, so a reader won't find them in sections 3, 4 or 6.
- README.md:41 leads bucket 5 with Impeccable, but the default install is frontend-design, and Impeccable carries a Snyk Fail.
- **Fix:** add "(global core)" after those items, and "(optional)" after Impeccable.

## NICE-TO-HAVE

- catalog.md:125: Emil's `prototype` collides with mattpocock's (the skills were checked: Emil's is slash-only, Matt's is auto). Suggest `--rename emil-prototype` rather than "never install both".
- catalog.md:85: research/2:49 *rejects* documentation-and-adrs, while research/3:43 includes it. Note the split decision.
- README.md:89 credits leave out pbakaus, anthropics/claude-plugins-official and backnotprop.
- skills/shop/SKILL.md:43 refers to the catalog's "read" list, which doesn't exist.
- catalog.md:138: the evals set alone uses 6 to 9 of /shop's 8-skill budget (shop SKILL.md:39). Say that it counts as one.

## Verified correct (don't break)

- All ~75 named skills exist under those exact names in their repos (`-l`). The `-p` flag is valid. The plugins `superpowers`, `mattpocock-skills`, `claude-md-management`, `session-report` and the four `*-lsp` plugins all exist in the claude-plugins-official marketplace. Every README link resolves.
- Every auto/slash label matches the frontmatter. The documented dependencies are right: tdd→codebase-design, grill-with-docs→grilling+domain-modeling, figma-generate-library→figma-use, formal pair→statechart.
- `hooks/lean-instruction.md` is byte-identical to upstream @0f7b2df, and its sha256 matches the header. Spot checks also match: 70 React rules, 678 lines for emil-design-eng, find-polluter.sh, `stripe sandbox create`, `npx auth@latest`.
