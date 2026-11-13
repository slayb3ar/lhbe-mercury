-- | Set 1, Module C: Hoogle
--
-- Hoogle (https://hoogle.haskell.org) searches Haskell libraries by name OR
-- BY TYPE. Searching by type is the superpower: if you know what goes in and
-- what comes out, Hoogle finds the function.
--
-- Example: you need a function that takes a list and gives back its length.
-- Search @[a] -> Int@. Among the results you will see @length@.
--
-- Each exercise below gives a type and a description. Search the type on
-- Hoogle, look through the results, and pick the function that does what the
-- description says. Several functions often share one type, so read the
-- descriptions. Then use it as your answer. Imports are already at the top.
--
-- Try these Hoogle skills as you go:
--
-- * search by type with letters for unknown types (@a@, @b@);
-- * read the one-line description on each result;
-- * click through to see the full docs and examples;
-- * if nothing matches directly, combine two functions.
module Set01.C_Hoogle where

import Data.Char
import Data.List
import Data.Maybe
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Type: @[a] -> Int@. Description: "How many elements?"
-- Hoogle search @[a] -> Int@ gives 'length' near the top.
exampleCount :: [a] -> Int
exampleCount = length

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Type @[Int] -> Int@. The biggest number in the list.
exA :: [Int] -> Int
-- SOLUTION-BEGIN
exA = maximum
-- SOLUTION-END

-- - [ ] **b** Type @[a] -> [a]@. The same elements in the opposite order.
exB :: [a] -> [a]
-- SOLUTION-BEGIN
exB = reverse
-- SOLUTION-END

-- - [ ] **c** Type @Int -> [a] -> [a]@. The first n elements.
exC :: Int -> [a] -> [a]
-- SOLUTION-BEGIN
exC = take
-- SOLUTION-END

-- - [ ] **d** Type @(a -> Bool) -> [a] -> [a]@. Keep every element that
-- passes the test (not just the ones at the start).
exD :: (a -> Bool) -> [a] -> [a]
-- SOLUTION-BEGIN
exD = filter
-- SOLUTION-END

-- - [ ] **e** Type @[[a]] -> [a]@. Join all the inner lists into one.
exE :: [[a]] -> [a]
-- SOLUTION-BEGIN
exE = concat
-- SOLUTION-END

-- - [ ] **f** Type @[Int] -> [Int]@. Smallest to largest.
exF :: [Int] -> [Int]
-- SOLUTION-BEGIN
exF = sort
-- SOLUTION-END

-- - [ ] **g** Type @String -> [String]@. Split text into words.
exG :: String -> [String]
-- SOLUTION-BEGIN
exG = words
-- SOLUTION-END

-- - [ ] **h** Type @Char -> Bool@. Is the character a digit (0 to 9)?
exH :: Char -> Bool
-- SOLUTION-BEGIN
exH = isDigit
-- SOLUTION-END

-- - [ ] **i** Type @Int -> Int -> Int@. The larger of two numbers.
exI :: Int -> Int -> Int
-- SOLUTION-BEGIN
exI = max
-- SOLUTION-END

-- - [ ] **j** Type @[a] -> [(Int, a)]@. Pair every element with its
-- position, starting from 0. No single function does this. Hoogle for the
-- pieces: a function that pairs two lists, and a way to write "0, 1, 2, ...".
exJ :: [a] -> [(Int, a)]
-- SOLUTION-BEGIN
exJ xs = zip [0 ..] xs
-- SOLUTION-END

-- - [ ] **k** Type @Int -> Maybe Int -> Int@. The number inside the Just,
-- or the default (first argument) if it is Nothing.
exK :: Int -> Maybe Int -> Int
-- SOLUTION-BEGIN
exK = fromMaybe
-- SOLUTION-END

-- - [ ] **l** Type @[String] -> String@. Join the strings with a single
-- space between them.
exL :: [String] -> String
-- SOLUTION-BEGIN
exL = unwords
-- SOLUTION-END

-- MENTOR: The learner must reach for Hoogle first, not an LLM or web search. If they say they "just knew" a function, ask what its type is and how they'd check.
-- MENTOR: Exercises b, c, d, i: Hoogle shows several functions with each type; the description and tests choose. Ask "which others had that type, and what would they have done instead?"
-- MENTOR: Exercise j: first exercise where no single result matches. Watch whether the learner searches for the two parts (zip, a range) separately.
-- MENTOR: Exercise k: the argument order is the lesson. Ask how the type tells us which Int is the default.
-- MENTOR: Ask every learner how many Hoogle results they scanned before choosing. Target: quick, targeted scanning by type.

main :: IO ()
main =
  runChecks "Set 1 / C_Hoogle"
    [ check "a" 9 (exA [3, 9, 2])
    , check "a (negative)" (-1) (exA [-5, -1, -7])
    , check "b" "cba" (exB "abc")
    , check "b (numbers)" [3, 2, 1] (exB [1, 2, 3 :: Int])
    , check "c" [1, 2] (exC 2 [1, 2, 3 :: Int])
    , check "d" [2, 4] (exD even [1, 2, 3, 4 :: Int])
    , check "e" [1, 2, 3] (exE [[1], [2, 3 :: Int]])
    , check "f" [1, 2, 3] (exF [3, 1, 2])
    , check "g" ["hello", "big", "world"] (exG "hello big world")
    , check "h" True (exH '7')
    , check "h (letter)" False (exH 'x')
    , check "h (space)" False (exH ' ')
    , check "i" 8 (exI 3 8)
    , check "i (swapped)" 8 (exI 8 3)
    , check "j" [(0, 'a'), (1, 'b'), (2, 'c')] (exJ "abc")
    , check "k" 5 (exK 0 (Just 5))
    , check "k (nothing)" 0 (exK 0 Nothing)
    , check "l" "a b c" (exL ["a", "b", "c"])
    ]

-- $> main
