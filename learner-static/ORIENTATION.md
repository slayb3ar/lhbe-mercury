# Before the first exercise (20 minutes)

Work through this with a mentor before Set 0 or Set 1, not after discovery
tasks. Use the selected-module command in SETUP.md.

1. In GHCi try :t length, :info Maybe, length "abc" and :t (+).
2. Try length True. Find the location, expected type and actual type in the
   error. Repair it, then reload and run main.
3. Search Hoogle for [a] -> Int. Compare the result to :t length.
4. In a scratch definition try probe xs = map _ xs under
   :set -fdefer-typed-holes. Read the hole's type and suggested fits.
   Remove the scratch definition and restart before continuing.
5. Select another module with :load, save a change, :r, main.
   Tell your mentor which module you are testing.

An automated pass proves only tested behaviour, not the requested technique.
Track three gates in PROGRESS.md: checks; task/code review (including manual
experiments, signatures and requested forms); mentor mastery demonstration.
Extensions need not pass before a required module can be signed off; record
the required check labels actually passed rather than claiming all are green.

## Bridge: list patterns and recursion (before Set 2 E)

Worked example, not an exercise answer:
```haskell
countItems :: [a] -> Int
countItems [] = 0
countItems (_ : rest) = 1 + countItems rest
```
[] is empty; x : rest splits a nonempty list. The empty equation is the base
case; the recursive call consumes a smaller list. Trace [True,False] to [].
Now change the example to count only True values. Explain why calling with
the original list instead of rest fails to make structural progress.
Ask your mentor to review the trace before attempting recursion exercises.

## Bridge: newtype versus synonym (before Set 6 D / Set 8)

```haskell
type Label = String
newtype CustomerId = CustomerId Int deriving (Eq, Show)
newtype TicketId = TicketId Int deriving (Eq, Show)
ticketNumber :: TicketId -> Int
ticketNumber (TicketId n) = n
```
Label and String are interchangeable. The two identifier types are distinct:
wrapping with a constructor and unwrapping by matching are explicit.
Try passing CustomerId 7 to ticketNumber; explain the rejection. Define an
unwrapper for CustomerId, then explain why replacing both newtypes with
type synonyms loses this protection. Constructors must be hidden at a module
boundary when only smart constructors should establish an invariant.

## Retrieval (10 minutes at the start of each later day)

Without opening yesterday's file, explain one earlier type and predict a
failure case. Then implement a small unfamiliar variation in a separate
practice file: list counts -> selective counts; absence -> detailed error;
one identifier -> two distinct identifiers; one effect -> dependent effects.
On the following day revisit one answer after a requirement change.
Record what you could do unaided, not just whether the example compiled.
