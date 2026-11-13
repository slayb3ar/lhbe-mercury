# Learner guide

This program works because of fast, frequent feedback. These habits make the
biggest difference, in rough order of importance.

## 1. Keep the feedback loop immediate

Complete `ORIENTATION.md` before discovery tasks. Follow `REQUIRED_PATH.md`.
Run the selected-module fallback in `SETUP.md` before you write anything. Keep its output visible. If you
have to switch windows to see whether your code compiles, the loop is too
slow.

## 2. Read the whole error

Compiler errors usually say what GHC expected, what it found, and where.
Treat them as information, not a red light. For each error ask: which part
of my code is it pointing at, and what type did it want there?

## 3. Reason with types

For every expression, try to say its type. Build up from small pieces. A
useful question at any time: "What is the type of x?" Then check it with
`:t x` in GHCi or a typed hole `_`.

## 4. Search by type, not by name

Hoogle (https://hoogle.haskell.org) finds functions from their type. If you
know what goes in and what comes out, search that. This is the single most
valuable tool in the program.

## 5. Escalate in order

| Layer | About how long | Tool |
| --- | --- | --- |
| 1 | Instant | The selected-module GHCi output (reload after saving) |
| 2 | Under 15 seconds | Type errors and typed holes |
| 3 | Under a minute | Hoogle |
| 4 | Under 5 minutes | LLM or web search, for "why" and "what should I" |
| 5 | Under 15 minutes | Message your mentor |

Don't skip to layer 5 as a first move. Don't stay stuck for an hour either.
Send a short, specific message that says what you tried and what you think.

## 6. Use LLMs as a checker, not a crutch

Fine: asking why something works, or asking for a review after your tests
pass. Not fine: asking for the answer. If an LLM gave you the answer, you
did not do the exercise, and later sets will feel much harder.

## 7. Say how sure you are

When you guess, say "I'm not too sure", "I'm pretty sure" or "I have no
idea" first. A lucky guess and a reasoned answer look the same from outside;
telling your mentor which one it was helps them help you.

## 8. Make your confusion visible

Write questions as comments in the code: `-- ? why does this need brackets?`
You'll bring these to your call or PR review. Learners who do this a lot
tend to learn the most.

## 9. Check your own work

Before you ask for review, reread your answers and ask "can I make this any
better?" Keep asking until you have a reason to say no.

## Daily rhythm

- Work in required-path order; distinguish checks, task completion and mastery.
- Spend ten minutes on yesterday's retrieval variation before new tasks.
- Commit at the end of each module. Open a PR per set (or per module if you
  prefer) on a branch named after you and the set.
- Prepare for your call: pick the exercise you found hardest, and your top
  confusion note.

## If you are working alone (no mentor yet)

Do everything above, plus after each module:

1. Explain out loud (or write down) what each exercise taught you, without
   looking at the code.
2. Pick the exercise you're least sure about and change it: what happens to the
   types if you alter one thing?
3. Ask an LLM to review your finished module for style and simplicity. Fix what
   you agree with and note what you don't.

## If it stops being fun

Frustration is a signal, not a character flaw. Tell your mentor. Slowing
down or getting direct help is a good decision.
