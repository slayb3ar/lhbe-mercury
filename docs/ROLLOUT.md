# Rollout plan

How to go from this repo to real learners. No dates are fixed; each phase
starts when the previous one's exit criteria are met.

## Roles

| Role | Does | Needed from |
| --- | --- | --- |
| Program owner | Runs the pilot, tracks results, decides what's next | You |
| Author(s) | Writes and fixes exercise modules | You and other engineers |
| Mentors | Run calls and PR review, per `MENTOR_GUIDE.md` | 2 or 3 engineers to start |
| Pilot learners | Do the program and give feedback | 4 to 6 people, mixed backgrounds |

## Phase 0: first build (about an hour, one person with GHC)

1. Install GHC, cabal and ghciwatch (`learner-static/SETUP.md`).
2. Run `python3 tools/build.py` and `tools/verify.sh`.
3. Work through the first-build checklist in `docs/AUTHORING_GUIDE.md` and fix
   whatever shows up. Sets 0 and 1 were written without a compiler.
4. Do Set 0, Module A yourself, end to end, in the learner repo.

**Exit:** all solutions pass, all stubs load, `./run.sh` shows results on save.

## Phase 1: you go first (about a week)

You are the first learner. Work through Set 0 (skip what you know, with a
quick check) and Set 1 with the learner guide, solo.

- Note every place you got stuck, and whether the exercise or the setup
  was at fault.
- Fix those exercises and add missing intermediate ones.
- Record timings per module.

**Exit:** you can finish Set 1 without outside help, and know where to fix.

## Phase 2: pilot cohort (about two to three weeks)

1. Recruit 4 to 6 learners across both tracks, and 2 or 3 mentors.
2. Mentors read `MENTOR_GUIDE.md` and shadow your first call.
3. Run Sets 0 and 1 with regular calls (2 to 3 a week for part-time
   learners, daily for full-time).
4. Hold a 20-minute retro after each set.

**Exit:** most learners finish Set 1; the retro list of fixes is short.

## Phase 3: grow the content

Author Sets 2 and 3 using what the pilot taught you, pilot them with the same
cohort, then continue per `docs/CURRICULUM.md`: 4 to 6 for the core track,
then 7 to 10 for engineers.

## Choosing a format

| Format | When | Notes |
| --- | --- | --- |
| Solo self-study | Just you, no mentor yet | Use the "working alone" section of the learner guide. |
| Peer group | A few engineers, no dedicated mentors | Pair up for PR review and a call per week. One experienced person runs the first call. |
| Mentor-led | Real cohorts | Daily 30-minute calls for full-time learners. |

## What to track

Keep one row per learner per module in a sheet:

| Learner | Track | Module | Days taken | Mentor calls | Stuck on | Confidence 1 to 5 | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |

From that, watch: days per set, where learners get stuck (exercises where
many are stuck are broken or missing a step), how often they escalate and
to which layer, and who is skipping or avoiding.

## Retro questions (after each set)

- Which exercise took longest, and was it hard for a good reason?
- Where did you want an explanation that wasn't there?
- Which feedback layer helped most? Which was slow?
- Did you use an LLM? How, and did it help you learn?
- What would you change in the order?

## Risks to watch

- **Exercise quality.** Pilot every module before wider use.
- **Mentor skill.** Stealing learning is easy to do without noticing; shadow
  early and review each other's calls.
- **Non-engineer frustration.** Slow the pace and step in sooner.
- **LLM over-reliance.** Reinforce the layer rules in call one.
- **Scope creep.** Don't let two tracks become two programs; keep one path.
