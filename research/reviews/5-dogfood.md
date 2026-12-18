# 5. Dogfood review: GroundWork run end to end

**Verdict: ready after fixes.** The install path works. Kickoff → shop → setup gets its own steps in the wrong order, and retrofit leaves behind a CLAUDE.md that the global rules then argue with.

Test setup: copied the repo, ran `bootstrap.sh --core --hook` in a fake HOME (41 s; 14/15 core skills installed, ast-grep correctly skipped). Ran retrofit and shop by hand against `vercel/ai-chatbot` (`--depth 30`): Next 16.2.10, React 19, Drizzle + Postgres, Auth.js beta, shadcn, Playwright e2e, LLM feature. Installed a loadout with the exact `-p` command from shop. Ran the hook in 6 folders. Walked through kickoff for "a habit tracker web app", including real scaffolds.

---

## BLOCKER

### B1. Kickoff's order breaks scaffolding, and shop runs before the files it writes into exist
`skills/kickoff/SKILL.md` steps 3–5, `skills/shop/SKILL.md:13,55-58`
- **Evidence (VERIFIED):** By step 5, kickoff has already written `PROJECT_BRIEF.md`, `CLAUDE.md`, `DESIGN.md`, `.claude/skills/` and `skills-lock.json`. Then:
  - `npx create-next-app@latest . --yes` **refuses**: "contains files that could conflict: CLAUDE.md DESIGN.md PROJECT_BRIEF.md skills-lock.json".
  - `npm create vite@latest .` cancels. `create-vite` has `--overwrite` ("remove existing files"), so an agent trying to get past the refusal could delete the brief.
- Kickoff never says when or how to scaffold. It only says "set them up as part of the first slice".
- Shop step 1 says to detect the stack "from the files, not guesses". During kickoff there are no files yet.
- Shop step 6 fills "Skills for this project" in a `CLAUDE.md` that kickoff only writes in step 5, and commits before kickoff's "first commit".
- **Fix:**
  - Swap steps 4 and 5. Write `CLAUDE.md` first, then shop.
  - Add to step 5: "Scaffold into a temp subfolder (`npx create-next-app@latest .scaffold --yes`), then move its files up. Never pass `--overwrite`/`--force` to a scaffolder."
  - In shop step 1: "During kickoff, take the stack from the brief's Stack table."

## SHOULD-FIX

### S1. The global rules nag for /kickoff in every existing repo, including right after /retrofit
`CLAUDE.global.md:4-5`, `skills/retrofit/SKILL.md:37`
- **Evidence:** The first rule reads "New or empty project, **or no `PROJECT_BRIEF.md`**: offer `/kickoff` before writing any code". Retrofit says "Don't write `PROJECT_BRIEF.md` unless the user wants one". So a retrofitted repo still matches the kickoff rule, and so does every work repo a colleague opens.
- The rule's text is VERIFIED; the nagging behaviour is SUSPECTED. "Offer /retrofit once" has no memory between sessions.
- **Fix:** "Empty or near-empty folder: offer /kickoff. Existing codebase: never offer /kickoff. If it has no CLAUDE.md, offer /retrofit once per session."

### S2. Retrofit writes a team-shared CLAUDE.md that points at files and skills that don't exist
`skills/retrofit/SKILL.md:35`, `skills/kickoff/claude-project-template.md:3,20,26`
- **Evidence (VERIFIED):** The template says "Read `PROJECT_BRIEF.md`…", "Craft rules: see the `craft` skill" and "Decision log in `PROJECT_BRIEF.md`". In retrofit, none of these exist for teammates: there's no brief, and `craft` is a personal global skill.
- Shop step 6 also says to fill "Skills loadout in PROJECT_BRIEF.md", which doesn't exist here, so it's unclear whether to create it or skip it.
- **Fix:** In retrofit, drop the brief and craft lines unless those files exist, and keep decisions in the CLAUDE.md "Decisions" section. Shop: "skip if no brief".

### S3. The Next.js codemod instruction stalls, then bloats CLAUDE.md
`skills/retrofit/SKILL.md:31`, `kickoff/SKILL.md` step 5, `catalog.md:43`
- **Evidence (VERIFIED):**
  - Run as written, `npx @next/codemod@canary agents-md` opens an interactive "Next.js version ›" prompt and writes nothing.
  - With `--version 16.2.10 --output CLAUDE.md` it writes an **8.7 KB** single-line index into CLAUDE.md, plus `.next-docs/`. That clashes with the "under 80 lines" rule.
  - `create-next-app` now writes only `AGENTS.md`, which neither skill tells the agent to import.
- **Fix:** `npx @next/codemod@canary agents-md --version <from package.json> --output AGENTS.md`, then put `@AGENTS.md` as line 1 of CLAUDE.md. Kickoff and retrofit should both say: "If AGENTS.md exists, import it; don't duplicate it."

### S4. The evals suite is incomplete and alone uses most of the 8-skill cap
`catalog.md:139`, `shop/SKILL.md:41`
- **Evidence (VERIFIED):** The upstream repo has 9 skills; the catalog lists 6. The installed `evals-start` (lines 21-23) and `eval-audit` (lines 42, 124, 140, 161) send the agent to `generate-synthetic-data`, `build-review-interface` and `evaluate-rag`, which aren't installed.
- "Install as a set" (6) plus 4 obvious picks for this app = 10, more than the 8 cap.
- **Fix:** List all 9 (or say which routes to drop), and state that one suite counts as one loadout slot.

### S5. Shop commits about 1.1 MB of vendored files into someone else's repo, on whatever branch is checked out
`shop/SKILL.md:58`
- **Evidence (VERIFIED):** The loadout copied about 150 files (1.1 MB) into `.claude/skills/` and created `skills-lock.json`. Shop doesn't mention the lockfile. Then it says "Commit the change". In the test app that would hit the husky/lint-staged pre-commit (`corepack pnpm run fix`) and land on `main`.
- **Fix:** "In an existing repo, ask which branch first. Commit `.claude/skills/` and `skills-lock.json` together, and tell teammates `npx skills install` restores them."

### S6. Registry search fails silently
`shop/SKILL.md:35`
- **Evidence (VERIFIED in this sandbox, where skills.sh is blocked):** `npx skills find react` printed "No skills found for "react"" and exited 0. Installs also finished with no security-audit output. On a corporate proxy, the agent would read that as "nothing exists".
- **Fix:** "If a broad query like `react` returns nothing, the registry is unreachable. Say so and skip this aisle. Don't conclude nothing exists."

### S7. Aisle 2 ("your own GitHub") is vague and can use the wrong account
`shop/SKILL.md:34`
- **Evidence:**
  - `gh repo list --limit 100` returns only names, so the agent has to probe up to 100 repos one by one to find skill folders.
  - On a work laptop `gh` is often signed into the work account. That breaks the global rule to check `gh api user` before GitHub actions.
  - Nothing says what to do if `gh` is missing or signed out.
- **Fix:** One call: `gh search code --owner "$(gh api user -q .login)" --filename SKILL.md`. Skip this aisle, and say so, if `gh` fails or the login isn't the user's personal one.

### S8. Retrofit doesn't read other agents' rule files
`retrofit/SKILL.md:15`
- **Evidence (VERIFIED):** The test app's only agent guidance was `.cursor/rules/ultracite.mdc` (332 lines, `alwaysApply`). Retrofit's read list skips it.
- **Fix:** Add `.cursor/rules/`, `.github/copilot-instructions.md` and `.windsurfrules` to step 1.

## NICE-TO-HAVE

- **Hook (VERIFIED):**
  - It correctly stays silent on resume, in HOME and in the cloned app.
  - It does nudge /kickoff in any non-git folder with 25 files or fewer (a Downloads-style folder with 10 PDFs triggered it).
  - It says nothing in an existing repo with no CLAUDE.md, so /retrofit is only ever offered through the global CLAUDE.md.
  - Fix: require a `.git` folder or an empty folder before nudging.
- **Kickoff (VERIFIED):** Step 5 says "suggest typescript-lsp" but neither it nor the catalog gives the install command. Fix: `/plugin install typescript-lsp@claude-plugins-official`.
- **Kickoff:** Step 6 says to build the slice after the go-ahead, but "Finish" says summarize and stop. Pick one.
- **`/tdd` (VERIFIED):** The installed skill refers to a `code-review` skill that isn't in the global core.
- **Bootstrap message (VERIFIED):** `bootstrap.sh` prints "hook added (backup: settings.json.bak)" on a first run, but no backup is made because there was no settings.json. Print it only when `[ -f "$settings.bak" ]`.
- **Drizzle repos:** Add a catalog note that the Supabase Postgres rules should be applied through `schema.ts` + `drizzle-kit generate`, not hand-written SQL migrations.

## Questions I'd ask the user during retrofit (my picks marked)

1. "What's bugging you most?"
   - **(Recommended) I can't prove changes locally: e2e needs live Postgres/Redis/Blob**
   - Auth/ownership bugs (the last 5 fix commits are all ownership checks)
   - UI polish
   - Agent ignores lint rules
2. "Run Next's agents-md codemod?" **Yes, into AGENTS.md** (see S3).
3. Loadout:
   - **Picked:** vercel-react-best-practices, supabase-postgres-best-practices, security-review, playwright-cli, evals suite.
   - **Rejected:** shadcn (bold flag: runs `npx shadcn@latest` on every load), api-and-interface-design.
   - **Not skills:** typescript-lsp, codemod.
4. Proof loop: propose a `typecheck` script (none exists) and `/create-verification-skill`.

## What's genuinely good
- `bootstrap.sh` is quick and safe to re-run: about 41 s, the hook merge doesn't duplicate on re-run, and the CLAUDE.md block is replaced in place with a backup.
- Shop's `npx -y skills add … -p -a claude-code -y` and `skills remove` worked exactly as written, even in an empty folder.
- The hook's source/HOME/no-stdin handling is correct, and lean mode re-injects correctly on `compact`.
