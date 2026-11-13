-- | Set 2, Module C: Inline type annotations
--
-- You can state the type of any expression, not just of a definition, by
-- writing @::@ and a type after it:
--
-- > (6 * 7 :: Int)
--
-- Two new tools make this useful.
--
-- @read@ turns a String into a value: @read "42"@. Which kind of value it
-- builds, an Int or a Double or a list, is decided by the type the context
-- or an annotation asks for. @read "42" :: Int@ is the number 42;
-- @read "42" :: Double@ is 42.0.
--
-- @Integer@ is a type for whole numbers of any size. @Int@ has a fixed size.
--
-- When nothing in the code decides a type, GHC may complain that it is
-- ambiguous, or silently pick a default (a bare @3@ becomes an Integer when
-- shown). An annotation settles it, and it is also a way to ask GHC a
-- question: "is this really an Int?" The answer is the error or the lack
-- of one.
--
-- An annotation covers everything to its left, as far as the nearest
-- bracket, so you will often need brackets around it.
module Set02.C_InlineAnnotations where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- The String is read as an Int, then one is added, then it is shown again.
-- Without the annotation, numeric defaulting selects Integer: it compiles.
-- In contrast, @show (read s)@ is genuinely ambiguous in a source module:
-- Read and Show alone cannot select a type. Try both in a scratch module,
-- not only GHCi (whose extended defaulting rules can differ).
quantityPlusOne :: String -> String
quantityPlusOne s = show ((read s :: Int) + 1)

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Read the String as an Int, multiply by two, show the result.
-- @doubleQuantity "21"@ is "42".
doubleQuantity :: String -> String
-- SOLUTION-BEGIN
doubleQuantity s = show ((read s :: Int) * 2)
-- SOLUTION-END

-- - [ ] **b** A price arrives as a String. Read it as a Double, add one,
-- show the result. @addOneToPrice "2.5"@ is "3.5". Try it with "2" as well.
addOneToPrice :: String -> String
-- SOLUTION-BEGIN
addOneToPrice s = show ((read s :: Double) + 1)
-- SOLUTION-END

-- - [ ] **c** This currently shows "3". Change it with an annotation so
-- that it shows "3.0".
exC :: String
-- SOLUTION-BEGIN stub: exC = show 3
exC = show (3 :: Double)
-- SOLUTION-END

-- - [ ] **d** Read as an Int, halve with `div`, show.
-- @halfOf "7"@ is "3". How many annotations do you need?
halfOf :: String -> String
-- SOLUTION-BEGIN
halfOf s = show (read s `div` (2 :: Int))
-- SOLUTION-END

-- - [ ] **e** Read every String as an Int and add them up, then show the
-- total. @sumStrings ["1", "2", "3"]@ is "6". Annotate with a list type.
sumStrings :: [String] -> String
-- SOLUTION-BEGIN
sumStrings xs = show (sum (map read xs :: [Int]))
-- SOLUTION-END

-- - [ ] **f** The same task, but annotate `read` itself: what is the type
-- of `read` when used here?
totalAge :: [String] -> String
-- SOLUTION-BEGIN
totalAge xs = show (sum (map (read :: String -> Int) xs))
-- SOLUTION-END

-- - [ ] **g** Do two Strings hold the same number? @sameNumber "10" "010"@
-- is True. Compare them as numbers, not as text.
sameNumber :: String -> String -> Bool
-- SOLUTION-BEGIN
sameNumber a b = (read a :: Int) == read b
-- SOLUTION-END

-- - [ ] **h** This crashes. Read the error, then change one annotation so
-- that the result is "3.5".
exH :: String
-- SOLUTION-BEGIN stub: exH = show (read "3.5" :: Int)
exH = show (read "3.5" :: Double)
-- SOLUTION-END

-- - [ ] **i** This shows the wrong number. We want 2 to the power 64 as
-- "18446744073709551616". Change the annotation. Which type is big enough?
exI :: String
-- SOLUTION-BEGIN stub: exI = show (2 ^ 64 :: Int)
exI = show (2 ^ 64 :: Integer)
-- SOLUTION-END

-- - [ ] **j** The average of numbers given as Strings, as a Double.
-- @averageOf ["2", "3", "4"]@ is 3.0. Reading as Doubles is one decision;
-- the length is an Int, which you have met `fromIntegral` for.
averageOf :: [String] -> Double
-- SOLUTION-BEGIN
averageOf xs = sum (map read xs :: [Double]) / fromIntegral (length xs)
-- SOLUTION-END

-- - [ ] **k** Stretch: the String holds a whole list, like "[10,20,12]".
-- Read it as a list of Int, add up the elements, show the total.
sumOfList :: String -> String
-- SOLUTION-BEGIN
sumOfList s = show (sum (read s :: [Int]))
-- SOLUTION-END

-- MENTOR: Must-cover: annotations are a way to ask GHC questions. After each answer ask "how could we check the type of that subexpression?" and have them try `:t (read "5" :: Int)` and `:t (read "5")` in GHCi.
-- MENTOR: Remove the annotation: numeric defaulting lets show (read s + 1) compile. Then compile f s = show (read s) in a source module: this is ambiguous. Ask which Num constraint enabled the former default, and repair the latter with an annotation.
-- MENTOR: Exercise b: ask what "2" gives and why it is not "3". Ask what the annotation changes about the answer, not just whether the code compiles.
-- MENTOR: Exercise d: watch for `read s `div` 2 :: Int` without brackets. Ask what the annotation covers there, and have them check it in GHCi.
-- MENTOR: Exercises h and i: the annotation changes the answer, not only the type. Ask "what would make you trust an Int here?" and "what is the maximum value of an Int, and how can we find out?"

main :: IO ()
main =
  runChecks "Set 2 / C_InlineAnnotations"
    [ check "a" "42" (doubleQuantity "21")
    , check "a (zero)" "0" (doubleQuantity "0")
    , check "b" "3.5" (addOneToPrice "2.5")
    , check "b (whole)" "3.0" (addOneToPrice "2")
    , check "c" "3.0" exC
    , check "d" "3" (halfOf "7")
    , check "d (even)" "4" (halfOf "8")
    , check "e" "6" (sumStrings ["1", "2", "3"])
    , check "e (edge)" "0" (sumStrings [])
    , check "f" "55" (totalAge ["30", "25"])
    , check "g" True (sameNumber "10" "010")
    , check "g (different)" False (sameNumber "10" "11")
    , check "h" "3.5" exH
    , check "i" "18446744073709551616" exI
    , checkApprox "j" 3 (averageOf ["2", "3", "4"])
    , checkApprox "j (one)" 5 (averageOf ["5"])
    , check "k" "42" (sumOfList "[10,20,12]")
    , check "k (edge)" "0" (sumOfList "[]")
    ]

-- $> main
