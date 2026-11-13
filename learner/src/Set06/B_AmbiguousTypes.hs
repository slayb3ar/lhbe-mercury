{-# OPTIONS_GHC -fdefer-type-errors #-}
-- | Set 6, Module B: Ambiguous types and type applications
--
-- @read :: Read a => String -> a@ turns text into a value of ANY type that
-- can be read. @show :: Show a => a -> String@ works for any showable type.
-- In @show (read s)@ nothing says which type to read, so GHC cannot choose
-- one. This is an /ambiguous type/ and it is a compile error: different
-- choices would give different behaviour.
--
-- Two ways to say which type you mean:
--
-- > read s :: Int      -- a type annotation on an expression
-- > read @Int s        -- a type application: pick the type variable directly
--
-- /Defaulting/ is a rule that sometimes picks a type for you: a constraint
-- set that includes a number class (such as @Num@) and only standard classes
-- is resolved to @Integer@, or to @Double@ if @Fractional@ is involved.
-- That can compile and still do the wrong thing.
--
-- This module defers type errors, so an ambiguous exercise fails its test
-- instead of stopping the module. The real error is in the compiler output.
-- Read it.
module Set06.B_AmbiguousTypes where

import Data.Maybe (isJust)
import Data.Word (Word8)
import Lhbe.Check
import Text.Read (readMaybe)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Without the annotation, @show (read s)@ is ambiguous. With it, GHC knows
-- to read an Int and then show an Int, so leading zeros disappear.
normalizeInt :: String -> String
normalizeInt s = show (read s :: Int)

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Same task for a Double: read it, show it. @"2.50"@ becomes
-- @"2.5"@ and @"3"@ becomes @"3.0"@. Use a type annotation.
normalizeDouble :: String -> String
normalizeDouble = todo

-- - [ ] **b** Amounts in cents can be huge, so read an `Integer`. This time
-- use a type application, not an annotation.
normalizeAmount :: String -> String
normalizeAmount = todo

-- - [ ] **c** Add up a list written as text, like @"[1,2,3]"@. The result
-- is an `Int`, so the element type is known. Is that enough for GHC? Read
-- the error if you try it without any annotation.
sumFromText :: String -> Int
sumFromText = todo

-- - [ ] **d** Is the text a whole number representable as Int?
-- Parse as Integer and check Int bounds before conversion; readMaybe @Int
-- alone wraps oversized values. Use `readMaybe @Integer` from Text.Read
-- and inspect the result with case. @"12.5"@ is not a whole number.
looksLikeInt :: String -> Bool
looksLikeInt = todo

-- - [ ] **e** Is the text a decimal number? Same text, different type, so a
-- different answer for @"12.5"@.
looksLikeDecimal :: String -> Bool
looksLikeDecimal = todo

-- - [ ] **f** Add one to the number in the text and show the result. It
-- must work for @"2.5"@ (giving @"3.5"@) and for @"41"@ (giving @"42.0"@).
-- Try it without an annotation first: it compiles. Run the tests and find
-- out what type GHC chose.
plusOneText :: String -> String
plusOneText = todo

-- - [ ] **g** The smallest and largest value of a `Word8`, as a pair of
-- `Int`. Use `minBound`, `maxBound`, a type application, and `fromIntegral`
-- to convert.
byteRange :: (Int, Int)
byteRange = todo

-- - [ ] **h** Convert cents to dollars. `fromIntegral` has TWO type
-- variables (what it converts from, and to). Write both with type
-- applications. Use @:type +v fromIntegral@ in GHCi to see their order.
centsToDollars :: Int -> Double
centsToDollars = todo

-- - [ ] **i** The text shown for a missing amount: the result of showing
-- @Nothing@. @Nothing@ could hold any type, so say which.
noAmount :: String
noAmount = todo

-- - [ ] **j** The average of a non-empty list of whole numbers, as a
-- `Double`. Use `fromIntegral`, `sum` and `length`. Do you need any
-- annotation or type application here? Why not?
average :: [Int] -> Double
average = todo

-- - [ ] **k** Is the text already in its canonical Int form, meaning that
-- reading it as an Int and showing it gives back the same text?
-- @"42"@ is, @"007"@ is not.
isCanonicalInt :: String -> Bool
isCanonicalInt = todo


main :: IO ()
main =
  runChecks "Set 6 / B_AmbiguousTypes"
    [ check "a" "2.5" (normalizeDouble "2.50")
    , check "a (whole)" "3.0" (normalizeDouble "3")
    , check "b" "123456789012345678901234567890" (normalizeAmount "000123456789012345678901234567890")
    , check "b (small)" "42" (normalizeAmount "0042")
    , check "c" 6 (sumFromText "[1,2,3]")
    , check "c (empty)" 0 (sumFromText "[]")
    , check "c (negative)" 5 (sumFromText "[10,-5]")
    , check "d" True (looksLikeInt "12")
    , check "d (decimal)" False (looksLikeInt "12.5")
    , check "d (word)" False (looksLikeInt "abc")
    , check "d (empty)" False (looksLikeInt "")
    , check "e" True (looksLikeDecimal "12")
    , check "e (decimal)" True (looksLikeDecimal "12.5")
    , check "e (word)" False (looksLikeDecimal "abc")
    , check "e (empty)" False (looksLikeDecimal "")
    , check "f" "3.5" (plusOneText "2.5")
    , check "f (whole)" "42.0" (plusOneText "41")
    , check "g" (0, 255) byteRange
    , checkApprox "h" 2.5 (centsToDollars 250)
    , checkApprox "h (small)" 0.05 (centsToDollars 5)
    , check "i" "Nothing" noAmount
    , checkApprox "j" 2.5 (average [1, 2, 3, 4])
    , checkApprox "j (single)" 10 (average [10])
    , check "k" True (isCanonicalInt "42")
    , check "k (leading zeros)" False (isCanonicalInt "007")
    , check "k (negative)" True (isCanonicalInt "-5")
    , check "k (zero)" True (isCanonicalInt "0")
    ]

-- $> main
