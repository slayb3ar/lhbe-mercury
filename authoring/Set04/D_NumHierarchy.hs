-- | Set 4, Module D: The numeric typeclasses
--
-- In Set 0, @Int@ and @Double@ would not mix. Now we can say why. Numbers
-- belong to a family of classes:
--
-- > Num         (+) (-) (*) negate abs signum fromInteger
-- > Integral    div mod toInteger ...      (Int, Integer)
-- > Fractional  (/) recip fromRational     (Double, Float)
--
-- A whole-number literal like @5@ has the type @Num a => a@, and a literal
-- like @5.5@ has the type @Fractional a => a@. That is why @2 + 1.5@ works.
-- But @(+) :: Num a => a -> a -> a@ takes two numbers of the SAME type, and
-- nothing converts an @Int@ into a @Double@ behind your back.
--
-- To convert, use @fromIntegral@, which turns any @Integral@ number into any
-- @Num@ one. To go from @Double@ to a whole number you must choose how to
-- round: @round@, @truncate@, @floor@ or @ceiling@.
--
-- @Integer@ is a whole number with no size limit; @Int@ is fixed-size.
--
-- Money in this module is whole cents (@Int@). Use @:t@ and @:info@ freely.
module Set04.D_NumHierarchy where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- @cents@ is an Int and (/) needs a Fractional type, so we convert first.
-- The literal 100 then becomes a Double by itself.
toDollars :: Int -> Double
toDollars cents = fromIntegral cents / 100

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Turn a whole percentage into a rate: 25 becomes 0.25.
percentToRate :: Int -> Double
-- SOLUTION-BEGIN
percentToRate p = fromIntegral p / 100
-- SOLUTION-END

-- - [ ] **b** The other direction: dollars to whole cents, rounded to the
-- nearest cent. Doubles are not always exact (try @0.29 * 100@ in GHCi),
-- so choose your rounding function with care.
toCents :: Double -> Int
-- SOLUTION-BEGIN
toCents dollars = round (dollars * 100)
-- SOLUTION-END

-- - [ ] **c** The average of a list of cents amounts, as a Double. An empty
-- list averages to 0. Beware of (/) on Int.
average :: [Int] -> Double
-- SOLUTION-BEGIN
average [] = 0
average xs = fromIntegral (sum xs) / fromIntegral (length xs)
-- SOLUTION-END

-- - [ ] **d** Half the length of a list, as a Double: 3 elements give 1.5.
halfLength :: [a] -> Double
-- SOLUTION-BEGIN
halfLength xs = fromIntegral (length xs) / 2
-- SOLUTION-END

-- - [ ] **e** Multiply an amount by a whole-number quantity.
scale :: Int -> Double -> Double
-- SOLUTION-BEGIN
scale quantity price = fromIntegral quantity * price
-- SOLUTION-END

-- - [ ] **f** A fee of 2.5% on an amount in cents, rounded to the nearest
-- cent. @feeCents 1000@ is 25.
feeCents :: Int -> Int
-- SOLUTION-BEGIN
feeCents amount = round (fromIntegral amount * 0.025)
-- SOLUTION-END

-- - [ ] **g** Predict, then check in GHCi: @round 2.5@, @round 3.5@,
-- @truncate (-2.7)@, @floor (-2.7)@, @ceiling 2.1@. Answer in that order.
roundings :: [Int]
-- SOLUTION-BEGIN
roundings = [2, 4, -2, -3, 3]
-- SOLUTION-END

-- - [ ] **h** Split cents into (whole units, remaining cents) with `div` and
-- `mod`. @splitCents 1250@ is @(12, 50)@. Look at the negative test.
splitCents :: Int -> (Int, Int)
-- SOLUTION-BEGIN
splitCents cents = (cents `div` 100, cents `mod` 100)
-- SOLUTION-END

-- - [ ] **i** The sum of the squares, for any numeric type.
sumOfSquares :: Num a => [a] -> a
-- SOLUTION-BEGIN
sumOfSquares xs = sum (map (\x -> x * x) xs)
-- SOLUTION-END

-- - [ ] **j** Half of a number, for any fractional type. Try changing the
-- constraint to @Num a@ and read the error.
halve :: Fractional a => a -> a
-- SOLUTION-BEGIN
halve x = x / 2
-- SOLUTION-END

-- - [ ] **k** Is the first number a multiple of the second? It must work for
-- every whole-number type, including Integer.
isMultiple :: Integral a => a -> a -> Bool
-- SOLUTION-BEGIN
isMultiple n d = n `mod` d == 0
-- SOLUTION-END

-- - [ ] **l** The factorial of n (1 * 2 * ... * n), as an Integer so that it
-- does not overflow. The input is an Int, so convert it. @factorial 0@ is 1.
factorial :: Int -> Integer
-- SOLUTION-BEGIN
factorial n = product [1 .. fromIntegral n]
-- SOLUTION-END

-- - [ ] **m** Which of these does NOT compile? A: @length [1, 2] + 1.5@
-- B: @fromIntegral (length [1, 2]) + 1.5@ C: @2 + 1.5@. Answer with the
-- letter, after trying each.
doesNotCompile :: Char
-- SOLUTION-BEGIN
doesNotCompile = 'A'
-- SOLUTION-END

-- - [ ] **n** In GHCi, @:t 5.5@ shows which type? A: @Double@
-- B: @Fractional a => a@ C: @Float@. Answer with the letter.
literalType :: Char
-- SOLUTION-BEGIN
literalType = 'B'
-- SOLUTION-END

-- MENTOR: The point of the module: explain why Int and Double did not mix in Set 0, in the learner's words. Ask them to read the error for `length xs / 2` and say what GHC is asking for and why `Int` cannot provide it.
-- MENTOR: Have the learner run `:info Num`, `:info Integral` and `:info Fractional` and tell you which methods each adds and which type belongs to which class. Ask why there is no instance of Fractional for Int.
-- MENTOR: Exercises j and k: ask "what does the constraint promise, and what does it forbid?" Ask them to try calling halve on an Int and isMultiple on a Double, and read both errors.
-- MENTOR: Exercises b, f and g: rounding. Ask which of round, truncate, floor and ceiling they want for money and why. Ask what `round 2.5` gave them and whether it surprised them. Ask why we keep money in whole cents rather than a Double.
-- MENTOR: Exercises h and l: ask the learner to try `quot` and `rem` on the negative input, and to try `product [1 .. 25]` at type Int. Ask what they see and what that says about choosing Int or Integer.

main :: IO ()
main =
  runChecks "Set 4 / D_NumHierarchy"
    [ checkApprox "a" 0.25 (percentToRate 25)
    , checkApprox "a (zero)" 0 (percentToRate 0)
    , checkApprox "a (over 100)" 1.5 (percentToRate 150)
    , check "b" 1234 (toCents 12.34)
    , check "b (rounding)" 29 (toCents 0.29)
    , check "b (zero)" 0 (toCents 0)
    , checkApprox "c" 1.5 (average [1, 2])
    , checkApprox "c (three)" 20 (average [10, 20, 30])
    , checkApprox "c (empty)" 0 (average [])
    , checkApprox "d" 1.5 (halfLength "abc")
    , checkApprox "d (empty)" 0 (halfLength "")
    , checkApprox "e" 4.5 (scale 3 1.5)
    , checkApprox "e (zero)" 0 (scale 0 9.99)
    , check "f" 25 (feeCents 1000)
    , check "f (rounds up)" 26 (feeCents 1021)
    , check "f (rounds down)" 25 (feeCents 1019)
    , check "f (zero)" 0 (feeCents 0)
    , check "g" [2, 4, -2, -3, 3] roundings
    , check "h" (12, 50) (splitCents 1250)
    , check "h (small)" (0, 5) (splitCents 5)
    , check "h (negative)" (-1, 95) (splitCents (-5))
    , check "i" 14 (sumOfSquares [1, 2, 3 :: Int])
    , check "i (double)" 6.25 (sumOfSquares [1.5, 2 :: Double])
    , check "i (empty)" 0 (sumOfSquares ([] :: [Int]))
    , check "j" 2.5 (halve (5 :: Double))
    , check "j (float)" 0.5 (halve (1 :: Float))
    , check "k" True (isMultiple (10 :: Int) 5)
    , check "k (not)" False (isMultiple (7 :: Int) 2)
    , check "k (big)" True (isMultiple (10 ^ (20 :: Int) :: Integer) 4)
    , check "l" 120 (factorial 5)
    , check "l (zero)" 1 (factorial 0)
    , check "l (big)" 15511210043330985984000000 (factorial 25)
    , check "m" 'A' doesNotCompile
    , check "n" 'B' literalType
    ]

-- $> main
