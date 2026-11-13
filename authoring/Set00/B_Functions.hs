-- | Set 0, Module B: Defining functions
--
-- A function takes inputs and gives an output. You define one with a type
-- signature and an equation:
--
-- > double :: Int -> Int
-- > double x = x * 2
--
-- The signature says "takes an Int, gives an Int". The equation says what
-- to do with the input, named @x@. You call it by writing its name, a space,
-- then the argument: @double 5@. No brackets or commas needed.
--
-- A function with two inputs has two arrows in its type:
-- @add :: Int -> Int -> Int@, called as @add 2 3@.
--
-- Choosing between two results uses @if ... then ... else ...@, and every
-- @if@ needs an @else@.
module Set00.B_Functions where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Double a number.
double :: Int -> Int
double x = x * 2

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Triple a number.
triple :: Int -> Int
-- SOLUTION-BEGIN
triple x = x * 3
-- SOLUTION-END

-- - [ ] **b** Square a number (multiply it by itself).
square :: Int -> Int
-- SOLUTION-BEGIN
square x = x * x
-- SOLUTION-END

-- - [ ] **c** The mean of two Doubles.
mean2 :: Double -> Double -> Double
-- SOLUTION-BEGIN
mean2 x y = (x + y) / 2
-- SOLUTION-END

-- - [ ] **d** Is the number even? Hint: `mod` and ==.
isEven :: Int -> Bool
-- SOLUTION-BEGIN
isEven n = n `mod` 2 == 0
-- SOLUTION-END

-- - [ ] **e** The absolute value of a number, using if/then/else.
-- (There is a built-in `abs`. Write your own.)
absolute :: Int -> Int
-- SOLUTION-BEGIN
absolute n = if n < 0 then negate n else n
-- SOLUTION-END

-- - [ ] **f** The bigger of two numbers, using if/then/else.
bigger :: Int -> Int -> Int
-- SOLUTION-BEGIN
bigger x y = if x > y then x else y
-- SOLUTION-END

-- - [ ] **g** Greet someone: greet "Ada" is "Hello, Ada!".
greet :: String -> String
-- SOLUTION-BEGIN
greet name = "Hello, " ++ name ++ "!"
-- SOLUTION-END

-- - [ ] **h** Convert Celsius to Fahrenheit: multiply by 9, divide by 5,
-- add 32.
fahrenheit :: Double -> Double
-- SOLUTION-BEGIN
fahrenheit c = c * 9 / 5 + 32
-- SOLUTION-END

-- - [ ] **i** Is the age from 13 to 19 inclusive? Use && to combine two
-- comparisons.
isTeenager :: Int -> Bool
-- SOLUTION-BEGIN
isTeenager age = age >= 13 && age <= 19
-- SOLUTION-END

-- - [ ] **j** Describe a number: "negative", "zero" or "positive". Put an
-- if inside an else.
describeNumber :: Int -> String
-- SOLUTION-BEGIN
describeNumber n =
  if n < 0
    then "negative"
    else if n == 0 then "zero" else "positive"
-- SOLUTION-END

-- - [ ] **k** FizzBuzz for one number: "FizzBuzz" if divisible by both 3
-- and 5, "Fizz" if by 3, "Buzz" if by 5, otherwise the number as a String.
fizz :: Int -> String
-- SOLUTION-BEGIN
fizz n =
  if n `mod` 15 == 0
    then "FizzBuzz"
    else
      if n `mod` 3 == 0
        then "Fizz"
        else if n `mod` 5 == 0 then "Buzz" else show n
-- SOLUTION-END

-- - [ ] **l** Multiply a number by four by using the worked example
-- `double` twice (do not write `* 4`).
quadruple :: Int -> Int
-- SOLUTION-BEGIN
quadruple x = double (double x)
-- SOLUTION-END

-- MENTOR: Exercise e/f: learners often reach for `abs`/`max`. Fine; ask what the types of those are and how they would find them (Hoogle).
-- MENTOR: Exercise j/k: a good moment to ask "what is the type of the whole if-expression?" and "what must both branches have in common?"
-- MENTOR: Exercise l: ask "what is the type of `double (double x)`, piece by piece?" Seeds reasoning with types.
-- MENTOR: Watch for brackets and commas in calls (e.g. `add(1, 2)`); this is the commonest first-week stumble.

main :: IO ()
main =
  runChecks "Set 0 / B_Functions"
    [ check "a" 15 (triple 5)
    , check "a (zero)" 0 (triple 0)
    , check "b" 49 (square 7)
    , check "b (negative)" 9 (square (-3))
    , checkApprox "c" 2.5 (mean2 2 3)
    , check "d" True (isEven 10)
    , check "d (odd)" False (isEven 7)
    , check "e" 5 (absolute (-5))
    , check "e (positive)" 3 (absolute 3)
    , check "e (zero)" 0 (absolute 0)
    , check "f" 9 (bigger 4 9)
    , check "f (swapped)" 9 (bigger 9 4)
    , check "g" "Hello, Ada!" (greet "Ada")
    , checkApprox "h" 212 (fahrenheit 100)
    , checkApprox "h (zero)" 32 (fahrenheit 0)
    , checkApprox "h (-40)" (-40) (fahrenheit (-40))
    , check "i" True (isTeenager 13)
    , check "i (19)" True (isTeenager 19)
    , check "i (12)" False (isTeenager 12)
    , check "i (20)" False (isTeenager 20)
    , check "j" "negative" (describeNumber (-4))
    , check "j (zero)" "zero" (describeNumber 0)
    , check "j (positive)" "positive" (describeNumber 8)
    , check "k" "FizzBuzz" (fizz 15)
    , check "k (3)" "Fizz" (fizz 9)
    , check "k (5)" "Buzz" (fizz 10)
    , check "k (none)" "7" (fizz 7)
    , check "l" 20 (quadruple 5)
    ]

-- $> main
