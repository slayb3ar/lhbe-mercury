-- | Set 2, Module E: Maybe, for things that can fail
--
-- Some questions have no answer: the first item of an empty list, the price
-- of a product we do not stock. @head []@ crashes the program. A better
-- design returns a value that says "no answer":
--
-- > Maybe Int      -- either Nothing, or Just an Int
-- > Nothing        -- no answer
-- > Just 5         -- the answer is 5
--
-- @Nothing@ and @Just@ are values you can write directly. A @Maybe Int@ is
-- NOT an Int, so you cannot add one to it until you deal with the
-- @Nothing@ case.
--
-- Ways to deal with it:
--
-- > maybe :: b -> (a -> b) -> Maybe a -> b      -- default, and what to do with Just
-- > fromMaybe :: a -> Maybe a -> a              -- Data.Maybe: just a default
-- > isJust :: Maybe a -> Bool                   -- Data.Maybe
-- > lookup :: Eq a => a -> [(a, b)] -> Maybe b  -- find a key in pairs
--
-- Use Hoogle for the others you need.
module Set02.E_Maybe where

import Data.Char (isDigit)
import Data.Maybe (catMaybes, fromMaybe, isJust)
import Lhbe.Parse (decimalInt)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Before you start: list patterns and recursion
-- ---------------------------------------------------------------------

-- [] matches an empty list; x : rest splits a nonempty list.
-- This worked example counts elements without using length.
countItems :: [a] -> Int
countItems [] = 0
countItems (_ : rest) = 1 + countItems rest

-- The empty equation is the base case. Each recursive call consumes a
-- smaller list, making progress toward that case. Trace [True, False] to [].
-- In GHCi or a practice file, change the example to count only True values.
-- Explain why recursing on the original list instead of rest would not
-- make progress. Review your trace with your mentor before continuing.
-- MENTOR: Before the Maybe tasks, check the countItems trace and the selective-count variation. Ask the learner to identify the base case and structural progress; these are manual prerequisite checks, not part of main.

-- The shop's prices, used in many exercises.
catalogue :: [(String, Int)]
catalogue = [("apple", 3), ("pear", 5), ("melon", 8)]

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Dividing by zero is a failure, so the result is a Maybe.
safeDiv :: Int -> Int -> Maybe Int
safeDiv n d = if d == 0 then Nothing else Just (n `div` d)

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** The first element of a list, or Nothing if it is empty.
-- Hint: `null`.
safeHead :: [a] -> Maybe a
-- SOLUTION-BEGIN
safeHead xs = if null xs then Nothing else Just (head xs)
-- SOLUTION-END

-- - [ ] **b** The last element of a list, or Nothing if it is empty.
safeLast :: [a] -> Maybe a
-- SOLUTION-BEGIN
safeLast xs = if null xs then Nothing else Just (last xs)
-- SOLUTION-END

-- - [ ] **c** The square root, or Nothing for a negative number.
safeSqrt :: Double -> Maybe Double
-- SOLUTION-BEGIN
safeSqrt x = if x < 0 then Nothing else Just (sqrt x)
-- SOLUTION-END

-- - [ ] **d** The price of a product in the `catalogue`. Use `lookup`.
priceOf :: String -> Maybe Int
-- SOLUTION-BEGIN
priceOf name = lookup name catalogue
-- SOLUTION-END

-- - [ ] **e** The price, or 0 when we do not stock the product. Use
-- `fromMaybe`.
priceOrZero :: String -> Int
-- SOLUTION-BEGIN
priceOrZero name = fromMaybe 0 (priceOf name)
-- SOLUTION-END

-- - [ ] **f** "costs 3" for a product that costs 3, and "unknown" for a
-- product we do not stock. Use `maybe`, and a lambda for the Just case.
describePrice :: String -> String
-- SOLUTION-BEGIN
describePrice name = maybe "unknown" (\p -> "costs " ++ show p) (priceOf name)
-- SOLUTION-END

-- - [ ] **g** Do we stock the product? Find the function on Hoogle by its
-- type.
isKnown :: String -> Bool
-- SOLUTION-BEGIN
isKnown name = isJust (priceOf name)
-- SOLUTION-END

-- - [ ] **h** The price of the FIRST product in a list of names. There are
-- two ways to fail: the list may be empty, or the first name may be
-- unknown. Use `safeHead`, `priceOf` and `maybe`.
firstPrice :: [String] -> Maybe Int
-- SOLUTION-BEGIN
firstPrice names = maybe Nothing priceOf (safeHead names)
-- SOLUTION-END

-- - [ ] **i** The total price of two products, or Nothing if either is
-- unknown. Two lookups, so two things that can fail.
pairPrice :: String -> String -> Maybe Int
-- SOLUTION-BEGIN
pairPrice a b =
  maybe
    Nothing
    (\p -> maybe Nothing (\q -> Just (p + q)) (priceOf b))
    (priceOf a)
-- SOLUTION-END

-- - [ ] **j** The prices of the products we do stock, from a list of
-- names. Unknown names are dropped. Hoogle: @[Maybe a] -> [a]@.
knownPrices :: [String] -> [Int]
-- SOLUTION-BEGIN
knownPrices names = catMaybes (map priceOf names)
-- SOLUTION-END

-- - [ ] **k** Read a quantity from text. Only a non-empty String made
-- entirely of digits that fits in Int is valid; anything else is Nothing.
-- The given decimalInt helper checks bounds before converting from Integer.
-- @parseQuantity "12"@ is @Just 12@; "" and "1x" and "-3" are Nothing.
parseQuantity :: String -> Maybe Int
-- SOLUTION-BEGIN
parseQuantity = decimalInt
-- SOLUTION-END

-- - [ ] **l** Stretch: the cost of an order line, given a product name and
-- a quantity as text: price times quantity. Nothing if the product is
-- unknown or the quantity is invalid.
lineTotal :: String -> String -> Maybe Int
-- SOLUTION-BEGIN
lineTotal item qtyText =
  maybe
    Nothing
    (\p -> maybe Nothing (\q -> Just (p * q)) (parseQuantity qtyText))
    (priceOf item)
-- SOLUTION-END

-- MENTOR: Must-cover: failures are values, not crashes. Have the learner run `head []` in GHCi and read the output, then ask "what does the type of safeHead promise that the type of head does not?"
-- MENTOR: Ask for the type of `priceOf "apple"` and then ask them to try `priceOf "apple" + 1`. Have them read the error and say what the compiler is protecting them from.
-- MENTOR: If the learner reaches for `fromJust` or `isJust` followed by something unsafe, ask "what happens when the answer is Nothing?" and have them try it.
-- MENTOR: Exercises i and l: after it works, ask "can we make this code any better?" and keep asking. Do not offer a fix; note the answer. The nesting is intentional and returns in later sets.
-- MENTOR: Exercise h: ask the learner to name the type of each piece (`safeHead names`, `priceOf`, `maybe Nothing priceOf`) before the whole.
-- MENTOR: Ask what changes for the caller of a function when it starts returning Maybe. Who now has to decide what happens on Nothing?

main :: IO ()
main =
  runChecks "Set 2 / E_Maybe"
    [ check "a" (Just 1) (safeHead [1, 2, 3])
    , check "a (edge)" Nothing (safeHead ([] :: [Int]))
    , check "b" (Just 3) (safeLast [1, 2, 3])
    , check "b (one)" (Just 'x') (safeLast "x")
    , check "b (edge)" Nothing (safeLast ([] :: [Int]))
    , check "c" (Just 3) (safeSqrt 9)
    , check "c (zero)" (Just 0) (safeSqrt 0)
    , check "c (negative)" Nothing (safeSqrt (-4))
    , check "d" (Just 3) (priceOf "apple")
    , check "d (unknown)" Nothing (priceOf "kiwi")
    , check "e" 5 (priceOrZero "pear")
    , check "e (unknown)" 0 (priceOrZero "kiwi")
    , check "f" "costs 3" (describePrice "apple")
    , check "f (unknown)" "unknown" (describePrice "kiwi")
    , check "g" True (isKnown "melon")
    , check "g (unknown)" False (isKnown "kiwi")
    , check "h" (Just 5) (firstPrice ["pear", "kiwi"])
    , check "h (empty)" Nothing (firstPrice [])
    , check "h (unknown first)" Nothing (firstPrice ["kiwi", "apple"])
    , check "i" (Just 8) (pairPrice "apple" "pear")
    , check "i (second unknown)" Nothing (pairPrice "apple" "kiwi")
    , check "i (first unknown)" Nothing (pairPrice "kiwi" "pear")
    , check "j" [3, 5] (knownPrices ["apple", "kiwi", "pear"])
    , check "j (edge)" [] (knownPrices [])
    , check "k" (Just 12) (parseQuantity "12")
    , check "k (max)" (Just maxBound) (parseQuantity (show (maxBound :: Int)))
    , check "k (overflow)" Nothing (parseQuantity (show (toInteger (maxBound :: Int) + 1)))
    , check "k (leading zeros)" (Just 7) (parseQuantity "007")
    , check "k (empty)" Nothing (parseQuantity "")
    , check "k (letters)" Nothing (parseQuantity "1x")
    , check "k (negative)" Nothing (parseQuantity "-3")
    , check "l" (Just 20) (lineTotal "pear" "4")
    , check "l (unknown item)" Nothing (lineTotal "kiwi" "4")
    , check "l (bad quantity)" Nothing (lineTotal "pear" "x")
    , check "l (empty quantity)" Nothing (lineTotal "pear" "")
    ]

-- $> main
