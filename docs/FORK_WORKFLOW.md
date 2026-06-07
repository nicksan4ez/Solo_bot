# Fork Workflow

This fork is the maintained production codebase. Treat `Vladless/Solo_bot` as upstream input, not as an automatically deployed source.

## Branches

- `upstream-main`: clean mirror of `upstream/main`.
- `main`: stable production branch.
- `dev`: integration branch for custom changes.

## One-time local setup

```bash
git remote set-url upstream https://github.com/Vladless/Solo_bot.git
git fetch upstream
git branch -f upstream-main upstream/main
git push origin upstream-main
```

## Recurring upstream check

Run this weekly or before planned maintenance:

```bash
scripts/upstream-check.sh
```

If upstream has useful changes:

```bash
git checkout dev
git fetch upstream
git merge --no-ff upstream/main
```

Resolve conflicts in `dev`, test on staging, then merge `dev` into `main`.

## Production rule

Do not deploy directly from upstream. Deploy only from a tagged commit in this fork:

```bash
git checkout main
git tag prod-YYYYMMDD-N
git push origin main --tags
```
