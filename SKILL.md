---
name: vibegate
description: "Use before commit/push to block secrets and risky code."
version: 1.0.1
author: the author
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [security, pre-commit, secrets, owasp, vibe-coding]
    related_skills: [web-app-security-hardening, requesting-code-review, public-repo-documentation]
---

# Vibegate

Automated security gate for apps built with AI coding assistants. Runnable
scanner + git hooks + this skill wrapper.

## When to Use

- Committing or pushing any code, especially "vibe-coded" apps
- Setting up a repo's security baseline (install the hooks once)
- Reviewing whether a change introduces a secret or a risky pattern

## Install in a repo

```sh
/path/to/vibegate/install.sh          # into current repo
/path/to/vibegate/install.sh ~/src/ap # into another repo
```

## Run manually

```sh
vibegate --staged     # staged files (fast)
vibegate --all        # whole tree
vibegate --history    # tree + git history secrets (before push)
vibegate --strict     # warnings fail too
vibegate --all --no-color  # plain output for logs/CI
```

Exit codes: 0 clean, 1 block-level finding (or warnings under `--strict`), 2 usage/git error.

## What blocks a commit

Secrets: AWS/OpenAI/GitHub/Slack/Google tokens, private keys (redacted in
output). Repo hygiene: tracked `.env`, key files. History: `.env` or a secret in
any past commit.

## What warns

Hardcoded credentials, JWT literals, data/log/large files, `.gitignore` gaps.
Code sinks: `eval`, `exec`, `os.system`, `shell=True`, `innerHTML`,
`dangerouslySetInnerHTML`, `v-html`, `document.write`, `verify=False`,
`rejectUnauthorized:false`, `curl -k`, weak hashes (md5/sha1), debug on, CORS
wildcard, SQL string concatenation, plain-http targets.

## Rules of thumb (the "why")

- **Revoke, don't rewrite.** A secret in git history survives `git rebase` and
  lives in forks. Rotate the credential — that is the only real fix.
- **A hook is a floor, not a ceiling.** It catches mechanical issues; it cannot
  see auth logic, IDOR or business-logic flaws. Pair with
  `web-app-security-hardening` for the runtime checklist.
- **Exclude deliberately, not conveniently.** Every `.vibegateignore` line is a hole;
  keep it to fixtures and generated files.

## Pitfalls

- `--staged` scans the index snapshot (what gets committed), not the working
  tree: `git add` first, or run `--all`.
- `--history` blocks every push while an old secret stays in history, even
  after rotation; exclude its path in `.vibegateignore` once revoked.
- Pre-push runs `--history` only (tracked tree + history); `--all` also gates
  untracked files a push never sends — use it in CI/manual runs.
- Installed copy of this skill drifts from the repo: rerun `install.sh` after
  editing the repo's `SKILL.md`.
- Changing the scanner itself (rules, modes, tests): follow
  `references/maintaining-the-scanner.md`.
- The generic-credential rule is intentionally broad and can warn on
  placeholders — `.vibegateignore` or `--strict` off for noisy files.
- Hooks are client-side and can be skipped with `--no-verify`; CI running
  `vibegate --all` is the enforcement that sticks.
- `--staged` reads the index via `git checkout-index`, not the working tree —
  content you forgot to `git add` is not scanned.
- Newline-in-filename is unsupported (line-based file lists); exotic names
  are skipped rather than scanned wrong.

## Verify
1. `bash -n /path/to/vibegate/{bin/vibegate,install.sh,hooks/pre-commit,hooks/pre-push}` exits 0.
2. `/path/to/vibegate/test/run.sh` passes the scanner and hook tests.
3. In the target repo: `test -x "$(git rev-parse --git-path hooks/pre-commit)" && grep -q vibegate "$(git rev-parse --git-path hooks/pre-commit)"`.
4. `git -C <repo> check-ignore -q .env && git -C <repo> check-ignore -q credentials.json`.
