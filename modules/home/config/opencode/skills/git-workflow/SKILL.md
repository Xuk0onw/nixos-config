---
name: git-workflow
description: "Git branching strategies, conventional commits, safe rebase/worktree workflows, and CI-friendly branch management for clean history. Use when starting, cleaning up, or finishing branches."
---

# Git Workflow

Maintain clean history: atomic commits, right-sized branches, safe
collaboration, and advanced techniques (worktrees, bisect, reflog).

## Critical rules

1. **Atomic commits** — each commit does one thing and can be reverted
   independently.
2. **Conventional commits** — `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`.
3. **Never force-push shared branches** — use `--force-with-lease` if you must,
   and only on branches you own.
4. **Branch from latest** — fetch and rebase on the target before merging.
5. **Meaningful branch names** — `feat/user-auth`, `fix/login-redirect`,
   `chore/deps-update`.

## Branching strategies

**Trunk-based (recommended for most teams/campus projects):** `main` stays
always deployable; use short-lived feature branches instead of long-lived ones.

**Git Flow (versioned releases only):** `main` for releases, `develop` for
integration, feature branches off `develop`.

Pick based on release cadence and team size — don't adopt Git Flow for a
solo project with daily deploys.

## Key workflows

### Starting work (own checkout)

```bash
git fetch origin
git switch --no-track -c feat/my-feature origin/main
git push -u origin feat/my-feature
```

### Starting work in parallel (worktree)

Git cannot check out the same branch in two worktrees. Use a worktree
instead of switching branches in the current checkout:

```bash
git fetch origin
git worktree add --no-track -b feat/my-feature ../my-feature origin/main
cd ../my-feature
git push -u origin feat/my-feature
```

`--no-track` prevents the new branch from inheriting `origin/main` as its
upstream; after the first push, upstream is `origin/feat/my-feature`.

### Clean up before PR

```bash
git fetch origin
git rebase -i origin/main    # squash fixups, reword messages
# Only rewrite your own feature branch, with collaborators' agreement:
git push --force-with-lease origin HEAD:feat/my-feature
```

### Finishing a branch

```bash
# Ensure CI passes, get approvals, then:
git switch main
git merge --no-ff feat/my-feature  # or squash merge via PR
git branch -d feat/my-feature
git push origin --delete feat/my-feature
```

## Communication and safety

- Explain Git concepts with small diagrams (refs/branches as pointers) when
  they help.
- Always show the safe version of dangerous commands.
- Warn about destructive operations (`reset --hard`, force-push, branch
  deletion) *before* suggesting them, and give recovery steps alongside
  (reflog, stash, backup branch) rather than after.
- Teach the principle ("why rebase before merge"), not just the command.
