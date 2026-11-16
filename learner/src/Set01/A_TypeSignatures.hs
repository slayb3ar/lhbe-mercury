{-# OPTIONS_GHC -fdefer-type-errors #-}

{- | Set 1, Module A: Type signatures

A type signature says what a function takes and what it gives back:

> isBig :: Int -> Bool
> isBig n = n > 100

GHC can work out many types by itself, but you will read and write
signatures all day, so we practice. Here the functions are already written
but have NO signature. Your job is to predict each type from the code,
write the signature above the function, and check it.

How to check: use @:t exA@ in GHCi, or read the test result. The test
compares your type with the expected one. Where more than one type would
work (say Int or Double), use Int for whole numbers and Double for
fractions. GHC writes String as [Char]; that is the same type, so either
spelling is fine in your signature.

This module uses a GHC flag that turns type errors into test failures
(instead of stopping everything), so the other exercises keep running while
one is unfinished. The real error is still shown in the compiler output.
Read it: it usually tells you what GHC expected.

Try to predict the type before you ask GHC. Note down your confidence.
-}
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
exA :: Int -> Int
exA n = n + 1

-- - [ ] **b** Add a signature.
exB :: [Char] -> Int
exB s = length s

-- - [ ] **c** Add a signature. Two inputs means two arrows. Use Int.
exC :: Int -> Int -> Int
exC a b = a * 2 + b

-- - [ ] **d** Add a signature. The result is a pair. Use Int for the number.
exD :: [Char] -> Int -> ([Char], Int)
exD name n = (name ++ "!", n + 1)

-- - [ ] **e** Add a signature. Use Int for the numbers.
exE :: [Int] -> Int
exE xs = sum (take 2 xs)

-- - [ ] **f** Add a signature. Use Int for the numbers.
exF xs = map show xs

-- - [ ] **g** Add a signature. The first input is itself a function; use
-- brackets around its type. Use Int everywhere.
exG f x = f (f x)

-- - [ ] **h** Add a signature. Use Int for the numbers.
exH :: Maybe Int -> Int
exH mx = fromMaybe 0 mx

-- - [ ] **i** Add a signature. `/` works on fractional numbers, so use Double.
exI :: Double -> Double -> Double
exI a b = a / b

-- - [ ] **j** Add a signature.
exJ c = [c, c]

-- - [ ] **k** Add a signature. Use Int for the numbers.
exK p xs = filter p xs

main :: IO ()
main =
    runChecks
        "Set 1 / A_TypeSignatures"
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
