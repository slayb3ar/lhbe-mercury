# Study habits

You can start with [README.md](README.md); this page is for reference.

## When you get stuck

1. Read the first error: what type was expected, and what was found?
2. Ask GHCi with `:t`, or use a typed hole `_` to find the missing type.
3. Search [Hoogle](https://hoogle.haskell.org) by type.
4. Ask your mentor. Say what you tried and where you got stuck.

Do not spend an hour fighting setup. Ask for help.
If you use an LLM, ask for explanations or a review, not finished answers.

## Each module

- Read the worked example before editing.
- Follow the requested technique, not just whatever passes the checks.
- Keep questions in comments, such as `-- ? why does this work?`.
- Review the code and explain one unfamiliar example to your mentor.
- Tick `PROGRESS.md` manually. Checks, code review, and explanation are
  separate steps; a green test does not fill in the other two.
- Save your work in your own private Git repository if possible.
  Commit partial progress too. Do not regenerate or replace your workspace.

## Daily practice (10 minutes)

Without looking at yesterday's file, explain one type and predict a failure
case. Try a small variation of something you have already learned—for
example, count only matching list elements instead of every element.
Revisit it a few days later. Note what you could do without help.

If you are working alone, explain your reasoning aloud and keep the mentor
step unchecked until someone reviews it.
