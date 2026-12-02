# Vibegate

A pre-commit / pre-push security gate for apps built fast with AI coding
assistants ("vibe coding"). Pure POSIX `sh` + `grep`, no dependencies, no
configuration required.

It catches the mistakes that ship most often: secrets committed to the repo,
`eval`/`shell=True`/`innerHTML` sinks, TLS verification turned off, SQL built by
string concatenation, debug left on, CORS wildcards — plus repo hygiene (`.env`
tracked, key material, `.gitignore` gaps) and a git-history secret scan before
push.

## Install

```sh
git clone https://github.com/<owner>/vibegate
cd your-project
/path/to/vibegate/install.sh
```

That copies `vibegate`, `pre-commit` and `pre-push` into `.git/hooks/` (it refuses
to overwrite existing non-Vibegate hooks). If a skills
directory exists (`~/.hermes/skills` or `~/.claude/skills`), `SKILL.md` is
installed there too.

### Or via the pre-commit framework

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/<owner>/vibegate
    rev: v1.0.1
    hooks:
      - id: vibegate
      - id: vibegate-history
        stages: [pre-push]
```

## Usage

```sh
vibegate --staged     # staged files only (pre-commit)
vibegate --all        # whole working tree incl. untracked (CI / manual)
vibegate --history    # tracked tree + git history secret scan (pre-push)
vibegate --strict     # treat warnings as failures
```

Exit `0` clean, `1` on a block-level finding, `2` on usage/git error.

## What it checks

Secrets (block): AWS keys, OpenAI/anthropic-style keys, GitHub/Slack/Google
tokens, private key blocks. Matched secrets are redacted in the output.
Credentials (warn): JWT literals, hardcoded password/secret/token assignments.
Code sinks (warn): `eval`, `exec`, `os.system`, `shell=True`, `innerHTML`,
`dangerouslySetInnerHTML`, `v-html`, `document.write`, `verify=False`,
`rejectUnauthorized:false`, `curl -k`, weak hashes, debug on, CORS wildcard,
SQL concatenation, plain-http targets.
Hygiene: tracked `.env`/key/data/log files, files over 5 MB, missing
`.gitignore` entries.
History: `.env` ever committed, secrets present in past commits.

Add exclusions in `.vibegateignore`: shell glob patterns, one per line, matched
against the repo-relative path (`*` also crosses `/`, so `*.md` hits every dir).

## Why the history scan matters

Deleting a commit does not delete a leaked secret: the blob stays reachable in
the object database, in reflogs, and in every fork. The only real fix is to
revoke and rotate the credential.

## Files

```
bin/vibegate                   the scanner
hooks/pre-commit          staged-file gate
hooks/pre-push            full-tree + history gate
install.sh                installer
test/run.sh               self-check (fixtures good/bad)
SKILL.md                  agent skill wrapper
```

## Test

```sh
sh test/run.sh
```

## Authorship

Maintained by the author. Distilled from a public pre-launch security checklist
for AI-assisted ("vibe") coding, extended with OWASP-style additions.

## License

MIT — see LICENSE.
