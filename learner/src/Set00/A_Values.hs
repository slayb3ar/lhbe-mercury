-- | Set 0, Module A: Values, types and operators
--
-- Haskell code is built from /expressions/. Every expression has a value
-- and a type. In GHCi you evaluate an expression by typing it, and ask for
-- its type with @:t@:
--
-- > ghci> 2 + 3
-- > 5
-- > ghci> :t 'x'
-- > 'x' :: Char
--
-- Common types: Int (whole numbers), Double (decimals), Bool (True or
-- False), Char ('a') and String ("text").
--
-- Useful operators: + - * for arithmetic, / for Double division, `div` and
-- `mod` for whole-number division and remainder, == > < for comparing,
-- && and || for "and" and "or", and ++ for joining two Strings.
--
-- How the exercises work: each one is defined as 'todo'. Replace 'todo'
-- with your own expression and save. The output shows [x] for passed,
-- [ ] for not done yet, and [!] for wrong. Tick the checkbox in the
-- comment when you pass.
--
-- Write the expression that produces the answer; do not just type the
-- answer in. Your mentor will check.
module Set00.A_Values where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | The sum of 2 and 3, as an Int.
exampleSum :: Int
exampleSum = 2 + 3

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Multiply 6 by 7.
exA :: Int
exA = todo

-- - [ ] **b** Divide 7 by 2 as a Double (the answer has a decimal part).
exB :: Double
exB = todo

-- - [ ] **c** Whole-number division: how many times does 5 go into 17?
-- Hint: `div`.
exC :: Int
exC = todo

-- - [ ] **d** What is left over when you divide 17 by 5? Hint: `mod`.
exD :: Int
exD = todo

-- - [ ] **e** Is 12 + 30 equal to 42, AND is 5 less than 3? Write the
-- comparisons and join them with &&.
exE :: Bool
exE = todo

-- - [ ] **f** Join "Hello, " and "Haskell" into one String.
exF :: String
exF = todo

-- - [ ] **g** How many characters are in "Haskell"? Hint: ask Hoogle or
-- GHCi for a function of type String -> Int, or try `length`.
exG :: Int
exG = todo

-- - [ ] **h** The first character of "Haskell". Hint: `head`.
exH :: Char
exH = todo

-- - [ ] **i** Turn the number 42 into the String "42" (starting from the
-- expression 6 * 7). Hint: `show`.
exI :: String
exI = todo

-- - [ ] **j** Divide the length of "Haskell" by 2, as a Double.
-- Int and Double do not mix, so convert with `fromIntegral`. Read the type
-- error you get before you fix it.
exJ :: Double
exJ = todo

-- Now use GHCi's :t to find some types. Write each answer as a String,
-- exactly as GHCi prints the part after '::'.

-- - [ ] **k** In GHCi: @:t True@
exK :: String
exK = todo

-- - [ ] **l** In GHCi: @:t not@  (the arrow means "takes a ... and gives a ...")
exL :: String
exL = todo

-- - [ ] **m** In GHCi: @:t length "abc"@
exM :: String
exM = todo

-- - [ ] **n** In GHCi: @:t "abc" ++ "def"@
-- Surprise? Write what GHCi prints, then ask your mentor why.
exN :: String
exN = todo


main :: IO ()
main =
  runChecks "Set 0 / A_Values"
    [ check "a" 42 exA
    , checkApprox "b" 3.5 exB
    , check "c" 3 exC
    , check "d" 2 exD
    , check "e" False exE
    , check "f" "Hello, Haskell" exF
    , check "g" 7 exG
    , check "h" 'H' exH
    , check "i" "42" exI
    , checkApprox "j" 3.5 exJ
    , check "k" "Bool" (norm exK)
    , check "l" "Bool->Bool" (norm exL)
    , check "m" "Int" (norm exM)
    , checkWith "n" (\s -> norm s `elem` ["[Char]", "String"]) exN
    ]
  where
    norm = filter (/= ' ')

-- $> main
