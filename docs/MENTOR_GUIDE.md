# Mentor guide

Mentors have more impact on how much and how fast a learner learns than any
other part of the program. The job is to see inside the learner's thinking
and to push it a little further, not to deliver answers.

## The core rule: don't steal learning

Helping a learner reach an answer is like spotting someone's weights at the
gym. They end up further along on paper but without the learning or the
satisfaction. This is the most common mentor mistake, even among mentors who
think they don't make it. If you notice yourself giving a hint, ask a
question instead.

Questions to use (none are about Haskell, they're about how we find out):

- What's the type of x?
- How can we prove that?
- How would we find that out?
- Where can we look to see that?
- What examples have we seen of that?
- How can we become more sure?
- Can we make this code any better? (Ask again after each answer, and keep
  going until there is a good reason for "no".)

Save style comments for PR review. A call is the closest you get to the
learner's inner thought process; spend it on thinking.

## Assessment contract

Use MASTERY_PROBES.md: one mandatory probe per required module; generated
MENTOR_NOTES.md supplies optional deeper probes. Record three distinct gates:
automated required checks; requested task/code review (manual experiments,
signatures, eta reduction and desugaring cannot be inferred from green tests);
mentor mastery with an unfamiliar variation. An extension may remain unfinished.
Set02.A i/j specifically require observing the output, not evaluating seq.

Reserve ten minutes daily for unaided retrieval from the previous day and
revisit one topic after 2–3 days. Record hints and mentor minutes. Give direct
help for tooling blockers rather than turning setup into a guessing exercise.

Before Set 7 D, demonstrate `:kind Maybe`, `:kind Either`, and
`:kind (Either String)`: Functor expects `Type -> Type`. This fills the
prerequisite when the optional Set 7 C is not assigned.

## Call format (30 minutes)

1. **Open (3 min).** Ask what's on their mind. Let them lead. Their
   questions often lead straight into the points you want to cover.
2. **Walk through the module (20 min).** The learner shares their screen and
   steers. Go through each completed exercise file. Check the must-cover
   points for that module in `docs/MENTOR_NOTES.md` (generated from the
   `-- MENTOR:` comments in the solutions). Make sure none are missed, even
   if you have to steer.
3. **Stretch (5 min).** One or two bonus questions about the module,
   e.g. "what would change if...?"
4. **Close (2 min).** Ask what they will do next, and what the biggest
   remaining confusion is. Note it in the learner's log.

## What to watch for

- Is the learner's typechecker output always visible? If not, fix this first.
- Do they read error messages fully, or treat them as red/green?
- Are they reaching for Hoogle before an LLM or web search?
- Are they skipping or jumping around? That's often avoidance. Gently ask what
  feels hard about the one they skipped.
- Are they transparent about uncertainty? Encourage "not too sure / pretty
  sure / no idea".
- Are they writing their confusion down in comments? Praise it when they do.

## When to step in and just help

A bit of struggle is useful. Frustration that affects the learner emotionally
is not. If a learner seems discouraged, anxious or avoids the work, give
direct guidance. This matters especially for learners with no programming
background; set the threshold lower for them and slow the pace if needed.
Signs: going silent, apologizing a lot, skipping, long gaps with no commits,
saying "I'm just not a programmer".

## PR review

- Use PR comments for naming, structure and taste. Prefer "how can we check
  this?" over "this is wrong".
- Don't hand over answers to hard questions in comments.
- If a comment thread grows beyond a few messages, move to a call or a
  quick huddle.
- Check eta-reduction exercises by reading the code; the tests can't.

## Mentor training

New mentors shadow the first several learners they take on, or are shadowed by
an experienced mentor. Mentors review each other's calls regularly and share
feedback openly. The first thing to look for is stolen learning. Make a
habit of recording what you noticed after each call, in the learner's log.

## Learner log (one per learner)

Copy this into a doc or the PR. Update after every call.

```
Learner:            Mentor:           Track: engineer / non-engineer
Start date:         Placement result:

Date | Module(s) | Went well | Confusions raised | Habits to nudge | Next
```

## If you don't have dedicated mentors (peer groups)

Pair learners up to review each other's PRs and hold a short call. Ask each
person to use the question list above on the other. Have an experienced
engineer run the first call and the first PR review so people see the style.
