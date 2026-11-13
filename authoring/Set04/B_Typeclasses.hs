-- | Set 4, Module B: Typeclasses and their operations
--
-- A /typeclass/ is a named set of operations (the /methods/ of the class)
-- that several types can each implement. Here is a class, as you will read
-- them:
--
-- > class Priced a where
-- >   price :: a -> Int
-- >   label :: a -> String
--
-- "A type @a@ is Priced if it has a @price@ and a @label@." An /instance/
-- says that a particular type has them; the instances in this file are
-- written for you (Module C covers writing your own).
--
-- A /constraint/ in a signature, written before the @=>@, says what the
-- function needs from its type variable:
--
-- > describeAll :: Priced a => [a] -> [String]
--
-- You will also meet the standard classes @Show@, @Eq@ and @Ord@. Use
-- @:info Priced@, @:info Eq@ and @:t price@ in GHCi to read definitions and
-- types. The data types below have a @deriving@ line; ignore it for now.
module Set04.B_Typeclasses where

import Data.List (sortOn)
import Lhbe.Check

class Priced a where
  price :: a -> Int -- in cents
  label :: a -> String

data Item = Item String Int
  deriving (Eq, Show)

data Plan = Basic | Pro | Enterprise
  deriving (Eq, Ord, Show)

instance Priced Item where
  price (Item _ cents) = cents
  label (Item name _) = name

instance Priced Plan where
  price Basic = 0
  price Pro = 1500
  price Enterprise = 9900
  label Basic = "basic"
  label Pro = "pro"
  label Enterprise = "enterprise"

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- The constraint lets us call the method @label@ on values of type @a@.
-- Without it, GHC would not know that an @a@ has a label.
describeAll :: Priced a => [a] -> [String]
describeAll xs = map label xs

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** The total price of a list of anything Priced.
totalPrice :: Priced a => [a] -> Int
-- SOLUTION-BEGIN
totalPrice xs = sum (map price xs)
-- SOLUTION-END

-- - [ ] **b** The labels of everything strictly more expensive than the
-- limit. Use `filter` and a lambda, then `map`.
expensiveLabels :: Priced a => Int -> [a] -> [String]
-- SOLUTION-BEGIN
expensiveLabels limit xs = map label (filter (\x -> price x > limit) xs)
-- SOLUTION-END

-- - [ ] **c** In GHCi, run @:t price@. Which is the type it shows?
-- A: @a -> Int@. B: @Priced a => a -> Int@. C: @Item -> Int@.
-- Answer with the letter.
priceType :: Char
-- SOLUTION-BEGIN
priceType = 'B'
-- SOLUTION-END

-- - [ ] **d** Run @:info Eq@, @:info Show@ and @:info Ord@ and count the
-- methods in each class definition. Answer as (Eq, Show, Ord).
methodCounts :: (Int, Int, Int)
-- SOLUTION-BEGIN
methodCounts = (2, 3, 7)
-- SOLUTION-END

-- - [ ] **e** Are all the elements equal to each other? An empty list
-- counts as yes. You need a constraint from the standard classes, and it is
-- already in the signature: which method does it give you?
allSame :: Eq a => [a] -> Bool
-- SOLUTION-BEGIN
allSame [] = True
allSame (x : xs) = all (\y -> y == x) xs
-- SOLUTION-END

-- - [ ] **f** The biggest element, or Nothing for an empty list. Use
-- `maximum`, but not on an empty list.
highest :: Ord a => [a] -> Maybe a
-- SOLUTION-BEGIN
highest [] = Nothing
highest xs = Just (maximum xs)
-- SOLUTION-END

-- - [ ] **g** Is the first thing strictly cheaper than the second? It works
-- for Items and for Plans.
cheaperThan :: Priced a => a -> a -> Bool
-- SOLUTION-BEGIN
cheaperThan x y = price x < price y
-- SOLUTION-END

-- - [ ] **h** A line for a receipt: the label, then a colon and a space,
-- then the price. @report (Item "pen" 150)@ is @"pen: 150"@.
report :: Priced a => a -> String
-- SOLUTION-BEGIN
report x = label x ++ ": " ++ show (price x)
-- SOLUTION-END

-- - [ ] **i** Show the thing itself (with `show`), then " costs ", then its
-- price. Two constraints, so the signature has two.
describeFull :: (Show a, Priced a) => a -> String
-- SOLUTION-BEGIN
describeFull x = show x ++ " costs " ++ show (price x)
-- SOLUTION-END

-- - [ ] **j** The larger of two values. There is no signature in your
-- copy of this exercise: write the most general one you can. Remove each
-- constraint and read GHC's complaint to be sure you need it.
-- SOLUTION-BEGIN stub: larger x y = if x > y then x else y
larger :: Ord a => a -> a -> a
larger x y = if x > y then x else y
-- SOLUTION-END

-- - [ ] **k** Sort anything Priced by price, cheapest first. @sortOn@ takes
-- a function that gives each element's sorting key.
sortByPrice :: Priced a => [a] -> [a]
-- SOLUTION-BEGIN
sortByPrice xs = sortOn price xs
-- SOLUTION-END

-- - [ ] **l** Predict the result of each of these four expressions, as
-- Strings in this order: @show [Basic, Pro]@, @show (Just Pro)@,
-- @show (Just (-3))@, @show "hi"@. Then check each in GHCi. Careful with
-- the last: the answer you write is the text `show` produces.
shows4 :: [String]
-- SOLUTION-BEGIN
shows4 = ["[Basic,Pro]", "Just Pro", "Just (-3)", "\"hi\""]
-- SOLUTION-END

-- MENTOR: Make sure the learner can say, in their own words, what a class is (a set of operations) and what the constraint in a signature promises. Ask "what would GHC need to know to compile `label x` for an unknown `a`?"
-- MENTOR: Exercises c and d: the learner should be reading `:info` output fluently. Ask them to point at the method list and at the instance list, and to say what each line means.
-- MENTOR: Exercise e and j: ask "which operation of which class does this use?" before they write the constraint. Ask what happens if they use `==` without an `Eq a`, and have them read the error.
-- MENTOR: Ask why Eq has both `==` and `/=`, and why Ord has seven methods. Do not explain; ask what they would need to write for a new type, and revisit in Module C.
-- MENTOR: Exercise l: ask why `show "hi"` has quotes in it, and why `Just (-3)` has brackets. Ask what happens with `show (+ 1)` and why.

main :: IO ()
main =
  runChecks "Set 4 / B_Typeclasses"
    [ check "a" 6000 (totalPrice [Item "pen" 1500, Item "lamp" 4500])
    , check "a (plans)" 11400 (totalPrice [Basic, Pro, Enterprise])
    , check "a (empty)" 0 (totalPrice ([] :: [Item]))
    , check "b" ["lamp", "desk"] (expensiveLabels 1000 [Item "pen" 150, Item "lamp" 4000, Item "desk" 20000])
    , check "b (strict)" [] (expensiveLabels 20000 [Item "desk" 20000])
    , check "b (plans)" ["pro", "enterprise"] (expensiveLabels 0 [Basic, Pro, Enterprise])
    , check "c" 'B' priceType
    , check "d" (2, 3, 7) methodCounts
    , check "e" True (allSame [1, 1, 1 :: Int])
    , check "e (differ)" False (allSame [1, 2 :: Int])
    , check "e (empty)" True (allSame ([] :: [Int]))
    , check "e (last differs)" False (allSame "aab")
    , check "f" (Just 9) (highest [3, 9, 2 :: Int])
    , check "f (empty)" Nothing (highest ([] :: [Int]))
    , check "f (plans)" (Just Enterprise) (highest [Pro, Enterprise, Basic])
    , check "f (strings)" (Just "b") (highest ["b", "a"])
    , check "g" True (cheaperThan Basic Pro)
    , check "g (reverse)" False (cheaperThan Pro Basic)
    , check "g (equal)" False (cheaperThan Pro Pro)
    , check "g (items)" True (cheaperThan (Item "a" 5) (Item "b" 7))
    , check "h" "pen: 150" (report (Item "pen" 150))
    , check "h (plan)" "pro: 1500" (report Pro)
    , check "i" "Pro costs 1500" (describeFull Pro)
    , check "i (item)" "Item \"pen\" 150 costs 150" (describeFull (Item "pen" 150))
    , check "j" 5 (larger 3 (5 :: Int))
    , check "j (first bigger)" 5 (larger 5 (3 :: Int))
    , check "j (plans)" Enterprise (larger Enterprise Pro)
    , check "j (strings)" "b" (larger "a" "b")
    , check "k" [Basic, Pro, Enterprise] (sortByPrice [Enterprise, Basic, Pro])
    , check "k (stable)" [Item "b" 3, Item "a" 5, Item "c" 5] (sortByPrice [Item "a" 5, Item "b" 3, Item "c" 5])
    , check "l" ["[Basic,Pro]", "Just Pro", "Just (-3)", "\"hi\""] shows4
    ]

-- $> main
