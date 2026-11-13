# Learn Haskell by Exercises

A self-contained, exercise-driven Haskell course: 45 modules and 540 exercises,
with worked examples, checks, solutions, and mentor notes.

Inspired by Mercury's [Learn Haskell in two weeks](https://mercury.com/blog/learn-haskell-in-two-weeks):
practice over prose, layered feedback, and mentors who ask instead of tell.
These exercises were written independently; they are not Mercury's original
exercises and this project is not affiliated with Mercury.

**Draft:** full compilation and exercise correctness have not yet been verified.
See `docs/KNOWN_RISKS.md` before rolling this out to a group. Four optional
codebase-specific modules are not yet written; see `docs/DOMAIN_MODULES.md`.

## Create your own course repository

This is a starter template. Each learner gets their own repository and progress
history, rather than sharing branches here.

1. Open https://github.com/slayb3ar/lhbe-mercury and select **Use this template →
   Create a new repository**. Ask the owner for access to this private template
   if needed.
2. Choose your own account, a name such as `lhbe-progress`, and **Private** if
   you do not want your work to be public. Leave **Include all branches** unchecked.
3. The starter uses `master`. If GitHub creates your copy with a different
   default branch name, rename it to `master` in your repository's branch
   settings before cloning.
4. Clone your new repository (replace `YOUR-USERNAME`):

   ```sh
   git clone https://github.com/YOUR-USERNAME/lhbe-progress.git ~/lhbe-progress
   cd ~/lhbe-progress
   ```

Alternatively, use the GitHub CLI:

```sh
gh repo create YOUR-USERNAME/lhbe-progress --private \
  --template slayb3ar/lhbe-mercury --clone
cd lhbe-progress
```

Template copies have independent Git history. They are not forks and do not
receive starter updates automatically.

## Start learning

```sh
cd learner
# Follow SETUP.md once, then:
./check-setup.sh
./run.sh
```

Open `learner/src/Set00/A_Values.hs` in your editor and replace `todo` with your
answers. Work through the modules in order. Read `learner/LEARNER_GUIDE.md` for
study habits, and tick modules in `learner/PROGRESS.md` as you finish them.

Solutions and mentor notes are included deliberately. Try each exercise first;
use the answers to understand a sticking point or compare approaches afterward.

## Save your progress

Work directly on `master` in **your own repository**. From the repository root,
after each module:

```sh
git diff
git add learner/src/ learner/PROGRESS.md
git commit -m "Complete Set 0 A: values"
git push
```

Commit partial work too when useful. Local commits save history; pushing backs
it up on GitHub. `git log --oneline` shows your progress over time. Build
artifacts are ignored.

For feedback, invite your mentor to your personal repository. Optionally work
on a module branch, open a PR into your own `master`, and merge it after review.
Do not submit answer PRs to the starter template.

## What's included

```text
learner/          Your workspace: stubs, checks, setup, and progress checklist
solutions/        Generated reference solutions
authoring/        Curriculum source with solution markers (see below)
learner-static/   Setup, guides, and scripts used to generate learner/
tools/            Curriculum generator and verification script
docs/             Curriculum, mentor notes, placement test, and rollout guides
```

## Maintain the curriculum

**Learners:** edit `learner/src/` and `learner/PROGRESS.md` directly. Do not run
`tools/build.py` on your working copy: it deletes and rebuilds `learner/` and
`solutions/`, erasing exercise answers and resetting progress. Commit and push
your work before attempting any regeneration.

**Authors:** use a separate clean checkout of the starter. Edit `authoring/`
for exercises or `learner-static/` for learner guides and scripts, then run:

```sh
uv run python tools/build.py
./tools/verify.sh        # needs GHC; see docs/AUTHORING_GUIDE.md
```

Review generated changes before committing. See `docs/AUTHORING_GUIDE.md` for
the full workflow, `docs/MENTOR_GUIDE.md` for coaching, and `docs/ROLLOUT.md` for
running a group.
