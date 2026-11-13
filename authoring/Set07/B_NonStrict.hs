-- | Set 7, Module B: Non-strict evaluation
--
-- Haskell evaluates an expression only when its value is needed. Until
-- then it is kept as a /thunk/: a suspended computation. Function
-- arguments, @where@ bindings and list elements are all thunks until
-- something demands them.
--
-- Evaluating "as far as needed" means as far as /weak head normal form/
-- (WHNF): just the outermost constructor or function. @(1, undefined)@ is
-- already in WHNF, because the pair constructor is there; the second
-- component is a thunk that nobody has looked at.
--
-- @undefined@ raises an exception when evaluated, so it shows whether
-- something was evaluated.
--
-- Because nothing is computed until needed, data can be infinite as long as
-- you only consume a finite part of it:
--
-- > [1 ..]                 -- 1, 2, 3, ... forever
-- > take 3 [1 ..]          -- [1, 2, 3]
-- > iterate f x            -- x, f x, f (f x), ...
-- > repeat x, cycle xs     -- the same value, or the list, forever
--
-- Never ask for the whole of an infinite list (`length`, `sum`, `last`).
-- Tests below only use bounded ways to look at them (they apply `take`
-- to answers that should be finite, in case yours is not).
module Set07.B_NonStrict where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Nonnegative Ints through maxBound (finite). Nothing is computed until a
-- consumer asks for the next element.
naturals :: [Int]
naturals = [0 ..]

-- | Only the first five are ever produced.
firstFive :: [Int]
firstFive = take 5 naturals

-- ---------------------------------------------------------------------
-- Exercises: producing infinite lists
-- ---------------------------------------------------------------------

-- - [ ] **a** All the even numbers from 0, without end: 0, 2, 4, ...
evenNumbers :: [Int]
-- SOLUTION-BEGIN
evenNumbers = [0, 2 ..]
-- SOLUTION-END

-- - [ ] **b** 1, 2, 4, 8, ... without end. Use `iterate`. The element
-- type is `Integer` so it never overflows.
powersOfTwo :: [Integer]
-- SOLUTION-BEGIN
powersOfTwo = iterate (* 2) 1
-- SOLUTION-END

-- - [ ] **c** A billing schedule that repeats forever: 100, 100, 250, 100,
-- 100, 250, ... Use `cycle`.
paymentSchedule :: [Int]
-- SOLUTION-BEGIN
paymentSchedule = cycle [100, 100, 250]
-- SOLUTION-END

-- - [ ] **d** Pad a String with spaces on the right to exactly the given
-- width, or cut it to that width if it is longer. Append an infinite supply
-- of spaces with `repeat`, then `take`.
padRight :: Int -> String -> String
-- SOLUTION-BEGIN
padRight width s = take width (s ++ repeat ' ')
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: infinite lists as helpers
-- ---------------------------------------------------------------------

-- - [ ] **e** Number the lines of a receipt from 1. Use `zip` with an
-- infinite list. The result is as long as the input.
numbered :: [String] -> [(Int, String)]
-- SOLUTION-BEGIN
numbered ls = zip [1 ..] ls
-- SOLUTION-END

-- - [ ] **f** Assign orders to workers in turn: the first order goes to the
-- first worker, the second to the second, and when the workers run out start
-- again. Each pair is (order id, worker). With no workers the result is the
-- empty list; `cycle []` would crash, so handle that case.
assignRoundRobin :: [String] -> [Int] -> [(Int, String)]
-- SOLUTION-BEGIN
assignRoundRobin [] _ = []
assignRoundRobin workers orders = zip orders (cycle workers)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: consuming only what you need
-- ---------------------------------------------------------------------

-- - [ ] **g** The first amount above the limit, or `Nothing`. It must not
-- look past that element: the test gives you a list whose tail is
-- `undefined`. Do not use `length`, `last` or `reverse`.
firstOverLimit :: Int -> [Int] -> Maybe Int
-- SOLUTION-BEGIN
firstOverLimit limit xs = case dropWhile (<= limit) xs of
  [] -> Nothing
  (x : _) -> Just x
-- SOLUTION-END

-- - [ ] **h** Running totals: @[1, 2, 3]@ gives @[1, 3, 6]@. Use `scanl1`.
-- It must produce each total without waiting for the rest of the input: the
-- test gives you a list whose tail is `undefined`.
runningTotals :: [Int] -> [Int]
-- SOLUTION-BEGIN
runningTotals xs = scanl1 (+) xs
-- SOLUTION-END

-- - [ ] **i** Write your own short-circuiting "and". If the first argument
-- is `False`, the second must never be evaluated. Use pattern matching, not
-- `&&`.
myAnd :: Bool -> Bool -> Bool
-- SOLUTION-BEGIN
myAnd False _ = False
myAnd True b = b
-- SOLUTION-END

-- - [ ] **j** The price of 1000 split over a number of units. Say
-- @"250 per unit"@ for 4 units and @"no units"@ for 0. Compute the division
-- once, in a `where` binding that sits ABOVE the check for zero. Why does
-- it not crash for 0?
describeUnits :: Int -> String
-- SOLUTION-BEGIN
describeUnits n
  | n == 0 = "no units"
  | otherwise = show perUnit ++ " per unit"
  where
    perUnit = 1000 `div` n
-- SOLUTION-END

-- - [ ] **k** Predict, then check each expression in GHCi. Write @Just n@
-- for the result @n@ and `Nothing` if GHCi shows an exception. In order:
--
-- > 1. length [undefined, undefined]
-- > 2. fst (1, undefined)
-- > 3. length (1 : undefined)
-- > 4. sum (take 3 [1, 2, undefined])
-- > 5. sum (take 2 [1, 2, undefined])
-- > 6. undefined `seq` 5
-- > 7. (undefined, undefined) `seq` 5
-- > 8. (\_ -> 5) undefined
-- > 9. length (take 5 (repeat undefined))
whnfPredictions :: [Maybe Int]
-- SOLUTION-BEGIN
whnfPredictions =
  [Just 2, Just 1, Nothing, Nothing, Just 3, Nothing, Just 5, Just 5, Just 5]
-- SOLUTION-END

-- MENTOR: Must-cover: evaluation order is on demand. Ask the learner to explain, for exercises g, h, i, j, what was and was not evaluated, and what would have been evaluated with a strict language.
-- MENTOR: Exercise k: the prediction comes first, with a confidence level. Spend the time on the surprises. Make sure the learner can say what WHNF means and why a pair of two undefined values is fine but `length (1 : undefined)` is not. Ask what `seq` does and does not do.
-- MENTOR: Exercise j: ask the learner to say why a `where` binding is safe when it would crash if forced. Ask what happens if the guards are removed and `perUnit` is used unconditionally.
-- MENTOR: Exercises d and f: both depend on laziness for an infinite helper. Ask what would break in a strict language and what changes if the workers list is empty.
-- MENTOR: Never let a learner test an exercise with `[1 ..]` in a way that consumes it whole in GHCi without a `take`. If the terminal hangs, ask what they asked for and how Haskell could have known when to stop.

main :: IO ()
main =
  runChecks "Set 7 / B_NonStrict"
    [ check "a" [0, 2, 4, 6, 8] (take 5 evenNumbers)
    , check "a (far)" 2000 (evenNumbers !! 1000)
    , check "b" [1, 2, 4, 8, 16, 32] (take 6 powersOfTwo)
    , check "b (no overflow)" 1180591620717411303424 (powersOfTwo !! 70)
    , check "c" [100, 100, 250, 100, 100, 250, 100] (take 7 paymentSchedule)
    , check "d" "abc  " (take 20 (padRight 5 "abc"))
    , check "d (exact)" "abc" (take 20 (padRight 3 "abc"))
    , check "d (cut)" "ab" (take 20 (padRight 2 "abcd"))
    , check "d (empty)" "   " (take 20 (padRight 3 ""))
    , check "d (zero)" "" (take 20 (padRight 0 ""))
    , check "e" [(1, "a"), (2, "b")] (numbered ["a", "b"])
    , check "e (empty)" [] (numbered [])
    , check "f" [(101, "ana"), (102, "bo"), (103, "ana")] (assignRoundRobin ["ana", "bo"] [101, 102, 103])
    , check "f (one worker)" [(1, "solo"), (2, "solo")] (assignRoundRobin ["solo"] [1, 2])
    , check "f (no workers)" [] (assignRoundRobin [] [1, 2])
    , check "f (no orders)" [] (assignRoundRobin ["ana"] [])
    , check "g" (Just 200) (firstOverLimit 100 (1 : 5 : 200 : undefined))
    , check "g (none)" Nothing (firstOverLimit 100 [1, 2, 3])
    , check "g (empty)" Nothing (firstOverLimit 100 [])
    , check "g (first wins)" (Just 150) (firstOverLimit 100 [150, 200])
    , check "h" [1, 3, 6] (take 3 (runningTotals (1 : 2 : 3 : undefined)))
    , check "h (finite)" [5, 5, 7] (runningTotals [5, 0, 2])
    , check "h (empty)" [] (runningTotals [])
    , check "i" False (myAnd False undefined)
    , check "i (true, false)" False (myAnd True False)
    , check "i (true, true)" True (myAnd True True)
    , check "i (false, true)" False (myAnd False True)
    , check "j" "no units" (describeUnits 0)
    , check "j (four)" "250 per unit" (describeUnits 4)
    , check "j (three)" "333 per unit" (describeUnits 3)
    , check "k" [Just 2, Just 1, Nothing, Nothing, Just 3, Nothing, Just 5, Just 5, Just 5] whnfPredictions
    ]

-- $> main
