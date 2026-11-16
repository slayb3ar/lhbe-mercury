{-# OPTIONS_GHC -fdefer-type-errors #-}
-- | Set 1, Module A: Type signatures
--
-- A type signature says what a function takes and what it gives back:
--
-- > isBig :: Int -> Bool
-- > isBig n = n > 100
--
-- Goal: translate a requested use into a concrete type signature. Each
-- exercise gives you working code and tells you which input types to use.
-- Write a signature above the function, working out the result from the code.
-- This is NOT an exercise in finding the most general type GHC can infer.
--
-- The same implementation can have several valid signatures. For example,
-- @increment n = n + 1@ can have type Int -> Int or Double -> Double.
-- Without a signature, GHC infers Num a => a -> a: it works for any type a
-- that supports numeric operations. Choosing Int -> Int restricts that
-- flexibility; it does not mean the code could only ever work with Int.
-- You will practise type variables and constraints in later modules.
--
-- How to check: after adding your signature, use @:t exA@ in GHCi and run
-- main. The tests expect the particular concrete types requested here, not
-- every valid signature. A different valid signature may fail these tests
-- without being wrong Haskell. Before adding a signature, @:t@ may show a
-- more general type, with type variables or constraints like Num a =>.
-- GHC writes String as [Char]; either spelling is fine in your signature.
--
-- This module uses a GHC flag that turns type errors into test failures
-- (instead of stopping everything), so the other exercises keep running while
-- one is unfinished. The real error is still shown in the compiler output.
-- Read it: it usually tells you what GHC expected.
--
-- Use each task's requested inputs to work out a signature before asking
-- GHC. Note down your confidence.
module Set01.A_TypeSignatures where

import Data.Maybe (fromMaybe)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Requirement: take an Int and say whether it is greater than 100.
-- The requested input is Int; the comparison returns Bool. So: Int -> Bool.
-- The code would also work with other ordered numeric types. Int is a
-- requirement of this example, not something forced by @n > 100@.
isBig :: Int -> Bool
isBig n = n > 100

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Add a signature. The input is an Int.
-- SOLUTION-BEGIN stub: none
exA :: Int -> Int
-- SOLUTION-END
exA n = n + 1

-- - [ ] **b** Add a signature. The input is a String (a list of Char).
-- SOLUTION-BEGIN stub: none
exB :: String -> Int
-- SOLUTION-END
exB s = length s

-- - [ ] **c** Add a signature. Both inputs are Int. Two inputs means two arrows.
-- SOLUTION-BEGIN stub: none
exC :: Int -> Int -> Int
-- SOLUTION-END
exC a b = a * 2 + b

-- - [ ] **d** Add a signature. The inputs are a String and an Int, in that
-- order. The result is a pair.
-- SOLUTION-BEGIN stub: none
exD :: String -> Int -> (String, Int)
-- SOLUTION-END
exD name n = (name ++ "!", n + 1)

-- - [ ] **e** Add a signature. The input is a list of Int.
-- SOLUTION-BEGIN stub: none
exE :: [Int] -> Int
-- SOLUTION-END
exE xs = sum (take 2 xs)

-- - [ ] **f** Add a signature. The input is a list of Int.
-- Remember: show converts one value to a String; map produces a list.
-- SOLUTION-BEGIN stub: none
exF :: [Int] -> [String]
-- SOLUTION-END
exF xs = map show xs

-- - [ ] **g** Add a signature. The first input is a function from Int to
-- Int; the second is an Int. Use parentheses around the function's type.
-- SOLUTION-BEGIN stub: none
exG :: (Int -> Int) -> Int -> Int
-- SOLUTION-END
exG f x = f (f x)

-- - [ ] **h** Add a signature. The input is a Maybe Int.
-- SOLUTION-BEGIN stub: none
exH :: Maybe Int -> Int
-- SOLUTION-END
exH mx = fromMaybe 0 mx

-- - [ ] **i** Add a signature. Both inputs are Double.
-- `/` requires a fractional type, but does not specifically require Double.
-- SOLUTION-BEGIN stub: none
exI :: Double -> Double -> Double
-- SOLUTION-END
exI a b = a / b

-- - [ ] **j** Add a signature. The requested input is a Char.
-- The implementation itself has the more general type a -> [a]: any input
-- type works, with list elements of that same type. The name c does not
-- imply Char; choosing Char is a requirement of this task.
-- SOLUTION-BEGIN stub: none
exJ :: Char -> String
-- SOLUTION-END
exJ c = [c, c]

-- - [ ] **k** Add a signature. The first input is a function from Int to
-- Bool; the second is a list of Int.
-- SOLUTION-BEGIN stub: none
exK :: (Int -> Bool) -> [Int] -> [Int]
-- SOLUTION-END
exK p xs = filter p xs

-- MENTOR: First check the flag works as described: with a signature missing, the module should still load, the test shows [!] with an exception, and the compiler shows an ambiguity warning. If the module refuses to load instead, remove the OPTIONS_GHC pragma; the exercises still work but become all-or-nothing.
-- MENTOR: The tests can only force a signature where the code is still polymorphic without one (every exercise here is, on purpose). If you add an exercise whose body is fully monomorphic (e.g. only Bool or String operations), the test passes with no signature and the learner can skip it; check those in PR review.
-- MENTOR: Ask the learner to translate each requested use into a signature BEFORE checking with :t, and give a confidence level. Do not imply that the implementation uniquely determines the requested concrete type.
-- MENTOR: Exercise e: `Num a => [a] -> a` is a valid, more general signature. Explain that this lesson deliberately requests concrete types to practise signature syntax; the test checks that requirement, not all valid Haskell types. Ask which restriction comes from the task and which relationship comes from the code.
-- MENTOR: Exercise g: parentheses in a type are the first real surprise. Ask what `Int -> Int -> Int` vs `(Int -> Int) -> Int` each mean.
-- MENTOR: Exercise k: ask the learner to read the signature aloud as English, then say what they could learn about `exK` from the type alone.

main :: IO ()
main =
  runChecks "Set 1 / A_TypeSignatures"
    [ hasType "a" "Int -> Int" exA
    , hasType "b" "[Char] -> Int" exB
    , hasType "c" "Int -> Int -> Int" exC
    , hasType "d" "[Char] -> Int -> ([Char], Int)" exD
    , hasType "e" "[Int] -> Int" exE
    , hasType "f" "[Int] -> [[Char]]" exF
    , hasType "g" "(Int -> Int) -> Int -> Int" exG
    , hasType "h" "Maybe Int -> Int" exH
    , hasType "i" "Double -> Double -> Double" exI
    , hasType "j" "Char -> [Char]" exJ
    , hasType "k" "(Int -> Bool) -> [Int] -> [Int]" exK
    ]

-- $> main
