{- | Set 0, Module C: Lists, strings and tuples

A list holds any number of values of the same type: @[1, 2, 3] :: [Int]@.
A String is just a list of Char: @"hi"@ is @['h', 'i']@.

Handy list tools (try each in GHCi): @length@, @sum@, @head@, @tail@,
@init@, @last@, @reverse@, @take n@, @drop n@, @elem x@, @zip@, and the
operator @++@ to join two lists. Ranges are written @[1 .. 5]@ and
@[2, 4 .. 10]@.

A lowercase letter in a type (like the @a@ in @[a] -> [a]@) means "any
type": the function works for lists of anything.

A tuple groups a fixed number of values that may have different types:
@(1, "one") :: (Int, String)@. For pairs, @fst@ gets the first part and
@snd@ the second.
-}
module Set00.C_Lists where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | The first two elements of a list.
firstTwo :: [Int] -> [Int]
firstTwo xs = take 2 xs

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** The numbers 1 to 10. Use a range.
oneToTen :: [Int]
oneToTen = [1 .. 10]

-- - [ ] **b** The even numbers from 2 to 20. Use a range with a step.
evensTo20 :: [Int]
evensTo20 = [2, 4 .. 20]

-- - [ ] **c** Count down from 5 to 1.
countdown :: [Int]
countdown = [5, 4 .. 1]

-- - [ ] **d** The last two elements of a list. If the list has fewer than
-- two elements, return it unchanged. Hint: `drop` and `length`.
lastTwo :: [Int] -> [Int]
lastTwo xs = drop (length xs - 2) xs

-- - [ ] **e** Everything except the first and last element. Works for
-- lists of anything. Hint: `init` and `tail`.
middleOf :: [a] -> [a]
middleOf xs = init (tail xs)

-- - [ ] **f** The average of a list of Doubles. You will need to convert
-- the length with `fromIntegral`.
averageOf :: [Double] -> Double
averageOf xs = sum xs / fromIntegral (length xs)

-- - [ ] **g** Does the list contain the number 7? Hint: `elem`.
hasSeven :: [Int] -> Bool
hasSeven xs = 7 `elem` xs

-- - [ ] **h** Is the String the same forwards and backwards?
isPalindrome :: String -> Bool
isPalindrome a = a == reverse a

-- - [ ] **i** Initials: given a first and last name, return the first
-- letter of each. initials "Ada" "Lovelace" is "AL".
initials :: String -> String -> String
initials a b = take 1 a ++ take 1 b

-- - [ ] **j** Pair the numbers 1, 2, 3 with the letters 'a', 'b', 'c'.
-- Use `zip` on a list and a String; do not write the pairs by hand.
zipped :: [(Int, Char)]
zipped = zip [1, 2, 3] ['a', 'b', 'c']

-- - [ ] **k** Swap the two parts of a pair. Use `fst` and `snd`.
swapPair :: (Int, String) -> (String, Int)
swapPair xy = (snd xy, fst xy)

main :: IO ()
main =
    runChecks
        "Set 0 / C_Lists"
        [ check "a" [1, 2, 3, 4, 5, 6, 7, 8, 9, 10] oneToTen
        , check "b" [2, 4, 6, 8, 10, 12, 14, 16, 18, 20] evensTo20
        , check "c" [5, 4, 3, 2, 1] countdown
        , check "d" [3, 4] (lastTwo [1, 2, 3, 4])
        , check "d (short)" [7] (lastTwo [7])
        , check "e" [2, 3] (middleOf [1, 2, 3, 4 :: Int])
        , check "e (chars)" "bcd" (middleOf "abcde")
        , checkApprox "f" 2.5 (averageOf [1, 2, 3, 4])
        , check "g" True (hasSeven [3, 7, 9])
        , check "g (none)" False (hasSeven [1, 2, 3])
        , check "h" True (isPalindrome "racecar")
        , check "h (no)" False (isPalindrome "haskell")
        , check "i" "AL" (initials "Ada" "Lovelace")
        , check "j" [(1, 'a'), (2, 'b'), (3, 'c')] zipped
        , check "k" ("one", 1) (swapPair (1, "one"))
        ]

-- $> main
