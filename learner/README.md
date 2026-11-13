# Start here

Yes—you will fill in the exercises. First, get the tools working.

## First time

1. Follow [SETUP.md](SETUP.md) to install and check the tools.
2. Do the short [ORIENTATION.md](ORIENTATION.md) walkthrough.
3. Start Set 1 below. If basic programming is new to you, do Set 0 first.
   Your mentor can help you choose.

## Your first exercise

From this folder, run:

```sh
./run-fallback.sh Set01.A_TypeSignatures
```

Open `src/Set01/A_TypeSignatures.hs` in your editor. Read the introduction,
worked example, and first task. Follow that task's instructions: most tasks
replace `todo`, but this module asks you to add type signatures.

After each change:

1. **Save** the file in your editor.
2. Type `:r` in GHCi to reload it.
3. Type `main` in GHCi to run its checks.

**Saving alone does not reload or run checks.**

For Set 0 instead, run `./run-fallback.sh Set00.A_Values` and open
`src/Set00/A_Values.hs`.

## What updates automatically?

| What | How it changes |
| --- | --- |
| Your answers | You edit and save them. Nothing overwrites them automatically. |
| Check results | Run `main` after reloading with `:r`. |
| Exercise checkboxes and `PROGRESS.md` | You and your mentor tick them manually. |
| Course files | Maintainers generate the starting files before sharing them. You never need to regenerate them. |

**Do not run `tools/build.py` or copy a fresh course over your answers.**
Regeneration deletes the learner workspace and resets progress.

## Reading results

- `[x]`: this check passed.
- `[ ]`: still unfinished (`todo`).
- `[!]`: wrong answer or an exception. Some tasks deliberately start broken;
  read their instructions. Set 1 A starts with errors until you add signatures.

Passing checks is not the whole task: follow any requested technique or manual
experiment too. In `PROGRESS.md`, tick checks when the required checks pass,
task review after reviewing the code, and mentor explanation after discussing it.
Optional extension checks may stay unfinished.

## When you finish a file

1. Save, then type `:r` and `main` in the **same GHCi session**. Check that
   every required task passes; optional extension checks can stay unfinished.
2. Review the requested technique and any manual experiments with your mentor.
   Passing tests alone does not finish those tasks.
3. Update the appropriate boxes in `PROGRESS.md` by hand. Leave anything not
   yet reviewed or explained unchecked; arrange that review with your mentor.
4. Save your answers and progress. If you use Git, commit them in your own
   learning repository. There is no submit command or automatic upload.
5. Load the next file in GHCi. For example, after Set 1 A:

   ```text
   :load src/Set01/B_TypedHoles.hs
   main
   ```

   Open that file in your editor and continue. You do not need to restart
   GHCi, regenerate files, or run the maintainer scripts.

## Next

Follow [REQUIRED_PATH.md](REQUIRED_PATH.md) for module order.
For study habits and help when stuck, see [LEARNER_GUIDE.md](LEARNER_GUIDE.md).
Leave the test helpers in `src/Lhbe/`, each module's `main`, and its
`-- $> main` comment unchanged.
