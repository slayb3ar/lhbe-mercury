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
-- SOLUTION-BEGIN
normalizeDouble s = show (read s :: Double)
-- SOLUTION-END

-- - [ ] **b** Amounts in cents can be huge, so read an `Integer`. This time
-- use a type application, not an annotation.
normalizeAmount :: String -> String
-- SOLUTION-BEGIN
normalizeAmount s = show (read @Integer s)
-- SOLUTION-END

-- - [ ] **c** Add up a list written as text, like @"[1,2,3]"@. The result
-- is an `Int`, so the element type is known. Is that enough for GHC? Read
-- the error if you try it without any annotation.
sumFromText :: String -> Int
-- SOLUTION-BEGIN
sumFromText s = sum (read s :: [Int])
-- SOLUTION-END

-- - [ ] **d** Is the text a whole number representable as Int?
-- Parse as Integer and check Int bounds before conversion; readMaybe @Int
-- alone wraps oversized values. Use `readMaybe @Integer` from Text.Read
-- and inspect the result with case. @"12.5"@ is not a whole number.
looksLikeInt :: String -> Bool
-- SOLUTION-BEGIN
looksLikeInt s = case readMaybe @Integer s of
  Just n -> n >= toInteger (minBound :: Int) && n <= toInteger (maxBound :: Int)
  Nothing -> False
-- SOLUTION-END

-- - [ ] **e** Is the text a decimal number? Same text, different type, so a
-- different answer for @"12.5"@.
looksLikeDecimal :: String -> Bool
-- SOLUTION-BEGIN
looksLikeDecimal s = isJust (readMaybe @Double s)
-- SOLUTION-END

-- - [ ] **f** Add one to the number in the text and show the result. It
-- must work for @"2.5"@ (giving @"3.5"@) and for @"41"@ (giving @"42.0"@).
-- Try it without an annotation first: it compiles. Run the tests and find
-- out what type GHC chose.
plusOneText :: String -> String
-- SOLUTION-BEGIN
plusOneText s = show (read s + 1 :: Double)
-- SOLUTION-END

-- - [ ] **g** The smallest and largest value of a `Word8`, as a pair of
-- `Int`. Use `minBound`, `maxBound`, a type application, and `fromIntegral`
-- to convert.
byteRange :: (Int, Int)
-- SOLUTION-BEGIN
byteRange = (fromIntegral (minBound @Word8), fromIntegral (maxBound @Word8))
-- SOLUTION-END

-- - [ ] **h** Convert cents to dollars. `fromIntegral` has TWO type
-- variables (what it converts from, and to). Write both with type
-- applications. Use @:type +v fromIntegral@ in GHCi to see their order.
centsToDollars :: Int -> Double
-- SOLUTION-BEGIN
centsToDollars c = fromIntegral @Int @Double c / 100
-- SOLUTION-END

-- - [ ] **i** The text shown for a missing amount: the result of showing
-- @Nothing@. @Nothing@ could hold any type, so say which.
noAmount :: String
-- SOLUTION-BEGIN
noAmount = show (Nothing :: Maybe Int)
-- SOLUTION-END

-- - [ ] **j** The average of a non-empty list of whole numbers, as a
-- `Double`. Use `fromIntegral`, `sum` and `length`. Do you need any
-- annotation or type application here? Why not?
average :: [Int] -> Double
-- SOLUTION-BEGIN
average xs = fromIntegral (sum xs) / fromIntegral (length xs)
-- SOLUTION-END

-- - [ ] **k** Is the text already in its canonical Int form, meaning that
-- reading it as an Int and showing it gives back the same text?
-- @"42"@ is, @"007"@ is not.
isCanonicalInt :: String -> Bool
-- SOLUTION-BEGIN
isCanonicalInt s = show (read s :: Int) == s
-- SOLUTION-END

-- MENTOR: First verify that the deferral flag behaves: in the solution copy remove an annotation (e.g. in exercise c) and confirm the module still loads, shows a type-error warning, and the test shows [!] with an exception. If the module refuses to load, drop the OPTIONS_GHC line (the module then becomes all-or-nothing) and update the intro.
-- MENTOR: Must-cover: why ambiguity is an error. Ask "if GHC picked a type for `show (read s)`, which one would it pick, and who would be surprised?" Make sure the learner can say what an ambiguous type variable is in their own words.
-- MENTOR: Exercise f: the unannotated version compiles because of defaulting, then fails at runtime. Ask what type GHC chose and what in the code allowed it (a number class is involved). Contrast with c, where there is no number class on the ambiguous variable. Ask what GHCi would do with `show (read "1")`; GHCi has relaxed defaulting rules compared with a module.
-- MENTOR: Exercise c: a learner may try `read @Int s`. Ask them to read the type error and say what type `read s` must have for `sum` to accept it.
-- MENTOR: Exercises d/e: same text, different answers by type. Ask what the type application changed, and what a learner would get from `looksLikeInt "12.5"` if they chose Double by accident.
-- MENTOR: Exercise h/j: the order of type variables comes from the signature of the function. Ask where to look it up. In j, ask why nothing is ambiguous: where does each type come from? Over-annotating is not wrong, but ask what each annotation would be telling the reader.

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
