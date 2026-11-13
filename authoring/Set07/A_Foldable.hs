-- | Set 7, Module A: Foldable and the folds
--
-- @Foldable@ is the class of containers whose elements can be combined one
-- by one. Lists, @Maybe@, pairs and trees are all Foldable, so functions
-- like @sum@, @length@, @elem@, @maximum@, @null@, @any@ and @toList@ work
-- on all of them:
--
-- > sum :: (Foldable t, Num a) => t a -> a
--
-- Here @t@ stands for a container type. All of these are built on folds:
--
-- > foldr :: Foldable t => (a -> b -> b) -> b -> t a -> b   -- nests to the right
-- > foldl :: Foldable t => (b -> a -> b) -> b -> t a -> b   -- nests to the left
--
-- @foldl'@ is @foldl@ that forces its accumulator at each step; @foldr'@ is
-- the strict version of @foldr@. Both live in @Data.Foldable@. The
-- difference shows up in WHICH elements get evaluated and WHEN.
--
-- When a result can be undefined or an exception, tests below use
-- @undefined@: evaluating it raises an exception, so a test failure tells
-- you the element was evaluated.
module Set07.A_Foldable where

import Data.Foldable (foldl', foldr', toList)
import Data.Monoid (Sum (..))
import Lhbe.Check

-- | A binary tree. Deriving Foldable folds it in order: left, element, right.
data Tree a = Leaf | Node (Tree a) a (Tree a)
  deriving (Show, Eq, Foldable)

-- | In order, this holds 10, 20, 30. The first thing visited is NOT the root.
payments :: Tree Int
payments = Node (Node Leaf 10 Leaf) 20 (Node Leaf 30 Leaf)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | The total of any container of amounts.
totalAmount :: Foldable t => t Int -> Int
totalAmount xs = sum xs

-- ---------------------------------------------------------------------
-- Exercises: the standard functions on any container
-- ---------------------------------------------------------------------

-- - [ ] **a** The number of items in any container. Use `length`. What does
-- it give for @(\"ignored\", 'z')@? Try it in GHCi before you look at the
-- tests.
itemCount :: Foldable t => t a -> Int
-- SOLUTION-BEGIN
itemCount xs = length xs
-- SOLUTION-END

-- - [ ] **b** Is any amount above the limit? The limit comes first. Use
-- `any`.
anyOverLimit :: Foldable t => Int -> t Int -> Bool
-- SOLUTION-BEGIN
anyOverLimit limit xs = any (> limit) xs
-- SOLUTION-END

-- - [ ] **c** The largest amount, or `Nothing` if the container is empty.
-- `maximum` alone crashes on an empty container. Use `null` as well.
largestAmount :: Foldable t => t Int -> Maybe Int
-- SOLUTION-BEGIN
largestAmount xs
  | null xs = Nothing
  | otherwise = Just (maximum xs)
-- SOLUTION-END

-- - [ ] **d** The amounts of a tree as a list, in the order the tree is
-- folded. Use `toList`.
toListInOrder :: Tree a -> [a]
-- SOLUTION-BEGIN
toListInOrder t = toList t
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: building the standard functions from folds
-- ---------------------------------------------------------------------

-- - [ ] **e** `sum` for any container, using `foldr` and `(+)`.
totalViaFoldr :: Foldable t => t Int -> Int
-- SOLUTION-BEGIN
totalViaFoldr xs = foldr (+) 0 xs
-- SOLUTION-END

-- - [ ] **f** `length` for any container, using `foldr` and a lambda that
-- ignores the element.
lengthViaFoldr :: Foldable t => t a -> Int
-- SOLUTION-BEGIN
lengthViaFoldr xs = foldr (\_ n -> n + 1) 0 xs
-- SOLUTION-END

-- - [ ] **g** `toList` for any container, using `foldr` and the list
-- constructor `(:)`.
toListViaFoldr :: Foldable t => t a -> [a]
-- SOLUTION-BEGIN
toListViaFoldr xs = foldr (:) [] xs
-- SOLUTION-END

-- - [ ] **h** The elements in reverse order, using `foldl`. The step
-- function takes the accumulator FIRST.
reverseAny :: Foldable t => t a -> [a]
-- SOLUTION-BEGIN
reverseAny xs = foldl (\acc x -> x : acc) [] xs
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: how the folds differ
-- ---------------------------------------------------------------------

-- - [ ] **i** Is any payment above 100? Use `foldr` with a lambda, not
-- `any`. The tests include a list whose tail is `undefined` after the answer
-- is already known. Which fold lets you stop early, and why?
hasBigPayment :: [Int] -> Bool
-- SOLUTION-BEGIN
hasBigPayment xs = foldr (\x rest -> x > 100 || rest) False xs
-- SOLUTION-END

-- - [ ] **j** Predict, then check each expression in GHCi. Write @Just n@
-- for the result @n@ and `Nothing` if GHCi shows an exception. In order:
--
-- > 1. foldl  (\_ x -> x) 0 [undefined, 2]
-- > 2. foldl' (\_ x -> x) 0 [undefined, 2]
-- > 3. foldr  (\x _ -> x) 0 [1, undefined]
-- > 4. foldr  (\_ n -> n + 1) 0 [undefined, undefined]
-- > 5. foldr' (\x _ -> x) 0 [1, undefined]
predictions :: [Maybe Int]
-- SOLUTION-BEGIN
predictions = [Just 2, Nothing, Just 1, Just 2, Nothing]
-- SOLUTION-END

-- - [ ] **k** Sum a long list without building up unevaluated additions.
-- Use `foldl'`. (The tests cannot tell the difference from `foldl` here;
-- your mentor will read the code.)
sumStrict :: [Int] -> Int
-- SOLUTION-BEGIN
sumStrict xs = foldl' (+) 0 xs
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: your own Foldable
-- ---------------------------------------------------------------------

-- | A receipt: line items, and an optional tip.
data Receipt a = Receipt [a] (Maybe a)
  deriving (Show, Eq)

-- - [ ] **l** Write the `Foldable` instance for `Receipt` by defining only
-- `foldr`. The items come first, in order, then the tip if there is one.
-- Then check that `sum`, `length`, `toList` and `maximum` all work on a
-- `Receipt`, with no more code.
-- SOLUTION-BEGIN stub: instance Foldable Receipt where foldr = todo
instance Foldable Receipt where
  foldr f z (Receipt items tip) = foldr f (foldr f z tip) items
-- SOLUTION-END

-- - [ ] **m** The total AND the count for any container in one fold. Use
-- `foldMap` with a function that turns each @x@ into @(Sum x, Sum 1)@.
totalAndCount :: Foldable t => t Int -> (Sum Int, Sum Int)
-- SOLUTION-BEGIN
totalAndCount xs = foldMap (\x -> (Sum x, Sum 1)) xs
-- SOLUTION-END

-- MENTOR: Must-cover: the differences between the folds. Make sure the learner can explain, with a concrete example from i and j, why `foldr` can stop early when the step function ignores its second argument, why `foldl` still has to walk the whole list, and what `foldl'` changes (the accumulator is evaluated at each step, so no chain of unevaluated additions). Ask them to say which fold they would pick for `sum` over a million numbers and why.
-- MENTOR: Exercise j: have the learner write their prediction BEFORE running anything and rate their confidence. Then ask about every surprise. The tests only compare their answers with fixed expectations; it is the prediction that matters. For item 5 (`foldr'`) ask the learner to read its documentation on Hoogle first.
-- MENTOR: Exercise a: `length` of a pair is 1. Ask "what is the Foldable instance for a pair, and which component does it fold over?" Ask how the type `(,) a` fits `Foldable t => t b`.
-- MENTOR: Exercise c: ask why `maximum` is safe on a list we just checked with `null` but unsafe in general, and link back to totality (Set 6 E).
-- MENTOR: Exercise k: the tests pass with plain `foldl` too, so check the code. Ask if the learner knows whether optimisation changes the answer, and how they would find out.
-- MENTOR: Exercise l: ask which methods the learner got for free and why defining `foldr` alone is enough. Where would they look to find out the minimal definition?

main :: IO ()
main =
  runChecks "Set 7 / A_Foldable"
    [ check "a" 3 (itemCount [1, 2, 3 :: Int])
    , check "a (maybe)" 1 (itemCount (Just 'x'))
    , check "a (nothing)" 0 (itemCount (Nothing :: Maybe Int))
    , check "a (tree)" 3 (itemCount payments)
    , check "a (pair)" 1 (itemCount ("ignored", 'z'))
    , check "b" True (anyOverLimit 100 [5, 150])
    , check "b (none)" False (anyOverLimit 100 (Just 50))
    , check "b (tree)" True (anyOverLimit 25 payments)
    , check "b (tree, none)" False (anyOverLimit 30 payments)
    , check "b (empty)" False (anyOverLimit 0 (Nothing :: Maybe Int))
    , check "c" (Just 9) (largestAmount [3, 9, 4])
    , check "c (empty list)" Nothing (largestAmount [])
    , check "c (nothing)" Nothing (largestAmount (Nothing :: Maybe Int))
    , check "c (tree)" (Just 30) (largestAmount payments)
    , check "c (empty tree)" Nothing (largestAmount (Leaf :: Tree Int))
    , check "d" [10, 20, 30] (toListInOrder payments)
    , check "d (empty)" [] (toListInOrder (Leaf :: Tree Int))
    , check "e" 6 (totalViaFoldr [1, 2, 3])
    , check "e (tree)" 60 (totalViaFoldr payments)
    , check "e (nothing)" 0 (totalViaFoldr Nothing)
    , check "f" 3 (lengthViaFoldr "abc")
    , check "f (tree)" 3 (lengthViaFoldr payments)
    , check "f (empty)" 0 (lengthViaFoldr (Nothing :: Maybe Int))
    , check "g" [1, 2, 3] (toListViaFoldr [1, 2, 3 :: Int])
    , check "g (tree)" [10, 20, 30] (toListViaFoldr payments)
    , check "g (just)" [7] (toListViaFoldr (Just (7 :: Int)))
    , check "h" [3, 2, 1] (reverseAny [1, 2, 3 :: Int])
    , check "h (tree)" [30, 20, 10] (reverseAny payments)
    , check "h (empty)" [] (reverseAny (Nothing :: Maybe Int))
    , check "i" True (hasBigPayment [5, 500, 7])
    , check "i (none)" False (hasBigPayment [5, 6])
    , check "i (empty)" False (hasBigPayment [])
    , check "i (stops early)" True (hasBigPayment (5 : 500 : undefined))
    , check "j" [Just 2, Nothing, Just 1, Just 2, Nothing] predictions
    , check "k" 500000500000 (sumStrict [1 .. 1000000])
    , check "k (empty)" 0 (sumStrict [])
    , check "l" [10, 20, 5] (toList (Receipt [10, 20] (Just (5 :: Int))))
    , check "l (no tip)" 30 (sum (Receipt [10, 20] (Nothing :: Maybe Int)))
    , check "l (empty)" 0 (length (Receipt ([] :: [Int]) Nothing))
    , check "l (maximum)" 20 (maximum (Receipt [10, 20] (Just (5 :: Int))))
    , check "m" (Sum 6, Sum 3) (totalAndCount [1, 2, 3])
    , check "m (tree)" (Sum 60, Sum 3) (totalAndCount payments)
    , check "m (empty)" (Sum 0, Sum 0) (totalAndCount (Nothing :: Maybe Int))
    ]

-- $> main
