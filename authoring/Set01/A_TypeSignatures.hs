{-# OPTIONS_GHC -fdefer-type-errors #-}
-- | Set 1, Module A: Type signatures
--
-- A type signature says what a function takes and what it gives back:
--
-- > isBig :: Int -> Bool
-- > isBig n = n > 100
--
-- GHC can work out many types by itself, but you will read and write
-- signatures all day, so we practice. Here the functions are already written
-- but have NO signature. Your job is to predict each type from the code,
-- write the signature above the function, and check it.
--
-- How to check: use @:t exA@ in GHCi, or read the test result. The test
-- compares your type with the expected one. Where more than one type would
-- work (say Int or Double), use Int for whole numbers and Double for
-- fractions. GHC writes String as [Char]; that is the same type, so either
-- spelling is fine in your signature.
--
-- This module uses a GHC flag that turns type errors into test failures
-- (instead of stopping everything), so the other exercises keep running while
-- one is unfinished. The real error is still shown in the compiler output.
-- Read it: it usually tells you what GHC expected.
--
-- Try to predict the type before you ask GHC. Note down your confidence.
module Set01.A_TypeSignatures where

import Data.Maybe (fromMaybe)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Reading the code: @n > 100@ compares n with 100, so n is a number, and the
-- result of > is a Bool. So: Int -> Bool.
isBig :: Int -> Bool
isBig n = n > 100

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Add a signature.
-- SOLUTION-BEGIN stub: none
exA :: Int -> Int
-- SOLUTION-END
exA n = n + 1

-- - [ ] **b** Add a signature.
-- SOLUTION-BEGIN stub: none
exB :: String -> Int
-- SOLUTION-END
exB s = length s

-- - [ ] **c** Add a signature. Two inputs means two arrows. Use Int.
-- SOLUTION-BEGIN stub: none
exC :: Int -> Int -> Int
-- SOLUTION-END
exC a b = a * 2 + b

-- - [ ] **d** Add a signature. The result is a pair. Use Int for the number.
-- SOLUTION-BEGIN stub: none
exD :: String -> Int -> (String, Int)
-- SOLUTION-END
exD name n = (name ++ "!", n + 1)

-- - [ ] **e** Add a signature. Use Int for the numbers.
-- SOLUTION-BEGIN stub: none
exE :: [Int] -> Int
-- SOLUTION-END
exE xs = sum (take 2 xs)

-- - [ ] **f** Add a signature. Use Int for the numbers.
-- SOLUTION-BEGIN stub: none
exF :: [Int] -> [String]
-- SOLUTION-END
exF xs = map show xs

-- - [ ] **g** Add a signature. The first input is itself a function; use
-- brackets around its type. Use Int everywhere.
-- SOLUTION-BEGIN stub: none
exG :: (Int -> Int) -> Int -> Int
-- SOLUTION-END
exG f x = f (f x)

-- - [ ] **h** Add a signature. Use Int for the numbers.
-- SOLUTION-BEGIN stub: none
exH :: Maybe Int -> Int
-- SOLUTION-END
exH mx = fromMaybe 0 mx

-- - [ ] **i** Add a signature. `/` works on fractional numbers, so use Double.
-- SOLUTION-BEGIN stub: none
exI :: Double -> Double -> Double
-- SOLUTION-END
exI a b = a / b

-- - [ ] **j** Add a signature.
-- SOLUTION-BEGIN stub: none
exJ :: Char -> String
-- SOLUTION-END
exJ c = [c, c]

-- - [ ] **k** Add a signature. Use Int for the numbers.
-- SOLUTION-BEGIN stub: none
exK :: (Int -> Bool) -> [Int] -> [Int]
-- SOLUTION-END
exK p xs = filter p xs

-- MENTOR: First check the flag works as described: with a signature missing, the module should still load, the test shows [!] with an exception, and the compiler shows an ambiguity warning. If the module refuses to load instead, remove the OPTIONS_GHC pragma; the exercises still work but become all-or-nothing.
-- MENTOR: The tests can only force a signature where the code is still polymorphic without one (every exercise here is, on purpose). If you add an exercise whose body is fully monomorphic (e.g. only Bool or String operations), the test passes with no signature and the learner can skip it; check those in PR review.
-- MENTOR: Ask for a prediction BEFORE the learner checks with :t, and a confidence level ("not too sure / pretty sure / no idea").
-- MENTOR: Exercise e: a learner may write `Num a => [a] -> a`, which is a fine signature but fails the test. Ask why the test might want a concrete type (it needs a type to print).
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
