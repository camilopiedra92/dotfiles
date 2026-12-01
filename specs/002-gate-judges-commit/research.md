# Research: The commit gate judges the commit

## R1. What the checks run against

- **Decision**: a judging tree built per commit in a `mktemp -d` directory: a
  fresh repository whose `objects/info/alternates` points at this
  repository's object store, whose `HEAD` is the current `HEAD` (left
  unborn for a first commit; under `--amend` the commit being replaced, which
  a hook cannot distinguish, as the previous hook could not either), whose
  index is rebuilt from the entries of the index git hands the hook
  (`ls-files -s` into `update-index --index-info`: a copied file breaks
  under a split index, and checkout skips skip-worktree entries), whose
  shallow list is this repository's, and whose files come from `git
  checkout-index -a -u`. gitleaks then scans `HEAD`'s history only, where
  from the working tree it scanned every local ref and the stash: the
  history the commit joins, and what CI scans.
- **Rationale**: the checks see exactly what is being committed, with the
  history and the staged diff gitleaks reads (`gitleaks git` walks `git log`;
  `--staged` diffs the index against `HEAD`). Nothing is written to this
  repository: the alternates link only reads its objects. The spike
  (2026-10-12, git 2.56) observed the commit judged in both directions —
  staged-bad/working-clean refused, staged-good/working-bad passed — at the
  same 31-35 s as today's gate.
- **Alternatives**:
  - `git worktree add --detach` from `HEAD`: the spike's first form, and it
    works, but it registers an admin directory under this repository's
    `.git/worktrees`, and a first commit has no `HEAD` to start from
    (`--orphan` needs git 2.42). Lost: it writes into the repository and needs
    two paths.
  - Stash the unstaged changes, judge the working tree, restore (the
    pre-commit framework's way): lost because it rewrites the working tree —
    an interruption or a conflicting restore can lose work, and every touched
    file's modification time changes.
  - `checkout-index` into a plain directory: lost because the checks that ask
    git (`ls-files`, `grep`, gitleaks) need a repository.

## R2. Git's environment in the hook

- **Decision**: the hook resolves the index path (`GIT_INDEX_FILE`, relative
  to the top level for a plain commit, absolute otherwise; `git rev-parse
  --git-path index` when unset), the object store (`--git-common-dir`) and
  the current `HEAD` (`rev-parse -q --verify HEAD`), then unsets every `GIT_`
  variable before any git call on the judging tree.
- **Rationale**: with `GIT_INDEX_FILE` still set, `git -C <tree>
  checkout-index -u` would write stat data into the user's index, and a
  linked worktree's `GIT_DIR` would send the tree's calls to this repository
  (the hazard `check.sh`'s `drop_hook_git_env` already documents).

## R3. Cleanup

- **Decision**: one `trap` on `EXIT` removes the tree. No trap on `INT`,
  `TERM` or `HUP`: bash runs the EXIT trap when killed by a TERM it does not
  trap (seen with /bin/bash 3.2.57, the only bash on this machine,
  2026-10-12), and a hook with an extra `trap 'exit 130' INT TERM HUP` and
  one without left the same result in the interrupted case — so the extra
  trap changed nothing. The tree's own config sets `core.fsmonitor false`.
- **Rationale**: FR-003. The fsmonitor setting keeps the global
  `core.fsmonitor = true` from starting a daemon for a directory that lives
  for one commit (git/config's own warning about scratch repositories).

## R4. What the change orphans

- **Decision**: remove `THIS_INDEX` and `this_repo_git` from `check.sh`, the
  two callers go back to plain `git`, and the parts of the english-only and
  git-guard checks that tested reading the commit's index from the working
  tree go too. `drop_hook_git_env` stays: `check.sh` can still be started
  with git's variables set (by hand inside another hook, by `git rebase
  -x`), and the throwaway repositories the checks build must not inherit
  them.
- **Rationale**: inside the judging tree the default index is the commit's,
  so the indirection always resolves to plain `git` — code that can no
  longer change an outcome (FR-004, and the global rule that what a change
  orphans, it removes).

## R5. How the gate is checked

- **Decision**: rework `pre_commit_gate` in `checks/15-githooks.sh`: the stub
  `check.sh` is committed in the scratch repository (the judging tree holds
  only indexed files), fails when any file around it holds a reject marker,
  logs its canonical directory, the `HEAD` it sees and its arguments, logs
  any `GIT_` variable that reached it (none may), walks `HEAD`'s history as
  gitleaks does, and prints a marker. The working-tree snapshot compares the
  index's entries, not its bytes: git rewrites `.git/index` itself on a
  refused commit (seen 2026-10-12). Added after review: a first commit, a
  split index, a skip-worktree entry and a shallow clone. Cases: each
  acceptance scenario of US1 (including `commit -a`, `commit <paths>` and a
  linked worktree), US2's snapshot of contents, modification times,
  untracked files, the stash list and the index before and after a passing
  and a refused run, the judging tree gone after each run, and an
  interrupted run (the stub sends `TERM` to the hook) cleaned up too. The
  existing cases (strict, exit codes 1 and 2, output shown, bypass hint,
  nothing added on a pass, missing `check.sh`) stay.

## R6. Composed with 004 (staged selection) and 006 (run lock)

002 waited in a draft while 004 and 006 merged, and both touch the gate.
Rebased onto `main` at `950bb24` on 2026-12-01.

- **Decision**: the hook builds the commit's tree as before and runs
  `./check.sh --strict --staged` inside it. There, `git diff --cached` is the
  commit's index against its parent, so 004's selection reads exactly the
  commit's paths with plain `git`. 004's `this_repo_git`/`THIS_INDEX`, which
  kept the hook's `GIT_INDEX_FILE` for `--staged` and `07-declarations`, goes
  with the rest of R4's orphans. Its two tests of that mechanism (the "commit
  index" case in `05-runner` and `exec_bits_reads_the_commit_index` in
  `10-lint`) go with it. The guarantee they held — `commit -a` and
  `commit <paths>` are judged on their own index — is `pre_commit_gate`'s
  (US1 scenario 4), which now also logs what `git diff --cached` reports in
  the judging tree and requires the commit's path and nothing else.
  `80-git-guard` drops its `this_repo_git` grep, and with it the
  `checks/[0-9][0-9]-*.sh` coverage that grep was declared for.
- **006's lock** needs nothing: its file is per user under
  `DARWIN_USER_TEMP_DIR`, not per repository, so a run from the throwaway
  tree takes the same turn as any other.
- **Alternative**: keep `THIS_INDEX` beside the tree, for a `check.sh --staged`
  started by hand with `GIT_INDEX_FILE` set. Rejected: only git sets it, for
  a hook, and every hook path now runs in the tree; keeping it would be a
  second way to read the commit, tested separately, for no caller.

### R6, after the T012 review (2026-12-01)

- **A section file is declared by itself.** Dropping
  `checks/[0-9][0-9]-*.sh` from `80-git-guard` left every section file
  undeclared, and `select_staged` sends an undeclared `checks/` path to
  every section: any section edit ran the whole suite (measured by the
  reviewer: 6 of 20 on `main`, all 20 here). `select_staged` now counts the
  staged section as its own declaration; `05-runner` has the case with no
  section declaring section files, seen red first.
- **The index is the parent's tree plus the staged diff**, not
  `ls-files -s`: that listed intent-to-add entries (`git add -N`) as empty
  files, which the commit leaves out (FR-001). `write-tree` of the hook's
  index was the other way and is out: it writes tree objects into this
  repository, which the hook leaves untouched. (A first reading blamed the
  index lock; the second review showed that error only for `write-tree` on
  the default index, not on the hook's.) The intent-to-add case and the
  staged-list assertion on every passing commit were seen red first.
- **The shallow list comes from `--git-path shallow`**: in a linked
  worktree of a shallow clone it is in the common directory, and every
  commit there was refused. Case added, seen red first.
- **Accepted, and said in the hook and `docs/checks.md`**: under `--amend`
  `--staged` selects against the commit being replaced, as 004 did in the
  working tree; and a run waiting for 006's lock names the throwaway tree as
  the other run's path. Passing the repository's path through for that line
  would add an interface for a message.

### R6, after the second review (2026-12-01)

No finding above LOW; the four LOWs are closed. The diff that rebuilds the
index passes `--ignore-submodules=none` (with `diff.ignoreSubmodules=all` a
staged gitlink bump was missing from the judging tree); the throwaway
repository takes this one's object format (a global
`init.defaultObjectFormat=sha256` refused every commit); the stub records
the judging tree's `write-tree` and the gitlink case requires it to equal the
committed tree; the intent-to-add case asserts the entry is not checked out.
Each case seen red first.

