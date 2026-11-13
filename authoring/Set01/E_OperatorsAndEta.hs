-- | Set 1, Module E: Operators, sections and eta reduction
--
-- Operators like @+@ and @++@ are just functions written between their
-- arguments. Any two-argument function can be used the same way with
-- backticks: @17 `div` 5@ means @div 17 5@.
--
-- A /section/ gives an operator only one of its arguments, giving a
-- function waiting for the other:
--
-- > (+ 1)        -- \\x -> x + 1
-- > (2 *)        -- \\x -> 2 * x
-- > (`div` 2)    -- \\x -> x `div` 2
-- > ("Hi " ++)   -- \\x -> "Hi " ++ x
--
-- Sections slot straight into @map@: @map (+ 1) [1, 2, 3]@. One gotcha:
-- @(- 1)@ is the NUMBER negative one, not a section. Use @subtract 1@.
--
-- /Eta reduction/ removes an argument that appears on both sides:
--
-- > sumAll xs = sum xs     -- the long way
-- > sumAll    = sum        -- same function
--
-- The tests cannot tell the two apart. Your mentor will check the code, so
-- do the reduction and leave no unused names behind.
--
-- You can also define your own operators. Their name is made of symbols,
-- and you declare how tightly they bind with @infixl@/@infixr@ plus a
-- number.
module Set01.E_OperatorsAndEta where

import Lhbe.Check

double :: Int -> Int
double x = x * 2

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Add one to every element, using a section.
incrementAll :: [Int] -> [Int]
incrementAll = map (+ 1)

-- ---------------------------------------------------------------------
-- Exercises: sections and backticks
-- ---------------------------------------------------------------------

-- - [ ] **a** Halve every number (whole-number division) using a section
-- with backticks.
halveAll :: [Int] -> [Int]
-- SOLUTION-BEGIN
halveAll = map (`div` 2)
-- SOLUTION-END

-- - [ ] **b** Put an exclamation mark after every String, using a section
-- of ++.
exclaimAll :: [String] -> [String]
-- SOLUTION-BEGIN
exclaimAll = map (++ "!")
-- SOLUTION-END

-- - [ ] **c** Put "Hello, " in front of every String, using a section of ++.
-- It is not the same section as the last one. Why?
greetAll :: [String] -> [String]
-- SOLUTION-BEGIN
greetAll = map ("Hello, " ++)
-- SOLUTION-END

-- - [ ] **d** Subtract ten from every number. Beware: @(- 10)@ is not a
-- section.
subtractTen :: [Int] -> [Int]
-- SOLUTION-BEGIN
subtractTen = map (subtract 10)
-- SOLUTION-END

-- - [ ] **e** Keep the multiples of three. Use `filter` and a lambda.
multiplesOfThree :: [Int] -> [Int]
-- SOLUTION-BEGIN
multiplesOfThree = filter (\n -> n `mod` 3 == 0)
-- SOLUTION-END

-- - [ ] **f** Is the character a vowel (a, e, i, o, u)? Use `elem` in
-- backticks.
isVowel :: Char -> Bool
-- SOLUTION-BEGIN
isVowel c = c `elem` "aeiou"
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: defining an operator
-- ---------------------------------------------------------------------

infixl 1 |>

-- - [ ] **g** Define the "pipe" operator: @x |> f@ applies f to x. It lets
-- you read a chain of steps left to right.
(|>) :: a -> (a -> b) -> b
-- SOLUTION-BEGIN stub: (|>) = todo
x |> f = f x
-- SOLUTION-END

-- - [ ] **h** Add one to each number, then keep the even ones, written as a
-- chain with |>. Do not use any brackets around the whole chain.
pipeline :: [Int] -> [Int]
-- SOLUTION-BEGIN
pipeline xs = xs |> map (+ 1) |> filter even
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: eta reduction (the tests pass either way; your mentor checks
-- the code)
-- ---------------------------------------------------------------------

-- - [ ] **i** Eta-reduce: remove @xs@.
sumAll :: [Int] -> Int
-- SOLUTION-BEGIN stub: sumAll xs = sum xs
sumAll = sum
-- SOLUTION-END

-- - [ ] **j** Eta-reduce: remove @xs@.
lengthsOfAll :: [String] -> [Int]
-- SOLUTION-BEGIN stub: lengthsOfAll xs = map length xs
lengthsOfAll = map length
-- SOLUTION-END

-- - [ ] **k** Eta-reduce as far as you can without anything new. Hint: you
-- can remove one argument but not both.
addToAll :: Int -> [Int] -> [Int]
-- SOLUTION-BEGIN stub: addToAll n xs = map (+ n) xs
addToAll n = map (+ n)
-- SOLUTION-END

-- - [ ] **l** Eta-reduce: remove @xs@.
keepEvens :: [Int] -> [Int]
-- SOLUTION-BEGIN stub: keepEvens xs = filter even xs
keepEvens = filter even
-- SOLUTION-END

-- - [ ] **m** Eta-reduce: remove @s@. It uses `isVowel` from exercise f.
vowelsOnly :: String -> String
-- SOLUTION-BEGIN stub: vowelsOnly s = filter isVowel s
vowelsOnly = filter isVowel
-- SOLUTION-END

-- MENTOR: Exercise d: if the learner writes `(-10)` the type error is the lesson. Ask them to read it and say what `(-10)` is.
-- MENTOR: Exercise b vs c: the section's side matters. Ask the learner to say each section as a lambda.
-- MENTOR: Exercises i-m: tests pass for the unreduced form. Verify the reduced form in the PR. Ask "why can we remove xs?" and "why can't we remove n in k?" (hint: the type of map (+ n) is a function waiting for the list, but `n` is used inside, so it stays).
-- MENTOR: Exercise g: watch for the learner reaching for `$` or `.` from elsewhere. Ask what type `|>` has and how it differs from function application.
-- MENTOR: Operator fixity: ask what would go wrong in exercise h if `|>` bound tighter than function application.

main :: IO ()
main =
  runChecks "Set 1 / E_OperatorsAndEta"
    [ check "a" [5, 3] (halveAll [10, 7])
    , check "b" ["hi!", "yo!"] (exclaimAll ["hi", "yo"])
    , check "c" ["Hello, Ada", "Hello, Bo"] (greetAll ["Ada", "Bo"])
    , check "d" [5, -7] (subtractTen [15, 3])
    , check "e" [3, 6, 9] (multiplesOfThree [1, 3, 4, 6, 9, 10])
    , check "f" True (isVowel 'e')
    , check "f (consonant)" False (isVowel 'z')
    , check "g" 10 (5 |> double)
    , check "g (string)" 3 ("abc" |> length)
    , check "h" [2, 4] (pipeline [1, 2, 3, 4])
    , check "i" 6 (sumAll [1, 2, 3])
    , check "j" [1, 2] (lengthsOfAll ["a", "bb"])
    , check "k" [3, 4] (addToAll 2 [1, 2])
    , check "l" [2, 4] (keepEvens [1, 2, 3, 4])
    , check "m" "aei" (vowelsOnly "bacedif")
    ]

-- $> main
