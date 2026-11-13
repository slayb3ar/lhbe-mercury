{-# OPTIONS_GHC -Wredundant-constraints -fdefer-type-errors #-}
-- | Set 4, Module E: Redundant constraints
--
-- A constraint in a signature is a promise about what callers must supply:
--
-- > f :: Show a => a -> Int
--
-- says "call f only with a type that has Show". A constraint the function
-- body never uses is /redundant/: it forbids callers for no reason. A
-- constraint can also be stronger than needed, such as asking for @Integral@
-- when the body only uses @+@, which any @Num@ type has.
--
-- This module switches on GHC's warning for redundant constraints. In the
-- compiler output you will see "Redundant constraint: ...". Read it, find
-- the constraint, remove it, and see the warning vanish.
--
-- It also defers type errors (like Set 1, Module A), so a wrong signature
-- becomes a failing test rather than a broken module. The real error is
-- still printed. Where a test can tell the difference between right and
-- wrong, it does. For the others, the tests pass either way and your
-- mentor checks the code. Read the warnings.
module Set04.E_RedundantConstraints where

import Lhbe.Check

-- Types with some instances, but not others.
data Code = Code Int
  deriving (Eq) -- no Show, no Ord

data Note = Note Int
  deriving (Show) -- no Eq, no Ord

data Tag = Tag Int
  deriving (Eq, Show) -- no Ord

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- An earlier version said @Show a => [a] -> Int@. The body never shows
-- anything, so GHC warned "Redundant constraint: Show a". Removed:
countItems :: [a] -> Int
countItems xs = length xs

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Your copy has a warning. Find it and fix the signature.
-- SOLUTION-BEGIN stub: firstOr :: Show a => a -> [a] -> a\nfirstOr d [] = d\nfirstOr _ (x : _) = x
firstOr :: a -> [a] -> a
firstOr d [] = d
firstOr _ (x : _) = x
-- SOLUTION-END

-- - [ ] **b** Two constraints here. Is one of them redundant, or both? Read
-- the warning, then fix the signature.
-- SOLUTION-BEGIN stub: containsBoth :: (Eq a, Show a) => a -> a -> [a] -> Bool\ncontainsBoth x y xs = x `elem` xs && y `elem` xs
containsBoth :: Eq a => a -> a -> [a] -> Bool
containsBoth x y xs = x `elem` xs && y `elem` xs
-- SOLUTION-END

-- - [ ] **c** Is this at least that? Fix the signature. Run @:info Ord@ and
-- look at what comes before the @where@.
-- SOLUTION-BEGIN stub: atLeast :: (Eq a, Ord a) => a -> a -> Bool\natLeast x y = x >= y
atLeast :: Ord a => a -> a -> Bool
atLeast x y = x >= y
-- SOLUTION-END

-- - [ ] **d** No warning this time, but the constraint is stronger than the
-- body needs. The tests call this with a Double. Which class is enough?
-- SOLUTION-BEGIN stub: double :: Integral a => a -> a\ndouble x = x + x
double :: Num a => a -> a
double x = x + x
-- SOLUTION-END

-- - [ ] **e** Stronger than needed again. The tests call this with a Tag,
-- which has Eq but not Ord. Weaken the constraint.
-- SOLUTION-BEGIN stub: isFirst :: Ord a => a -> [a] -> Bool\nisFirst x (y : _) = x == y\nisFirst _ [] = False
isFirst :: Eq a => a -> [a] -> Bool
isFirst x (y : _) = x == y
isFirst _ [] = False
-- SOLUTION-END

-- - [ ] **f** Four constraints. Remove the ones that are not needed, and
-- keep the ones that are. Remove one at a time and read the messages.
-- SOLUTION-BEGIN stub: largestOr :: (Eq a, Ord a, Show a, Num a) => a -> [a] -> String\nlargestOr d xs = show (maximum (d : xs))
largestOr :: (Ord a, Show a) => a -> [a] -> String
largestOr d xs = show (maximum (d : xs))
-- SOLUTION-END

-- A helper whose signature is fine.
shown :: Show a => a -> String
shown x = show x

-- - [ ] **g** @wrapper@ passes its value on to @shown@. Which constraints
-- does it need, given what @shown@ asks for? Fix the signature.
-- SOLUTION-BEGIN stub: wrapper :: (Show a, Eq a) => a -> String\nwrapper x = shown x
wrapper :: Show a => a -> String
wrapper x = shown x
-- SOLUTION-END

-- This function has no signature. GHC works out its type.
pairNote x y = if x == y then show x else show y

-- - [ ] **h** Ask GHC for the type of @pairNote@ with @:t pairNote@ and
-- list the class names in its constraint, in alphabetical order.
neededClasses :: [String]
-- SOLUTION-BEGIN
neededClasses = ["Eq", "Show"]
-- SOLUTION-END

-- - [ ] **i** Which of these signatures would get a redundant-constraint
-- warning? A: @f :: Show a => a -> String; f = show@
-- B: @g :: Show a => a -> Int; g _ = 1@
-- C: @h :: Eq a => a -> a -> Bool; h = (==)@. Answer with the letter.
-- Try each in a scratch file.
warned :: Char
-- SOLUTION-BEGIN
warned = 'B'
-- SOLUTION-END

-- - [ ] **j** Fix the signature. There are two type variables: be careful
-- about which constraints belong to which.
-- SOLUTION-BEGIN stub: describeBoth :: (Show a, Show b, Eq a) => a -> b -> String\ndescribeBoth x y = show x ++ " and " ++ show y
describeBoth :: (Show a, Show b) => a -> b -> String
describeBoth x y = show x ++ " and " ++ show y
-- SOLUTION-END

-- - [ ] **k** The opposite problem. The signature has no constraint, and
-- the body needs one. Read the error, then fix the signature.
-- SOLUTION-BEGIN stub: cheapest :: [a] -> Maybe a\ncheapest [] = Nothing\ncheapest xs = Just (minimum xs)
cheapest :: Ord a => [a] -> Maybe a
cheapest [] = Nothing
cheapest xs = Just (minimum xs)
-- SOLUTION-END

triple :: Num a => a -> a
triple x = x * 3

-- - [ ] **l** Which of these calls would compile? In order:
-- @triple (2 :: Int)@, @triple (2.5 :: Double)@, @triple "ab"@,
-- @triple 'c'@. Then try them.
canCall :: [Bool]
-- SOLUTION-BEGIN
canCall = [True, True, False, False]
-- SOLUTION-END

-- MENTOR: Constraints as promises: ask "who is making the promise in `f :: Show a => ...`, and who must keep it?" and "what does a caller lose when the signature asks for more than the body uses?"
-- MENTOR: The learner should read the warnings aloud in the compiler output (a, b, c, f, g, j) and say which constraint each one names. Ask how else they could find the minimal set (remove one at a time and read the errors; remove the signature and ask GHC with :t).
-- MENTOR: Exercises a, b, c, f, g, j pass the tests either way. Check the code in the PR for exactly the needed constraints and for no leftover warnings.
-- MENTOR: Exercises d and e: ask which types could call the function before the change and which can now. Ask whether GHC warned about d and e, and what the difference is between "unused" and "stronger than needed". Ask how replacing a constraint by a concrete type (`Int -> Int`) differs from weakening it.
-- MENTOR: Exercise k: ask "what is GHC's suggestion, and is that always the right fix?" Ask whether the learner could change the body instead, and what each choice means for callers.

main :: IO ()
main =
  runChecks "Set 4 / E_RedundantConstraints"
    [ check "a" 7 (firstOr 0 [7 :: Int])
    , check "a (empty)" 0 (firstOr 0 ([] :: [Int]))
    , check "b" True (containsBoth (Code 1) (Code 2) [Code 2, Code 1])
    , check "b (missing)" False (containsBoth (Code 1) (Code 3) [Code 1, Code 2])
    , check "c" True (atLeast 5 (5 :: Int))
    , check "c (less)" False (atLeast 3 (5 :: Int))
    , check "c (strings)" True (atLeast "b" "a")
    , check "d" 4 (double (2 :: Double))
    , check "d (int)" 10 (double (5 :: Int))
    , check "e" True (isFirst (Tag 1) [Tag 1, Tag 2])
    , check "e (not first)" False (isFirst (Tag 2) [Tag 1, Tag 2])
    , check "e (empty)" False (isFirst (Tag 1) [])
    , check "f" "9" (largestOr 0 [3, 9, 2 :: Int])
    , check "f (strings)" "\"zed\"" (largestOr "a" ["zed", "b"])
    , check "g" "Note 4" (wrapper (Note 4))
    , check "h" ["Eq", "Show"] neededClasses
    , check "i" 'B' warned
    , check "j" "Note 1 and Tag 2" (describeBoth (Note 1) (Tag 2))
    , check "k" (Just 1) (cheapest [3, 1, 2 :: Int])
    , check "k (empty)" Nothing (cheapest ([] :: [Int]))
    , check "k (strings)" (Just "a") (cheapest ["b", "a"])
    , check "l" [True, True, False, False] canCall
    ]

-- $> main
