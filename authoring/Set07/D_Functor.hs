-- | Set 7, Module D: Functor
--
-- Many types hold values of another type: @Maybe Int@, @[Int]@,
-- @Either String Int@. Often you want to change the held values and leave
-- the surrounding structure alone. The class @Functor@ has one method for
-- this:
--
-- > fmap :: Functor f => (a -> b) -> f a -> f b
-- > (<$>) :: Functor f => (a -> b) -> f a -> f b    -- the same, as an operator
--
-- Here @f@ is a type constructor of kind @Type -> Type@, such as @Maybe@,
-- @[]@ or @Either String@. The function is applied to the values inside; the
-- shape (the @Just@, the length of the list, the @Left@) is kept.
--
-- > fmap (+ 1) (Just 2)     -- Just 3
-- > fmap (+ 1) Nothing      -- Nothing
-- > fmap (+ 1) [1, 2]       -- [2, 3]
--
-- An instance is expected to obey two laws, which GHC does not check:
--
-- > fmap id x == x
-- > fmap (f . g) x == fmap f (fmap g x)
module Set07.D_Functor where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Add a fee of 5 to an amount that may be missing.
withFee :: Maybe Int -> Maybe Int
withFee amount = fmap (+ 5) amount

-- ---------------------------------------------------------------------
-- Exercises: using fmap on existing types
-- ---------------------------------------------------------------------

-- - [ ] **a** The length of an optional name. Use `fmap`.
nameLength :: Maybe String -> Maybe Int
-- SOLUTION-BEGIN
nameLength name = fmap length name
-- SOLUTION-END

-- - [ ] **b** Look up an account's balance and double it. Use `lookup` and
-- the operator `<$>`, with no `case`.
lookupDoubled :: String -> [(String, Int)] -> Maybe Int
-- SOLUTION-BEGIN
lookupDoubled name table = (* 2) <$> lookup name table
-- SOLUTION-END

-- - [ ] **c** Double every amount in a list, using `<$>` and not `map`.
-- What is the difference between `fmap` and `map` on a list?
doubleAll :: [Int] -> [Int]
-- SOLUTION-BEGIN
doubleAll xs = (* 2) <$> xs
-- SOLUTION-END

-- - [ ] **d** Turn a successful amount into text and leave a failure
-- untouched. Use `fmap` on the `Either`. Which side does it change?
renderAmount :: Either String Int -> Either String String
-- SOLUTION-BEGIN
renderAmount r = fmap show r
-- SOLUTION-END

-- - [ ] **e** Add 1 to the number in a labelled pair, using `fmap` on the
-- pair itself. The label must stay. Which component does `fmap` change?
bumpSecond :: (String, Int) -> (String, Int)
-- SOLUTION-BEGIN
bumpSecond p = fmap (+ 1) p
-- SOLUTION-END

-- - [ ] **f** Double a price, then add a fee of 5, as a function from price
-- to total. Use `fmap` on the FUNCTION @(* 2)@ with the function @(+ 5)@. No
-- lambda and no composition operator. Find out what `fmap` does for
-- functions by trying it.
doubleThenFee :: Int -> Int
-- SOLUTION-BEGIN
doubleThenFee = fmap (+ 5) (* 2)
-- SOLUTION-END

-- - [ ] **g** Add a fee of 5 to every amount that is present in a list of
-- optional amounts. Two layers of container, so two uses of `fmap`.
addFeeToAll :: [Maybe Int] -> [Maybe Int]
-- SOLUTION-BEGIN
addFeeToAll xs = fmap (fmap (+ 5)) xs
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: writing instances
-- ---------------------------------------------------------------------

-- | Two values of the same type, such as a before and an after amount.
data Pair a = Pair a a deriving (Show, Eq)

-- - [ ] **h** Write the `Functor` instance for `Pair`. Apply the function to
-- both values.
-- SOLUTION-BEGIN stub: instance Functor Pair where fmap = todo
instance Functor Pair where
  fmap f (Pair x y) = Pair (f x) (f y)
-- SOLUTION-END

-- | Either a failure of type @e@ or a success of type @a@.
data Result e a = Failure e | Success a deriving (Show, Eq)

-- - [ ] **i** Write the `Functor` instance for @Result e@. Notice what is
-- written after `Functor`: not @Result@ and not @Result e a@. Why? Change
-- only success values; failures stay as they are.
-- SOLUTION-BEGIN stub: instance Functor (Result e) where fmap = todo
instance Functor (Result e) where
  fmap _ (Failure e) = Failure e
  fmap f (Success x) = Success (f x)
-- SOLUTION-END

-- | A binary tree.
data Tree a = Leaf | Node (Tree a) a (Tree a) deriving (Show, Eq)

-- - [ ] **j** Write the `Functor` instance for `Tree`. The subtrees are
-- trees too, so use `fmap` recursively on them.
-- SOLUTION-BEGIN stub: instance Functor Tree where fmap = todo
instance Functor Tree where
  fmap _ Leaf = Leaf
  fmap f (Node l x r) = Node (fmap f l) (f x) (fmap f r)
-- SOLUTION-END

-- | An order with an id and some contents.
data Order a = Order Int a deriving (Show, Eq)

-- - [ ] **k** Write the `Functor` instance for `Order`. The function changes
-- the contents only. The order id must not change.
-- SOLUTION-BEGIN stub: instance Functor Order where fmap = todo
instance Functor Order where
  fmap f (Order i x) = Order i (f x)
-- SOLUTION-END

-- | Counts how many times it has been mapped over. This instance compiles.
data Counted a = Counted Int a deriving (Show, Eq)

instance Functor Counted where
  fmap f (Counted n x) = Counted (n + 1) (f x)

-- - [ ] **l** Does the identity law hold for this value? That is: is
-- @fmap id x@ equal to @x@? Write it for any Functor whose values can be
-- compared. Then run it on a `Counted` value and see what the instance does
-- wrong.
identityLawHolds :: (Functor f, Eq (f a)) => f a -> Bool
-- SOLUTION-BEGIN
identityLawHolds x = fmap id x == x
-- SOLUTION-END

-- MENTOR: Must-cover: one idea, many containers. Ask the learner to say, in their own words and for each of a-g, what `fmap` changed and what it left alone. They should get to "changes the values inside, keeps the shape" from the examples; do not state it.
-- MENTOR: Exercise f: `fmap` on a function is surprising. Ask the learner to work out the type of `fmap` at `f = (->) Int` and to say what the result does to the input. Ask what type `fmap (+ 5) (* 2)` has, and what `f` is.
-- MENTOR: Exercises d, e, i: ask why `fmap` changes only the Right, only the second component, only Success. The kind of `Functor`'s argument (Set 7 C) is `Type -> Type`, so there is exactly one type parameter left over to map; ask which one it is for `Either String`, `(,) String` and `Result e`.
-- MENTOR: Exercise l: laws as expectations again (Set 6 C). The compiler accepted `Counted`. Ask the learner to say which law it breaks, whether `identityLawHolds` can prove an instance lawful (a single value cannot), and how they would become more sure.
-- MENTOR: Do not introduce `<*>`, `pure`, `traverse` or `mapM` here. If the learner asks how to apply a two-argument function inside a `Maybe`, note the question and say it is next set's topic.

main :: IO ()
main =
  runChecks "Set 7 / D_Functor"
    [ check "a" (Just 3) (nameLength (Just "Ada"))
    , check "a (nothing)" Nothing (nameLength Nothing)
    , check "b" (Just 20) (lookupDoubled "ada" [("ada", 10), ("bo", 5)])
    , check "b (missing)" Nothing (lookupDoubled "cy" [("ada", 10)])
    , check "c" [2, 4, 6] (doubleAll [1, 2, 3])
    , check "c (empty)" [] (doubleAll [])
    , check "d" (Right "42") (renderAmount (Right 42))
    , check "d (left)" (Left "bad") (renderAmount (Left "bad"))
    , check "e" ("ada", 11) (bumpSecond ("ada", 10))
    , check "f" 25 (doubleThenFee 10)
    , check "f (order)" 5 (doubleThenFee 0)
    , check "g" [Just 6, Nothing, Just 15] (addFeeToAll [Just 1, Nothing, Just 10])
    , check "g (empty)" [] (addFeeToAll [])
    , check "h" (Pair 2 3) (fmap (+ 1) (Pair 1 2))
    , check "h (type change)" (Pair "1" "2") (fmap show (Pair (1 :: Int) 2))
    , check "i" (Success 2) (fmap (+ 1) (Success 1 :: Result String Int))
    , check "i (failure)" (Failure "x") (fmap (+ 1) (Failure "x" :: Result String Int))
    , check "i (type change)" (Success "7") (fmap show (Success 7 :: Result String Int))
    , check "j" (Node (Node Leaf 10 Leaf) 20 Leaf) (fmap (* 10) (Node (Node Leaf 1 Leaf) 2 Leaf))
    , check "j (empty)" Leaf (fmap (+ 1) (Leaf :: Tree Int))
    , check "j (type change)" (Node Leaf "1" Leaf) (fmap show (Node Leaf (1 :: Int) Leaf))
    , check "k" (Order 7 3) (fmap length (Order 7 "abc"))
    , check "k (id kept)" (Order 0 10) (fmap (* 2) (Order 0 5))
    , check "l" True (identityLawHolds (Just 3))
    , check "l (list)" True (identityLawHolds [1, 2, 3])
    , check "l (nothing)" True (identityLawHolds (Nothing :: Maybe Int))
    , check "l (counted)" False (identityLawHolds (Counted 0 'x'))
    ]

-- $> main
