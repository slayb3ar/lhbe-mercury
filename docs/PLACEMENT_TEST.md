# Placement test (draft)

Goal: place a learner in under 10 minutes, so no one wastes time on what they
already know. Give it on paper or in a doc. Stop at the first tier where the
learner has no idea; place them at the start of that tier.

Tell learners: guessing is fine, but say "not too sure", "pretty sure" or
"no idea" for each answer.

## Tier 0: programming basics (start at Set 0)

1. What does this print? `print (length "hello")`
   Answer: `5`.
2. Write a function `double` that takes an `Int` and returns twice its value.
   Answer: `double :: Int -> Int` and `double x = x * 2`.

No answer or no idea on both: start at **Set 0**.

## Tier 1: functions and types (start at Set 1)

3. What does `map (+ 1) [1, 2, 3]` evaluate to?
   Answer: `[2, 3, 4]`.
4. What is the type of `filter`?
   Answer: `(a -> Bool) -> [a] -> [a]`.
5. Rewrite `f xs = map g xs` without mentioning `xs`.
   Answer: `f = map g`.

Not confident here: start at **Set 1**.

## Tier 2: data and Maybe (start at Set 2 or 3)

6. Define a type for a shape that is either a circle (radius) or a rectangle
   (width and height).
   Answer: `data Shape = Circle Double | Rect Double Double`.
7. Write `area :: Shape -> Double` for it.
8. What does `Maybe Int` represent, and how would you read the value out
   safely?
   Answer: a value that might be absent; `case`, `maybe` or `fromMaybe`.

Shaky on 6 and 7: start at **Set 3**. Shaky on 8 only: start at **Set 2**.

## Tier 3: typeclasses and records (start at Set 4 or 5)

9. What does `deriving (Show, Eq)` do?
   Answer: asks GHC to generate the instances.
10. What does `Eq a => a -> a -> Bool` mean?
    Answer: works for any `a` that has an `Eq` instance.

Shaky: start at **Set 4**. Solid here, but unfamiliar with records: **Set 5**.

## Tier 4: Either, folds, Functor (start at Set 6 or 7)

11. What is `Either String Int` used for?
    Answer: a result that is either an error message or an `Int`.
12. What does `fmap (+ 1) (Just 2)` give?
    Answer: `Just 3`.

## Tier 5: Applicative, Monad, transformers (start at Set 8, 9 or 10)

13. What is the type of `>>=` (for a general monad `m`)?
    Answer: `m a -> (a -> m b) -> m b`.
14. Rewrite as `>>=`: `do { x <- getLine; putStrLn x }`
    Answer: `getLine >>= \x -> putStrLn x` (or `getLine >>= putStrLn`).
15. What does `ExceptT String IO Int` mean?
    Answer: an IO action that might fail with a `String` error, or succeed with an `Int`.

## Placement

Place the learner at the start of the first tier they can't answer
confidently. Then give the expedited path: work through modules in order, but
the mentor may mark known modules done after a quick spot check (two or three
exercises per module, plus the module's must-cover points).

The mentor should also note surprising gaps. LHbE found that learners often
know the later material but have gaps in tooling (Hoogle, typed holes), so
check those habits on the first call regardless of placement.
