---
name: secure-vibe-coded
description: "Use before commit/push to block secrets and risky code."
version: 1.0.0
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
```

## What blocks a commit

Secrets: AWS/OpenAI/GitHub/Slack/Google tokens, private keys, hardcoded
credentials, JWTs. Repo hygiene: tracked `.env`, key/data/log files, `.gitignore`
gaps.

## What warns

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

- `--staged` only sees staged content: `git add` first, or run `--all`.
- The generic-credential rule is intentionally broad and can warn on
  placeholders — `.vibegateignore` or `--strict` off for noisy files.
- Hooks are client-side and can be skipped with `--no-verify`; CI running
  `vibegate --all` is the enforcement that sticks.
