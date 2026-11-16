-- | Set 1, Module C: Hoogle
--
-- Hoogle (https://hoogle.haskell.org) searches Haskell libraries by name,
-- type, and words in documentation. Use it to discover candidates, then
-- read their documentation to decide whether they do what you need.
--
-- The signatures below describe how WE want to use a function. They are
-- useful search queries, not necessarily the exact types shown in results.
-- Library functions often have more general types. For example, searching
-- @[a] -> Int@ can lead to length, whose type is:
--
-- > length :: Foldable t => t a -> Int
--
-- Read this as: count the elements in a container t that supports folding.
-- Lists are one such container, so length works with our list signature.
-- You do not need to understand folding yet to use this specialization.
-- A lowercase letter such as a stands for a type, used consistently;
-- constraints before => describe capabilities that type must support.
-- For example, Ord a means values of type a can be compared for ordering.
-- String and [Char] are two spellings of the same type.
--
-- Search workflow:
--
-- 1. Try the requested signature (without the function name or ::).
--    Hoogle can return more general matches; do not require identical text.
-- 2. If the results are unhelpful, replace a concrete type with a type
--    variable, or try words from the task's description. Result order and
--    available packages can vary; no particular ranking is required.
-- 3. Open the candidate's docs. Check its behaviour, argument order, module,
--    and restrictions such as requiring a nonempty list. A matching type
--    alone does not guarantee the right behaviour.
-- 4. Replace todo with the function you found, keeping the given signature.
--    The required imports are already below. Run main to check examples;
--    passing them is not a substitute for reading the docs.
--
-- Each task states the requested use and suggests a search. Task j combines
-- a library function with list syntax, explained there.
module Set01.C_Hoogle where

import Data.Char
import Data.List
import Data.Maybe
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Requested use: count the elements of a list. Search: [a] -> Int
-- Read the docs for length, even if its displayed type mentions Foldable.
-- Specializing the container to lists gives the signature below.
-- For example, exampleCount "abc" is 3 and exampleCount [] is 0.
exampleCount :: [a] -> Int
exampleCount = length

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Return the biggest number in a NONEMPTY list of Int.
-- Try searching [Int] -> Int; if needed, try [a] -> a or "largest element".
-- The candidate may support other ordered types and containers as well.
-- Read its empty-list warning: this task only requires nonempty inputs.
-- For example, [3, 9, 2] gives 9 and [-5, -1, -7] gives -1.
exA :: [Int] -> Int
-- SOLUTION-BEGIN
exA = maximum
-- SOLUTION-END

-- - [ ] **b** Return the same list elements in the opposite order.
-- Search: [a] -> [a]. An empty list should stay empty.
exB :: [a] -> [a]
-- SOLUTION-BEGIN
exB = reverse
-- SOLUTION-END

-- - [ ] **c** Return the first n elements of a list, preserving order.
-- Search: Int -> [a] -> [a]. If n exceeds the length, return the whole
-- list; if n is zero or negative, return an empty list. Check the docs.
exC :: Int -> [a] -> [a]
-- SOLUTION-BEGIN
exC = take
-- SOLUTION-END

-- - [ ] **d** Keep EVERY element that passes a predicate, in original order
-- (not just matching elements at the start). Search: (a -> Bool) -> [a] -> [a]
-- A predicate is a function returning Bool. For example, with even and
-- [1, 2, 3, 4], the result should be [2, 4].
exD :: (a -> Bool) -> [a] -> [a]
-- SOLUTION-BEGIN
exD = filter
-- SOLUTION-END

-- - [ ] **e** Join all the inner lists into one, preserving their order.
-- Search: [[a]] -> [a]. Empty inner lists contribute no elements, and an
-- empty outer list gives an empty result.
exE :: [[a]] -> [a]
-- SOLUTION-BEGIN
exE = concat
-- SOLUTION-END

-- - [ ] **f** Sort a list of Int from smallest to largest. Keep duplicates.
-- Search: [Int] -> [Int]; if needed, try [a] -> [a] or "sort".
-- Expect an ordering constraint in the library type, not specifically Int.
exF :: [Int] -> [Int]
-- SOLUTION-BEGIN
exF = sort
-- SOLUTION-END

-- - [ ] **g** Split text into words separated by whitespace (including
-- spaces, tabs, and newlines). Search: String -> [String]. Repeated or
-- surrounding whitespace must not produce empty words; empty text gives [].
exG :: String -> [String]
-- SOLUTION-BEGIN
exG = words
-- SOLUTION-END

-- - [ ] **h** Is a character one of the ASCII digits '0' through '9'?
-- Search: Char -> Bool, or "digit". Read the docs: character classifiers
-- differ on which Unicode characters count. Other characters give False.
exH :: Char -> Bool
-- SOLUTION-BEGIN
exH = isDigit
-- SOLUTION-END

-- - [ ] **i** Return the larger of two Int inputs (or their value if equal).
-- Search: Int -> Int -> Int; if needed, try a -> a -> a or "larger".
-- The library function may work for any ordered type, not just Int.
exI :: Int -> Int -> Int
-- SOLUTION-BEGIN
exI = max
-- SOLUTION-END

-- - [ ] **j** Pair each list element with its position, starting from 0.
-- Requested use: [a] -> [(Int, a)]. For "ab", return [(0, 'a'), (1, 'b')].
-- Do not assume Hoogle has a single function with that exact signature.
-- Build this answer from two pieces:
--
-- 1. Search [a] -> [b] -> [(a, b)] for a function that pairs corresponding
--    elements of two lists. Read what happens when their lengths differ.
-- 2. The expression [0 ..] is Haskell syntax for the infinite list
--    0, 1, 2, ... . It is syntax, not a function to find on Hoogle. Only
--    the positions needed for the input list should appear in the result.
--
-- Write exJ xs = ... using the pairing function, [0 ..], and xs. Put the
-- positions first in each pair. The given signature makes them Int.
exJ :: [a] -> [(Int, a)]
-- SOLUTION-BEGIN
exJ xs = zip [0 ..] xs
-- SOLUTION-END

-- - [ ] **k** Given a default Int and a Maybe Int, return the value inside
-- Just, or the default if it is Nothing. Search: Int -> Maybe Int -> Int;
-- if needed, generalize it to a -> Maybe a -> a.
-- Read the docs to confirm the argument order: the default comes FIRST.
-- For example, exK 10 (Just 3) is 3, and exK 10 Nothing is 10.
exK :: Int -> Maybe Int -> Int
-- SOLUTION-BEGIN
exK = fromMaybe
-- SOLUTION-END

-- - [ ] **l** Join strings with exactly one space BETWEEN adjacent entries,
-- with no extra space added at the end. Search: [String] -> String.
-- Empty entries are still entries: ["a", "", "b"] gives "a  b".
-- An empty list gives "". This does not undo all whitespace changes in g.
exL :: [String] -> String
-- SOLUTION-BEGIN
exL = unwords
-- SOLUTION-END

-- MENTOR: Ask the learner to show a Hoogle query and explain why a candidate fits. If type search is unhelpful, encourage generalizing the query or using documentation keywords; do not require a particular result ranking.
-- MENTOR: Exercises a, e, f, i: compare the requested signature with the library's more general type. Explain specialization without demanding mastery of Foldable or typeclasses yet. A different displayed type is not a failed search.
-- MENTOR: Exercise a deliberately excludes empty lists. Ask what the documentation says about maximum [] and why there is no biggest Int in an empty list. Do not invent a default value.
-- MENTOR: Exercises b, c, d, i: several candidates have compatible types. Ask how documentation and examples distinguish them; in d, contrast filter with takeWhile.
-- MENTOR: Exercise j combines zip with range syntax. Do not claim no single library function can do this. Explain that zip stops at the shorter input, so a finite input works with infinite positions.
-- MENTOR: Exercise k: the type shows the Maybe argument's position, but the type alone does not prove how the default Int is used. Confirm the behaviour and order from documentation and examples.
-- MENTOR: Exercises g, h, l: read precise library semantics for whitespace, ASCII digits versus other numeric characters, and separators rather than inferring them from function names.

main :: IO ()
main =
  runChecks "Set 1 / C_Hoogle"
    [ check "a" 9 (exA [3, 9, 2])
    , check "a (negative)" (-1) (exA [-5, -1, -7])
    , check "a (singleton)" 4 (exA [4])
    , check "b" "cba" (exB "abc")
    , check "b (numbers)" [3, 2, 1] (exB [1, 2, 3 :: Int])
    , check "b (empty)" ([] :: [Int]) (exB [])
    , check "c" [1, 2] (exC 2 [1, 2, 3 :: Int])
    , check "c (longer)" [1, 2] (exC 5 [1, 2 :: Int])
    , check "c (zero)" ([] :: [Int]) (exC 0 [1, 2])
    , check "c (negative)" ([] :: [Int]) (exC (-1) [1, 2])
    , check "c (empty)" ([] :: [Int]) (exC 2 [])
    , check "d" [2, 4] (exD even [1, 2, 3, 4 :: Int])
    , check "d (none)" ([] :: [Int]) (exD even [1, 3])
    , check "d (empty)" ([] :: [Int]) (exD even [])
    , check "e" [1, 2, 3] (exE [[1], [2, 3 :: Int]])
    , check "e (empty inner)" [1, 2] (exE [[], [1], [], [2 :: Int]])
    , check "e (empty outer)" ([] :: [Int]) (exE [])
    , check "f" [1, 2, 3] (exF [3, 1, 2])
    , check "f (duplicates)" [-2, 1, 1, 3] (exF [1, 3, -2, 1])
    , check "f (empty)" [] (exF [])
    , check "g" ["hello", "big", "world"] (exG "hello big world")
    , check "g (whitespace)" ["hello", "world", "again"] (exG " \thello  world\nagain ")
    , check "g (empty)" [] (exG "")
    , check "g (only whitespace)" [] (exG " \t\n")
    , check "h" True (exH '7')
    , check "h (zero)" True (exH '0')
    , check "h (nine)" True (exH '9')
    , check "h (letter)" False (exH 'x')
    , check "h (space)" False (exH ' ')
    , check "h (before zero)" False (exH '/')
    , check "h (after nine)" False (exH ':')
    , check "h (non-ASCII digit)" False (exH '\x0663')
    , check "i" 8 (exI 3 8)
    , check "i (swapped)" 8 (exI 8 3)
    , check "i (negative)" (-2) (exI (-2) (-5))
    , check "i (equal)" 4 (exI 4 4)
    , check "j" [(0, 'a'), (1, 'b'), (2, 'c')] (exJ "abc")
    , check "j (empty)" ([] :: [(Int, Char)]) (exJ "")
    , check "j (numbers)" [(0, 8), (1, 8)] (exJ [8, 8 :: Int])
    , check "k" 5 (exK 0 (Just 5))
    , check "k (nothing)" 0 (exK 0 Nothing)
    , check "k (nonzero default)" 10 (exK 10 Nothing)
    , check "k (prefer just)" 3 (exK 10 (Just 3))
    , check "l" "a b c" (exL ["a", "b", "c"])
    , check "l (empty)" "" (exL [])
    , check "l (singleton)" "a" (exL ["a"])
    , check "l (empty entry)" "a  b" (exL ["a", "", "b"])
    ]

-- $> main
