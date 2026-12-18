# Review brief (shared by all reviewers)

## What you're reviewing
GroundWork (https://github.com/Perc1k/GroundWork, local copy at /home/claude/groundwork). A Claude Code foundation: personal skills (kickoff, retrofit, shop, craft), a curated catalog of third-party agent skills in six buckets (skills/shop/catalog.md, backed by research/ reports), a bootstrap.sh installer, a `newproject` command, a SessionStart hook with an optional "lean mode", and a global CLAUDE.md block.

The owner is a product designer who wants to **share this with colleagues** (likely engineers and designers at a large tech company, possibly on managed work laptops). The goal: a professional, trustworthy repo that a colleague can understand, adopt and fork in minutes. Target platform: macOS (bash 3.2 as /bin/bash, zsh as login shell), Claude Code CLI and VS Code extension.

## Rules
- You did NOT build this. Be a skeptical senior reviewer. Don't praise; find problems.
- **Do not modify /home/claude/groundwork.** If you need to run or change things, copy it first: `cp -r /home/claude/groundwork "$(mktemp -d)/gw"`. Use fake HOME folders (`HOME=$(mktemp -d)`) for any install test. Never touch the real ~/.claude.
- Verify claims by running things or reading sources. Mark each finding as VERIFIED (you reproduced or confirmed it) or SUSPECTED.
- Stay inside your lens; other reviewers cover the rest.

## Output
Write ONE file to the path given in your task:
1. **Verdict**: one line. Ready to share / ready after fixes / not ready.
2. **Findings**, ranked: BLOCKER, SHOULD-FIX, NICE-TO-HAVE. For each: title, file:line, evidence, concrete fix (exact text or code when short).
3. **What's genuinely good** (max 3 lines, so fixes don't break it).
Keep it under ~1200 words. Your final reply: verdict plus your top 3 findings, 5 lines max.
