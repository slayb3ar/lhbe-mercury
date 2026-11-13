-- | Set 1, Module D: map and higher-order functions
--
-- A /higher-order function/ is a function that takes another function as an
-- input (or returns one). The most famous is @map@:
--
-- > map :: (a -> b) -> [a] -> [b]
--
-- Read it as: "give me a function from a to b and a list of a, and I give
-- you a list of b, by applying the function to every element."
--
-- > map double [1, 2, 3]   -- [2, 4, 6]
--
-- Functions are values like any other, so you can pass them around. Note
-- that @double@ is passed without an argument: you pass the function
-- itself, not a call to it.
--
-- A /lambda/ is a function written inline, without a name:
-- @\\n -> n * 10@ means "given n, give n * 10".
--
-- Use the type signatures, typed holes and Hoogle from the earlier modules.
module Set01.D_Map where

import Lhbe.Check

-- Helpers you can use.

double :: Int -> Int
double x = x * 2

addOne :: Int -> Int
addOne x = x + 1

shout :: String -> String
shout s = s ++ "!"

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Add one to every element of a list.
addOneToAll :: [Int] -> [Int]
addOneToAll xs = map addOne xs

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Double every element. Use `map` and `double`.
doubleEach :: [Int] -> [Int]
doubleEach = todo

-- - [ ] **b** The length of every String in the list.
lengths :: [String] -> [Int]
lengths = todo

-- - [ ] **c** Shout every String, using `shout`.
shoutAll :: [String] -> [String]
shoutAll = todo

-- - [ ] **d** Negate every number. Find the function on Hoogle by its type.
negateEach :: [Int] -> [Int]
negateEach = todo

-- - [ ] **e** Turn every number into a String.
showAll :: [Int] -> [String]
showAll = todo

-- - [ ] **f** The first letter of every String. A String is a list of Char,
-- so this one gives a String as well.
firstLetters :: [String] -> String
firstLetters = todo

-- - [ ] **g** Is each number even? @evenFlags [1, 2, 3]@ is
-- @[False, True, False]@.
evenFlags :: [Int] -> [Bool]
evenFlags = todo

-- - [ ] **h** Write your own higher-order function: apply the function to
-- the value, then apply it again to the result.
applyTwice :: (a -> a) -> a -> a
applyTwice = todo

-- - [ ] **i** Apply the function twice to every element of the list. Use
-- `map` and your `applyTwice`.
mapTwice :: (a -> a) -> [a] -> [a]
mapTwice = todo

-- - [ ] **j** Write function composition yourself: run @g@ first, then @f@
-- on its result. The types tell you almost everything.
compose :: (b -> c) -> (a -> b) -> a -> c
compose = todo

-- - [ ] **k** Double every number in every inner list.
-- @mapNested [[1, 2], [3]]@ is @[[2, 4], [6]]@. A `map` inside a `map`.
mapNested :: [[Int]] -> [[Int]]
mapNested = todo

-- - [ ] **l** Stretch: apply a function to both parts of every pair.
-- Use a lambda with `fst` and `snd`.
mapBoth :: (a -> b) -> [(a, a)] -> [(b, b)]
mapBoth = todo


main :: IO ()
main =
  runChecks "Set 1 / D_Map"
    [ check "a" [2, 4, 6] (doubleEach [1, 2, 3])
    , check "b" [1, 2, 3] (lengths ["a", "bb", "ccc"])
    , check "c" ["hi!", "yo!"] (shoutAll ["hi", "yo"])
    , check "d" [-1, 2, 0] (negateEach [1, -2, 0])
    , check "e" ["1", "20"] (showAll [1, 20])
    , check "f" "HW" (firstLetters ["Hello", "World"])
    , check "g" [False, True, False] (evenFlags [1, 2, 3])
    , check "h" 20 (applyTwice double 5)
    , check "h (strings)" "hi!!" (applyTwice shout "hi")
    , check "i" [4, 8, 12] (mapTwice double [1, 2, 3])
    , check "i (strings)" ["a!!"] (mapTwice shout ["a"])
    , check "j" "3" (compose show length "abc")
    , check "j (order)" 12 (compose double addOne 5)
    , check "k" [[2, 4], [6]] (mapNested [[1, 2], [3]])
    , check "l" [(2, 4), (6, 8)] (mapBoth double [(1, 2), (3, 4)])
    , check "l (types)" [(1, 2)] (mapBoth length [("a", "bb")])
    ]

-- $> main
