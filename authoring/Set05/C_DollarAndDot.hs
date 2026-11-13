-- | Set 5, Module C: ($) and (.)
--
-- Two operators that save brackets and let you build functions out of
-- functions.
--
-- > f $ x = f x          -- ($) :: (a -> b) -> a -> b,   infixr 0
-- > (f . g) x = f (g x)  -- (.) :: (b -> c) -> (a -> b) -> a -> c,   infixr 9
--
-- @$@ binds as loosely as possible, so everything on its right is the
-- argument: @sum $ map f xs@ means @sum (map f xs)@. It is an ordinary
-- function, so it can be passed around or sectioned: @($ 3)@ means
-- @\\f -> f 3@.
--
-- @.@ (said "compose") joins two functions into one: run @g@, then @f@ on
-- its result, as you wrote yourself in Set 1. @sum . map f@ is a function
-- waiting for a list.
--
-- /Point-free style/ defines a function without naming its argument,
-- using @.@ and eta reduction (Set 1, Module E):
--
-- > totalEven xs = sum (filter even xs)
-- > totalEven    = sum . filter even
--
-- Some exercises tell you which form to use. The tests pass either way, so
-- your mentor checks the code.
module Set05.C_DollarAndDot where

import Data.Char (isDigit, toUpper)
import Lhbe.Check

shout :: String -> String
shout s = map toUpper s

isShort :: String -> Bool
isShort s = length s < 5

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Brackets replaced by @$@: what follows the dollar is one argument.
totalEven :: [Int] -> Int
totalEven xs = sum $ filter even xs

-- The same function, point-free: no @xs@, and a dot between two functions.
totalEvenPointFree :: [Int] -> Int
totalEvenPointFree = sum . filter even

-- ---------------------------------------------------------------------
-- Exercises: ($)
-- ---------------------------------------------------------------------

-- - [ ] **a** Rewrite with @$@ in place of the brackets.
doubledSum :: [Int] -> Int
-- SOLUTION-BEGIN stub: doubledSum xs = sum (map (* 2) xs)
doubledSum xs = sum $ map (* 2) xs
-- SOLUTION-END

-- - [ ] **b** Rewrite as a chain of @$@, with no brackets around the
-- function calls.
topShortNames :: [String] -> [String]
-- SOLUTION-BEGIN stub: topShortNames names = take 2 (filter isShort (map shout names))
topShortNames names = take 2 $ filter isShort $ map shout names
-- SOLUTION-END

-- - [ ] **c** Apply every function in the list to the value:
-- @applyToAll 3 [(+ 1), (* 2)]@ is @[4, 6]@. Pass a section of @$@ to `map`.
applyToAll :: a -> [a -> b] -> [b]
-- SOLUTION-BEGIN
applyToAll x fs = map ($ x) fs
-- SOLUTION-END

-- - [ ] **d** Pair functions with values one by one:
-- @applyEach [(+ 1), (* 2)] [10, 20]@ is @[11, 40]@. Use `zipWith` and
-- pass @($)@ itself.
applyEach :: [a -> b] -> [a] -> [b]
-- SOLUTION-BEGIN
applyEach fs xs = zipWith ($) fs xs
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: (.)
-- ---------------------------------------------------------------------

-- - [ ] **e** Which of these does NOT compile? A: @length $ map show [1, 2, 3]@
-- B: @length . map show [1, 2, 3]@ C: @(length . map show) [1, 2, 3]@.
-- Answer with the letter, then try them, and read the error of the one that
-- fails.
doesNotCompile :: Char
-- SOLUTION-BEGIN
doesNotCompile = 'B'
-- SOLUTION-END

-- - [ ] **f** Predict the three results, then check in GHCi:
-- @negate $ 2 + 3@, @negate . abs $ (-4)@, @abs . negate $ 3 + 4@.
precedences :: [Int]
-- SOLUTION-BEGIN
precedences = [-5, -4, 7]
-- SOLUTION-END

-- - [ ] **g** Does the list have any elements? Compose two functions you
-- already know: no argument name.
hasItems :: [a] -> Bool
-- SOLUTION-BEGIN
hasItems = not . null
-- SOLUTION-END

-- - [ ] **h** Is the name longer than five characters? Compose a section
-- with `length`: no argument name.
isLongName :: String -> Bool
-- SOLUTION-BEGIN
isLongName = (> 5) . length
-- SOLUTION-END

-- - [ ] **i** Eta-reduce, using @.@: remove @s@.
countDigits :: String -> Int
-- SOLUTION-BEGIN stub: countDigits s = length (filter isDigit s)
countDigits = length . filter isDigit
-- SOLUTION-END

-- - [ ] **j** Eta-reduce: remove @x@. The result applies @f@ twice.
-- This behaviour comes from the task, not the type alone: ignoring f or
-- applying it once or three times also inhabits this type.
twice :: (a -> a) -> a -> a
-- SOLUTION-BEGIN stub: twice f x = f (f x)
twice f = f . f
-- SOLUTION-END

-- - [ ] **k** Double every number, add them up, and show the total. Write
-- it first as a chain of dots that ends with @$ xs@. Then eta-reduce it so
-- that neither @$@ nor @xs@ remains.
describeTotal :: [Int] -> String
-- SOLUTION-BEGIN
describeTotal = show . sum . map (* 2)
-- SOLUTION-END

-- - [ ] **l** Compose a whole list of functions into one, with the first in
-- the list applied LAST. @composeAll [(+ 1), (* 2)] 5@ is @11@. The empty
-- list gives @id@. Use recursion, and @.@ in the second equation.
composeAll :: [a -> a] -> a -> a
-- SOLUTION-BEGIN
composeAll [] = id
composeAll (f : fs) = f . composeAll fs
-- SOLUTION-END

-- - [ ] **m** Stretch: add a number to every element, with no argument
-- names at all, using only @map@, @(+)@ and @.@. Work out the types of
-- @(+)@ and @map . (+)@ in GHCi first. Would you let this into a code
-- base? Why or why not?
addToAll :: Int -> [Int] -> [Int]
-- SOLUTION-BEGIN
addToAll = map . (+)
-- SOLUTION-END

-- MENTOR: Returning to eta reduction from Set 1: ask the learner to say why `sum (map f xs)` cannot lose `xs` without `.` or `$`, and what `.` adds. Ask them to say each point-free definition back in words, in order of execution (right to left).
-- MENTOR: `$` is an ordinary function. Ask for `:t ($)` and `:t (.)`, and ask the learner to explain what `map ($ 3)` does. Ask when `$` is better than brackets and when it is worse.
-- MENTOR: Exercises e and f: the learner must read the type error of B in full and say what GHC thinks `map show [1,2,3]` is. Ask them why `f . g x` and `f $ g x` mean different things.
-- MENTOR: Exercises a, b, i, j, k pass the tests whatever form is used. Check the PR for the requested form, and that no unused argument name or stray `$` remains.
-- MENTOR: Exercise m: the readability limit. Ask a teammate-six-months-from-now question, ask whether they can tell the argument order from the code, and what name or comment would help. Do not rule; let them decide and defend it.

main :: IO ()
main =
  runChecks "Set 5 / C_DollarAndDot"
    [ check "a" 12 (doubledSum [1, 2, 3])
    , check "a (empty)" 0 (doubledSum [])
    , check "b" ["ADA", "BO"] (topShortNames ["ada", "alexander", "bo", "cy", "di"])
    , check "b (order)" ["BO", "CY"] (topShortNames ["alexander", "zachariah", "bo", "cy"])
    , check "c" [4, 6] (applyToAll 3 [(+ 1), (* 2)])
    , check "c (empty)" [] (applyToAll (3 :: Int) ([] :: [Int -> Int]))
    , check "d" [11, 40] (applyEach [(+ 1), (* 2)] [10, 20])
    , check "d (uneven)" [2] (applyEach [(+ 1)] [1, 2, 3])
    , check "e" 'B' doesNotCompile
    , check "f" [-5, -4, 7] precedences
    , check "g" True (hasItems [1 :: Int])
    , check "g (empty)" False (hasItems "")
    , check "h" True (isLongName "Alexander")
    , check "h (short)" False (isLongName "Bo")
    , check "h (boundary)" False (isLongName "Alice")
    , check "i" 3 (countDigits "a1b22")
    , check "i (none)" 0 (countDigits "abc")
    , check "j" 16 (twice (+ 3) 10)
    , check "j (strings)" "aa" (twice ('a' :) "")
    , check "k" "12" (describeTotal [1, 2, 3])
    , check "k (empty)" "0" (describeTotal [])
    , check "l" 11 (composeAll [(+ 1), (* 2)] 5)
    , check "l (order)" 12 (composeAll [(* 2), (+ 1)] 5)
    , check "l (empty)" 5 (composeAll [] 5)
    , check "m" [3, 4] (addToAll 2 [1, 2])
    , check "m (zero)" [5] (addToAll 0 [5])
    ]

-- $> main
