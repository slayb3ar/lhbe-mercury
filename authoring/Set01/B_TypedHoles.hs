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
-- In exercises a-e and g, put the starting expression in the named
-- definition, read the hole warnings, then fill the holes to match the goal.
-- Exercise f is different: inspect a temporary definition, then report the
-- hole's type as text. Follow its steps below.
-- Holes are only temporary: your final answers must have none left.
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

-- - [ ] **f** Report a hole's type as text; do NOT put the map expression
-- in exF. This task asks what GHC reports, not for a completed computation.
--
-- 1. Temporarily add these two lines at the top level of this module
--    (without the leading comment markers):
--
-- > probeF :: [Int]
-- > probeF = map _ ["a", "bb"]
--
-- 2. Reload the module and find the warning for probeF. Read the type after
--    "Found hole: _ ::". Report the hole's type, NOT probeF's result [Int].
-- 3. Replace exF = todo below with exF = "...", putting that type inside
--    the quotes. For example, a hole reported as Bool -> Bool would be
--    written "Bool -> Bool". That is a formatting example, not this answer.
-- 4. Delete the temporary probeF signature and definition.
--
-- exF has type String because your answer is TEXT describing a type.
exF :: String
-- SOLUTION-BEGIN
exF = "String -> Int"
-- SOLUTION-END

-- - [ ] **g** Double every number, keeping the nested list structure.
-- Goal: [[2, 4], [6]]. Work through these stages in the exG definition below;
-- keep its existing signature and use only one exG definition at a time.
--
-- 1. Replace exG = todo with:
--
-- > exG = map _ [[1, 2], [3]]
--
-- Reload and read the hole's type. The outer map processes one INNER LIST
-- at a time, so the missing function must transform a whole inner list.
-- 2. To process the numbers inside each list, replace the hole with map _:
--
-- > exG = map (map _) [[1, 2], [3]]
--
-- Reload and read the NEW hole's type. This inner map processes one NUMBER
-- at a time. Notice how the missing function's input and output changed.
-- 3. Replace the remaining underscore with a helper from this module that
-- produces the requested result. Run main to check; leave no holes.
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
