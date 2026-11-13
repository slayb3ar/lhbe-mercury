{-# OPTIONS_GHC -fdefer-typed-holes #-}
-- | Set 1, Module B: Typed holes
--
-- When you are not sure what to write, write an underscore @_@ instead. GHC
-- treats it as a "typed hole": it tells you the exact type of the missing
-- piece, and often suggests values in scope that would fit.
--
-- > exA = map _ [1, 2, 3]
--
-- The compiler output will say something like: "Found hole: _ :: Int -> Int",
-- followed by a list of "Valid hole fits include ...". That is GHC doing your
-- type reasoning for you. Read the type, decide what fits, fill the hole.
--
-- Each exercise gives you a starting expression with holes. Type it in as
-- your answer, read the holes, then replace them to match the goal. Holes
-- are only temporary: your final answer must have none left.
--
-- This module defers typed-hole errors, so an unfinished exercise shows its
-- hole details as a warning and the rest of the module still runs.
module Set01.B_TypedHoles where

import Lhbe.Check

-- These helpers are in scope, so GHC may suggest them in "valid hole fits".

double :: Int -> Int
double x = x * 2

addOne :: Int -> Int
addOne x = x + 1

isLong :: String -> Bool
isLong s = length s > 1

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Goal: [10, 20, 30]. We start with @map _ [1, 2, 3]@ and read the hole:
-- it is an Int -> Int (map applies it to each element). We need 'multiply by
-- ten', which is not one of the helpers, so we write it ourselves with a
-- lambda: @\n -> n * 10@. A lambda is a function without a name.
exampleMap :: [Int]
exampleMap = map (\n -> n * 10) [1, 2, 3]

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Goal: [2, 4, 6]. Start from: @exA = map _ [1, 2, 3]@
exA :: [Int]
-- SOLUTION-BEGIN
exA = map double [1, 2, 3]
-- SOLUTION-END

-- - [ ] **b** Goal: "olleh". Start from: @exB = _ "hello"@
-- Several fits may typecheck. How do you choose?
exB :: String
-- SOLUTION-BEGIN
exB = reverse "hello"
-- SOLUTION-END

-- - [ ] **c** Goal: ["bb", "ccc"] (keep the long ones).
-- Start from: @exC = filter _ ["a", "bb", "ccc"]@
exC :: [String]
-- SOLUTION-BEGIN
exC = filter isLong ["a", "bb", "ccc"]
-- SOLUTION-END

-- - [ ] **d** Goal: [(1, 'a'), (2, 'b')]. Start from: @exD = zip _ _@
-- There are two holes. What is the type of each?
exD :: [(Int, Char)]
-- SOLUTION-BEGIN
exD = zip [1, 2] "ab"
-- SOLUTION-END

-- - [ ] **e** Double the number first, then add one: exE 5 is 11, exE 0 is 1.
-- Start from: @exE x = _ (_ x)@
-- Two helpers fit both holes. Types permit either order; use the requested
-- behaviour and a distinguishing input to choose.
exE :: Int -> Int
-- SOLUTION-BEGIN
exE x = addOne (double x)
-- SOLUTION-END

-- - [ ] **f** What is the type of the hole in @map _ ["a", "bb"] :: [Int]@?
-- Put that expression in a scratch definition, read the hole, and write the
-- hole's type here as a String, for example "Int -> Bool".
exF :: String
-- SOLUTION-BEGIN
exF = "String -> Int"
-- SOLUTION-END

-- - [ ] **g** Goal: [[2, 4], [6]]. Start from: @exG = map _ [[1, 2], [3]]@
-- Then fill the hole with something that has its own hole. Read each hole in
-- turn.
exG :: [[Int]]
-- SOLUTION-BEGIN
exG = map (map double) [[1, 2], [3]]
-- SOLUTION-END

-- MENTOR: Check the flag works: an expression with `_` should compile with a warning showing "Found hole" and the rest of the module should still run. If not, remove the OPTIONS_GHC pragma.
-- MENTOR: Ask "what is the type of that hole?" and "how do you know?" every time. The habit matters more than the answer.
-- MENTOR: Exercise b: several functions fit (reverse, id, tail...). Ask how the goal narrows it and how we'd search for "the function that reverses".
-- MENTOR: Exercise e: both orders typecheck. The tests distinguish them (11 vs 12). Ask the learner to predict which fails before running.
-- MENTOR: Exercise g: the first hole is [Int] -> [Int]; filling it with `map _` creates a new hole of type Int -> Int. This is the key moment: holes nest.
-- MENTOR: Look for learners filling holes by guessing and re-running. Redirect: read the hole type first, then decide.

main :: IO ()
main =
  runChecks "Set 1 / B_TypedHoles"
    [ check "a" [2, 4, 6] exA
    , check "b" "olleh" exB
    , check "c" ["bb", "ccc"] exC
    , check "d" [(1, 'a'), (2, 'b')] exD
    , check "e" 11 (exE 5)
    , check "e (zero)" 1 (exE 0)
    , checkWith "f" (\s -> filter (/= ' ') s `elem` ["String->Int", "[Char]->Int"]) exF
    , check "g" [[2, 4], [6]] exG
    ]

-- $> main
