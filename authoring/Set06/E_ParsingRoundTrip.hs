-- | Set 6, Module E: Cardinality, totality, parsing and round trips
--
-- The /cardinality/ of a type is the number of distinct values it has.
-- @Bool@ has 2. @Maybe Bool@ has 3: @Nothing@, @Just False@, @Just True@.
-- A pair has the product of its parts' cardinalities, and @Either a b@ has
-- the sum.
--
-- A function is /total/ if it returns a value for EVERY input of its type:
-- no exception, no endless loop. @head@ is /partial/: it fails on @[]@.
--
-- /Parsing/ turns less structured data (a @String@) into more structured
-- data (a type of your own). Since not every String is valid, a parser
-- returns @Maybe@ or @Either@. /Rendering/ goes the other way.
--
-- A /round trip/ is rendering a value and parsing the text back. If the
-- result is the original value, the round trip holds:
--
-- > parse (render x) == Just x
--
-- Going the other way (text, parse, render) need not give the same text.
-- Cardinality explains why: there are far more Strings than values.
module Set06.E_ParsingRoundTrip where

import Data.Char (isDigit, toLower)
import Data.List (sort)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Every value of type Bool. Two values, so the cardinality is 2.
allBools :: [Bool]
allBools = [False, True]

-- ---------------------------------------------------------------------
-- Exercises: cardinality
-- ---------------------------------------------------------------------

-- - [ ] **a** Every value of type @Maybe Bool@, each exactly once, in any
-- order.
allMaybeBools :: [Maybe Bool]
-- SOLUTION-BEGIN
allMaybeBools = [Nothing, Just False, Just True]
-- SOLUTION-END

-- - [ ] **b** Every value of type @(Bool, Ordering)@, each exactly once, in
-- any order. `Ordering` has three values: `LT`, `EQ`, `GT`.
allPairs :: [(Bool, Ordering)]
-- SOLUTION-BEGIN
allPairs =
  [ (False, LT), (False, EQ), (False, GT)
  , (True, LT), (True, EQ), (True, GT)
  ]
-- SOLUTION-END

-- - [ ] **c** The cardinality of each type, in this order: @Bool@,
-- @Maybe Bool@, @Either Bool Ordering@, @(Bool, Bool, Bool)@ and
-- @Bool -> Bool@. Work out the last one by reasoning about how many
-- different functions exist.
cardinalities :: [Int]
-- SOLUTION-BEGIN
cardinalities = [2, 3, 5, 8, 4]
-- SOLUTION-END

-- - [ ] **d** Now prove your answer for the last one: write every function
-- of type @Bool -> Bool@, each exactly once, in any order.
allBoolFunctions :: [Bool -> Bool]
-- SOLUTION-BEGIN
allBoolFunctions = [id, not, const True, const False]
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: totality
-- ---------------------------------------------------------------------

-- - [ ] **e** A total version of `head`: the first element, or `Nothing`.
safeHead :: [a] -> Maybe a
-- SOLUTION-BEGIN
safeHead [] = Nothing
safeHead (x : _) = Just x
-- SOLUTION-END

-- - [ ] **f** Whole-number division with `div` that is total: `Nothing` when
-- the divisor is zero or the mathematical result cannot fit in Int.
-- In particular, minBound divided by -1 is unrepresentable.
safeDivide :: Int -> Int -> Maybe Int
-- SOLUTION-BEGIN
safeDivide _ 0 = Nothing
safeDivide a b
  | a == minBound && b == -1 = Nothing
  | otherwise = Just (a `div` b)
-- SOLUTION-END

data Status = Pending | Shipped | Delivered
  deriving (Show, Eq, Enum, Bounded)

-- - [ ] **g** The next status of an order. @Delivered@ has no next status.
-- `succ` would crash on it; write a total function without `succ`.
nextStatus :: Status -> Maybe Status
-- SOLUTION-BEGIN
nextStatus Pending = Just Shipped
nextStatus Shipped = Just Delivered
nextStatus Delivered = Nothing
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: parsing and round trips
-- ---------------------------------------------------------------------

-- - [ ] **h** Render a status as lower-case text: @"pending"@, @"shipped"@,
-- @"delivered"@.
renderStatus :: Status -> String
-- SOLUTION-BEGIN
renderStatus Pending = "pending"
renderStatus Shipped = "shipped"
renderStatus Delivered = "delivered"
-- SOLUTION-END

-- - [ ] **i** Parse text into a status, ignoring upper or lower case:
-- @"Shipped"@ and @"SHIPPED"@ both give `Shipped`. Anything else is
-- `Nothing`. It must be total.
parseStatus :: String -> Maybe Status
-- SOLUTION-BEGIN
parseStatus s = case map toLower s of
  "pending" -> Just Pending
  "shipped" -> Just Shipped
  "delivered" -> Just Delivered
  _ -> Nothing
-- SOLUTION-END

-- A parser that is wrong on purpose, for the next exercise.
brokenParse :: String -> Maybe Status
brokenParse "delivered" = Just Shipped
brokenParse s = parseStatus s

-- - [ ] **j** Does the round trip hold for this value? Take the render
-- function, the parse function and a value, and say whether parsing the
-- rendered text gives back the value. It works for any type with `Eq`.
roundTrips :: Eq a => (a -> String) -> (String -> Maybe a) -> a -> Bool
-- SOLUTION-BEGIN
roundTrips render parse x = parse (render x) == Just x
-- SOLUTION-END

-- - [ ] **k** Find a String that `parseStatus` accepts but that is NOT what
-- `renderStatus` gives for the status it parsed. The round trip from text
-- fails for it.
nonCanonical :: String
-- SOLUTION-BEGIN
nonCanonical = "SHIPPED"
-- SOLUTION-END

-- - [ ] **l** Parse then render: @"SHIPPED"@ becomes @Just "shipped"@, and
-- text that does not parse gives `Nothing`. Use `case`.
normalizeStatus :: String -> Maybe String
-- SOLUTION-BEGIN
normalizeStatus s = case parseStatus s of
  Nothing -> Nothing
  Just st -> Just (renderStatus st)
-- SOLUTION-END

-- | A percentage from 0 to 100.
newtype Percent = Percent Int deriving (Show, Eq)

-- - [ ] **m** Render a percentage with a percent sign: @Percent 50@ is
-- @"50%"@.
renderPercent :: Percent -> String
-- SOLUTION-BEGIN
renderPercent (Percent n) = show n ++ "%"
-- SOLUTION-END

-- - [ ] **n** Parse text like @"50%"@. The text must be one to three digits
-- followed by @%@, and the number must be at most 100. Everything else is
-- `Nothing`, including @""@, @"%"@, @"50"@, @"-5%"@ and @"101%"@. Beware of
-- functions that crash on an empty list.
parsePercent :: String -> Maybe Percent
-- SOLUTION-BEGIN
parsePercent s = case reverse s of
  '%' : rev -> digitsToPercent (reverse rev)
  _ -> Nothing

digitsToPercent :: String -> Maybe Percent
digitsToPercent ds
  | null ds || length ds > 3 || not (all isDigit ds) = Nothing
  | n <= 100 = Just (Percent n)
  | otherwise = Nothing
  where
    n = read ds :: Int
-- SOLUTION-END

-- MENTOR: Must-cover: what a total function guarantees. Ask "what does the type `String -> Maybe Percent` promise that `String -> Percent` could not?" and "how do we know our parser never crashes? Which inputs did we try?" Check that the empty string and "%" were tried (exercise n).
-- MENTOR: Cardinality: ask the learner to explain, in their own words, why `Bool -> Bool` has 4 values (c, d) and why there cannot be a function from text to Status that is the exact inverse of render (k). Count the Strings versus the Statuses.
-- MENTOR: Exercise n: a learner using `last`, `init` or `read` directly on arbitrary text will hit a crash on "" or on non-digits. Ask them to find the input that breaks it, rather than telling them. The use of `read` here relies on both checked digits and the three-digit length cap; without a cap, parse Integer and validate bounds before converting to Int. Ask why.
-- MENTOR: Exercises i/j/k: ask which direction of the round trip is guaranteed (render, parse) and which is not (parse, render), and what normalization means. Which would we want to test in a real code base?
-- MENTOR: Exercise g: ask what `succ Delivered` does, whether the type system warned us, and what the type of `nextStatus` now tells every caller.

main :: IO ()
main =
  runChecks "Set 6 / E_ParsingRoundTrip"
    [ check "a" [Nothing, Just False, Just True] (sort allMaybeBools)
    , check "b" [(False, LT), (False, EQ), (False, GT), (True, LT), (True, EQ), (True, GT)] (sort allPairs)
    , check "c" [2, 3, 5, 8, 4] cardinalities
    , check "d" [(False, False), (False, True), (True, False), (True, True)] (sort (map (\f -> (f False, f True)) allBoolFunctions))
    , check "e" (Just 1) (safeHead [1, 2, 3 :: Int])
    , check "e (empty)" Nothing (safeHead ([] :: [Int]))
    , check "f" (Just 3) (safeDivide 7 2)
    , check "f (zero)" Nothing (safeDivide 5 0)
    , check "f (overflow)" Nothing (safeDivide minBound (-1))
    , check "f (min)" (Just minBound) (safeDivide minBound 1)
    , check "f (max)" (Just maxBound) (safeDivide maxBound 1)
    , check "f (negative)" (Just (-4)) (safeDivide (-7) 2)
    , check "f (negative divisor)" (Just (-4)) (safeDivide 7 (-2))
    , check "f (both negative)" (Just 3) (safeDivide (-7) (-2))
    , check "f (zero numerator)" (Just 0) (safeDivide 0 5)
    , check "g" (Just Shipped) (nextStatus Pending)
    , check "g (middle)" (Just Delivered) (nextStatus Shipped)
    , check "g (last)" Nothing (nextStatus Delivered)
    , check "h" ["pending", "shipped", "delivered"] (map renderStatus [Pending, Shipped, Delivered])
    , check "i" (Just Shipped) (parseStatus "shipped")
    , check "i (capital)" (Just Pending) (parseStatus "Pending")
    , check "i (upper)" (Just Delivered) (parseStatus "DELIVERED")
    , check "i (unknown)" Nothing (parseStatus "lost")
    , check "i (empty)" Nothing (parseStatus "")
    , check "j" True (roundTrips renderStatus parseStatus Pending)
    , check "j (all)" True (all (roundTrips renderStatus parseStatus) [minBound .. maxBound])
    , check "j (broken parser)" False (roundTrips renderStatus brokenParse Delivered)
    , check "j (broken parser, other value)" True (roundTrips renderStatus brokenParse Pending)
    , checkWith "k" (\s -> case parseStatus s of { Just st -> renderStatus st /= s; Nothing -> False }) nonCanonical
    , check "l" (Just "shipped") (normalizeStatus "SHIPPED")
    , check "l (already canonical)" (Just "pending") (normalizeStatus "pending")
    , check "l (unknown)" Nothing (normalizeStatus "lost")
    , check "l (twice)" (Just "shipped") (maybe Nothing normalizeStatus (normalizeStatus "SHIPPED"))
    , check "m" "50%" (renderPercent (Percent 50))
    , check "m (zero)" "0%" (renderPercent (Percent 0))
    , check "n" (Just (Percent 50)) (parsePercent "50%")
    , check "n (zero)" (Just (Percent 0)) (parsePercent "0%")
    , check "n (hundred)" (Just (Percent 100)) (parsePercent "100%")
    , check "n (too big)" Nothing (parsePercent "101%")
    , check "n (only sign)" Nothing (parsePercent "%")
    , check "n (empty)" Nothing (parsePercent "")
    , check "n (no sign)" Nothing (parsePercent "50")
    , check "n (not digits)" Nothing (parsePercent "5x%")
    , check "n (negative)" Nothing (parsePercent "-5%")
    , check "n (round trip)" (map Just (map Percent [0 .. 100])) (map (\p -> parsePercent (renderPercent p)) (map Percent [0 .. 100]))
    ]

-- $> main
