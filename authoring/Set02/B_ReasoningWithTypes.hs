{-# OPTIONS_GHC -fdefer-typed-holes #-}
-- | Set 2, Module B: Reasoning with types
--
-- So far you wrote code and then checked the type. Now turn it around: read
-- the type first and let it narrow down the code.
--
-- Take @(a, b) -> a@. The lowercase @a@ and @b@ are /type variables/: they
-- stand for any type, and the same letter means the same type everywhere in
-- one signature. The function receives a pair and must produce an @a@. The
-- only @a@ it can get its hands on is the first part of the pair.
--
-- A method that works:
--
-- 1. Say what the result type is.
-- 2. List the values you have, with their types.
-- 3. Ask which of them can build the result.
-- 4. Put a typed hole @_@ where you are stuck and read what GHC says.
--
-- Sometimes the type leaves only one sensible answer. Sometimes it leaves
-- several, and the description of the task decides. Notice which is which.
--
-- This module defers typed-hole errors, as in Set 1, so a hole is a warning
-- and the rest of the module still runs.
module Set02.B_ReasoningWithTypes where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Result: an @a@. Values we have: @p :: (a, b)@. @fst p :: a@. Done.
firstOfPair :: (a, b) -> a
firstOfPair p = fst p

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** The second part of a pair. Same method, different result type.
secondOfPair :: (a, b) -> b
-- SOLUTION-BEGIN
secondOfPair p = snd p
-- SOLUTION-END

-- - [ ] **b** Swap the two parts of a pair. The result is a pair, so you
-- need two things; which values have the right types?
swapPair :: (a, b) -> (b, a)
-- SOLUTION-BEGIN
swapPair p = (snd p, fst p)
-- SOLUTION-END

-- - [ ] **c** Apply a function to a value. The value comes first.
applyTo :: a -> (a -> b) -> b
-- SOLUTION-BEGIN
applyTo x f = f x
-- SOLUTION-END

-- - [ ] **d** Run one function, then another on its result.
-- @pipe2 (+ 1) (* 2) 5@ is 12.
pipe2 :: (a -> b) -> (b -> c) -> a -> c
-- SOLUTION-BEGIN
pipe2 f g x = g (f x)
-- SOLUTION-END

-- - [ ] **e** The total number of characters in a list of Strings.
-- Start from @totalLength xs = _ (map length xs)@. What is the type of the
-- hole? Which function has that type?
totalLength :: [String] -> Int
-- SOLUTION-BEGIN
totalLength xs = sum (map length xs)
-- SOLUTION-END

-- - [ ] **f** Pair a value with the result of a function on it.
-- @pairWith length "abc"@ is @("abc", 3)@.
pairWith :: (a -> b) -> a -> (a, b)
-- SOLUTION-BEGIN
pairWith f x = (x, f x)
-- SOLUTION-END

-- - [ ] **g** Choose between two values by a Bool: @pick True x y@ is x.
-- Here the type does NOT settle the answer. What does?
pick :: Bool -> a -> a -> a
-- SOLUTION-BEGIN
pick b x y = if b then x else y
-- SOLUTION-END

-- - [ ] **h** Look up a price for each product name, with a function that
-- gives the price of one name.
pricesOf :: [String] -> (String -> Int) -> [Int]
-- SOLUTION-BEGIN
pricesOf names price = map price names
-- SOLUTION-END

-- - [ ] **i** The cost of an order: for each (name, quantity) pair, the
-- price of the name times the quantity; then add them all up.
-- Work out the type of each piece before writing it.
orderCost :: (String -> Int) -> [(String, Int)] -> Int
-- SOLUTION-BEGIN
orderCost price items = sum (map (\item -> price (fst item) * snd item) items)
-- SOLUTION-END

-- - [ ] **j** Apply each function in a list to the same value, e.g. a list
-- of fee rules to an amount: @applyAll [(+ 1), (* 2)] 5@ is @[6, 10]@.
applyAll :: [a -> b] -> a -> [b]
-- SOLUTION-BEGIN
applyAll fs x = map (\f -> f x) fs
-- SOLUTION-END

-- - [ ] **k** Call a two-argument function with its arguments the other
-- way round. @flipArgs (-) 1 10@ is 9.
flipArgs :: (a -> b -> c) -> b -> a -> c
-- SOLUTION-BEGIN
flipArgs f y x = f x y
-- SOLUTION-END

-- - [ ] **l** Stretch: turn a function on a pair into a function of two
-- arguments. @curryPair fst 1 'x'@ is 1.
curryPair :: ((a, b) -> c) -> a -> b -> c
-- SOLUTION-BEGIN
curryPair f x y = f (x, y)
-- SOLUTION-END

-- MENTOR: Must-cover: type-driven reasoning is the default tool. For every exercise ask "what is the result type, and which values in scope can build it?" before the learner types any code.
-- MENTOR: Exercise g: the type allows two different functions. Ask "how many functions have this type?" and "so what tells us which one we want?" (the description, and the tests: types narrow, they do not decide).
-- MENTOR: Ask the learner to try writing a function of type `a -> b` and to say, in their own words, why nothing sensible fits. Don't explain; ask what values of type `b` they have.
-- MENTOR: Exercises e and i: have them use a typed hole and read the reported type before choosing. Ask "what did the hole tell you that you did not already know?"
-- MENTOR: Exercises c, d, k: ask whether the type variable letters matter (could we rename a to z?). Ask what the repeated letter in `a -> a -> a` promises.

main :: IO ()
main =
  runChecks "Set 2 / B_ReasoningWithTypes"
    [ check "a" 'x' (secondOfPair (1, 'x'))
    , check "a (strings)" "b" (secondOfPair ("a", "b"))
    , check "b" ('x', 1) (swapPair (1, 'x'))
    , check "b (strings)" ("b", "a") (swapPair ("a", "b"))
    , check "c" 6 (applyTo 5 (+ 1))
    , check "c (types)" 3 (applyTo "abc" length)
    , check "d" 12 (pipe2 (+ 1) (* 2) 5)
    , check "d (types)" "3" (pipe2 length show "abc")
    , check "e" 5 (totalLength ["ab", "cde"])
    , check "e (edge)" 0 (totalLength [])
    , check "f" ("abc", 3) (pairWith length "abc")
    , check "f (numbers)" (4, 8) (pairWith (* 2) 4)
    , check "g" "yes" (pick True "yes" "no")
    , check "g (false)" "no" (pick False "yes" "no")
    , check "h" [3, 1] (pricesOf ["abc", "d"] length)
    , check "h (edge)" [] (pricesOf [] length)
    , check "i" 7 (orderCost length [("ab", 2), ("cde", 1)])
    , check "i (edge)" 0 (orderCost length [])
    , check "j" [6, 10] (applyAll [(+ 1), (* 2)] 5)
    , check "j (edge)" [] (applyAll ([] :: [Int -> Int]) 5)
    , check "k" 9 (flipArgs (-) 1 10)
    , check "k (types)" "ab" (flipArgs take "abc" 2)
    , check "l" 1 (curryPair fst 1 'x')
    , check "l (sum)" 5 (curryPair (\p -> fst p + snd p) 2 3)
    ]

-- $> main
