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
-- A section is still a function: it needs one more value before it can
-- produce a result. For example, @(`div` 2) 7@ gives @3@.
-- @map@ supplies each list element to that function and collects the results:
--
-- > map (+ 1) [1, 2, 3]    -- [2, 3, 4]
--
-- One gotcha: @(- 1)@ is the NUMBER negative one, not a section.
-- Use @subtract 1@ instead. Its argument order can be surprising:
-- @subtract 1 5@ means @5 - 1@. So @subtract 1@ waits for a number
-- and takes one away from it; @(`subtract` 1)@ does the opposite.
--
-- @filter@ works differently from @map@: its function asks a yes/no
-- question about each element. A @True@ result means keep the ORIGINAL
-- element; @False@ means discard it. It does not return a list of Bools.
-- A lambda names the element being checked:
--
-- > filter (\\x -> x > 2) [1, 2, 3, 4]    -- [3, 4]
--
-- Read @\\x -> x > 2@ as "given one element, call it x; is x greater
-- than two?" The lambda checks; filter does the keeping.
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
-- For each number x, check whether @x `mod` 3 == 0@. The check returns
-- a Bool; filter keeps x when that Bool is True. Preserve input order.
-- @(`mod` 3)@ alone is a function, not a remainder to compare with zero.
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

-- Normally the function comes first: @double 5@ gives @10@.
-- We want a new spelling with the value first: @5 |> double@.
-- These must mean exactly the same thing. The symbols @|>@ have no
-- built-in behaviour: exercise g is where YOU give them that meaning.
-- This is ordinary function application, not IO or a special kind of list.
--
-- An operator can be defined with its arguments on either side:
--
-- > infixl 6 <+>
-- > (<+>) :: Int -> Int -> Int
-- > left <+> right = left + right
--
-- Here @<+>@ is the function name; left and right name its arguments.
-- For @|>@, the left argument will be a value and the right a FUNCTION.
--
-- The declaration below controls grouping, not what the operator does.
-- @infixl@ means a chain groups to the left:
-- @x |> f |> g@ means @(x |> f) |> g@, or @g (f x)@.
-- The low precedence (1) lets function arguments stay together:
-- @xs |> map double@ means @xs |> (map double)@.
infixl 1 |>

-- - [ ] **g** Define the "pipe" operator: @x |> f@ must mean @f x@.
-- Read the type below as: take a value of type a, then a function from
-- a to b, and return its result of type b. The result type may differ:
-- @5 |> double@ should give @10@; @"abc" |> length@ should give @3@.
-- Start the definition with @x |> f = ...@. On the right, apply f to x.
-- Do not use map: this operator passes ONE value (which might be a list).
(|>) :: a -> (a -> b) -> b
-- SOLUTION-BEGIN stub: (|>) = todo
x |> f = f x
-- SOLUTION-END

-- - [ ] **h** Use your operator from g to add one to each number, then
-- keep the even results. Start with @pipeline xs = xs |> ... |> ...@.
-- Replace the first dots with a function that transforms the whole list
-- (map with an add-one section), and the second with a function that keeps
-- even numbers (filter with even). The list flows through both steps:
--
-- > [1, 2, 3, 4]  -- input
-- > [2, 3, 4, 5]  -- after adding one to each number
-- > [2, 4]        -- after keeping the even numbers
--
-- Do not put parentheses around the whole chain. Parentheses around a
-- section, such as @(+ 1)@, are still needed.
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
