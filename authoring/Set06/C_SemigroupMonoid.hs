-- | Set 6, Module C: Semigroup and Monoid
--
-- A /Semigroup/ is a type with a way to combine two values into one:
--
-- > (<>) :: a -> a -> a
--
-- For lists and Strings, @<>@ is @++@. A /Monoid/ is a Semigroup that also
-- has an empty value, @mempty@, which changes nothing when combined:
--
-- > mempty :: a
-- > mconcat :: Monoid a => [a] -> a    -- combine a whole list
--
-- Instances are expected to obey laws. GHC does NOT check them:
--
-- > (x <> y) <> z == x <> (y <> z)     -- associativity
-- > mempty <> x == x                   -- left identity
-- > x <> mempty == x                   -- right identity
--
-- A type can have several sensible ways to combine, so base provides
-- wrappers: @Sum@ adds, @Product@ multiplies, @Any@ is "or", @All@ is "and".
-- Unwrap with @getSum@, @getAny@ and so on.
module Set06.C_SemigroupMonoid where

import Data.List (sortBy)
import Data.Monoid (All (..), Any (..), Sum (..))
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Before you start: newtype versus type synonyms
-- ---------------------------------------------------------------------

-- A synonym is interchangeable with the original type.
type Label = String

-- These wrappers instead create distinct types, even with the same field.
newtype CustomerId = CustomerId Int deriving (Eq, Show)
newtype TicketId = TicketId Int deriving (Eq, Show)

-- Construct with TicketId 7; unwrap by matching on the constructor.
ticketNumber :: TicketId -> Int
ticketNumber (TicketId n) = n

-- Try ticketNumber (CustomerId 7) in GHCi and explain the rejection.
-- In a practice file, define an unwrapper for CustomerId. Explain why
-- replacing both newtypes with type synonyms would lose this protection.
-- To require smart constructors, hide raw constructors at a module boundary.
-- The Money wrapper below uses the same wrapping and unwrapping pattern.
-- MENTOR: Before the instance tasks, check the identifier mismatch and the CustomerId unwrapper. Ask why Label and String are interchangeable but CustomerId and TicketId are not. Assess this manually, separately from main.

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | An amount of money in cents.
newtype Money = Money Int deriving (Show, Eq)

-- Combining two amounts adds them. The identity is zero.
instance Semigroup Money where
  Money a <> Money b = Money (a + b)

instance Monoid Money where
  mempty = Money 0

-- | Total a list of amounts. The empty list totals to @mempty@.
totalMoney :: [Money] -> Money
totalMoney ms = mconcat ms

-- ---------------------------------------------------------------------
-- Exercises: using instances that already exist
-- ---------------------------------------------------------------------

-- - [ ] **a** Build @"Hello, <name>!"@ using only `<>` (no `++`).
greet :: String -> String
-- SOLUTION-BEGIN
greet name = "Hello, " <> name <> "!"
-- SOLUTION-END

-- - [ ] **b** Join all the Strings together with `mconcat`. What does it
-- give for an empty list, and why?
joinAll :: [String] -> String
-- SOLUTION-BEGIN
joinAll xs = mconcat xs
-- SOLUTION-END

-- - [ ] **c** Combine two optional notes. Use `<>` directly on the `Maybe`s.
-- A missing note is simply skipped; if both are missing, the result is
-- missing.
mergeNotes :: Maybe String -> Maybe String -> Maybe String
-- SOLUTION-BEGIN
mergeNotes a b = a <> b
-- SOLUTION-END

data Order = Order {customer :: String, amount :: Int} deriving (Show, Eq)

-- - [ ] **d** Order two orders for a report: by customer name from A to Z,
-- and for the same customer, LARGER amounts first. `Ordering` is a Monoid:
-- combining two orderings keeps the first unless it is `EQ`. Use `compare`
-- and `<>`.
compareOrders :: Order -> Order -> Ordering
-- SOLUTION-BEGIN
compareOrders a b = compare (customer a) (customer b) <> compare (amount b) (amount a)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: choosing a Monoid, and writing your own
-- ---------------------------------------------------------------------

-- | The highest balance seen so far.
newtype HighWater = HighWater Int deriving (Show, Eq)

-- - [ ] **e** Write both instances for `HighWater`. Combining two keeps the
-- larger. Then choose `mempty` so that the identity laws hold for EVERY
-- `HighWater`, including negative balances. Look for a value on `Int`.
-- SOLUTION-BEGIN stub: instance Semigroup HighWater where (<>) = todo\ninstance Monoid HighWater where mempty = todo
instance Semigroup HighWater where
  HighWater a <> HighWater b = HighWater (max a b)

instance Monoid HighWater where
  mempty = HighWater minBound
-- SOLUTION-END

-- - [ ] **f** Is any balance below zero? Map each number to an `Any`,
-- combine with `mconcat`, and unwrap with `getAny`. What is the answer for
-- an empty list?
anyOverdrawn :: [Int] -> Bool
-- SOLUTION-BEGIN
anyOverdrawn xs = getAny (mconcat (map (\x -> Any (x < 0)) xs))
-- SOLUTION-END

-- - [ ] **g** Is every number above zero? Same idea with `All`. What is the
-- answer for an empty list? Does that match your answer to f?
allPositive :: [Int] -> Bool
-- SOLUTION-BEGIN
allPositive xs = getAll (mconcat (map (\x -> All (x > 0)) xs))
-- SOLUTION-END

-- - [ ] **h** The total AND the count of a list, in one pass of `mconcat`.
-- Map each number @x@ to the pair @(Sum x, Sum 1)@. Pairs of Monoids are
-- Monoids, combined component by component.
sumAndCount :: [Int] -> (Sum Int, Sum Int)
-- SOLUTION-BEGIN
sumAndCount xs = mconcat (map (\x -> (Sum x, Sum 1)) xs)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: laws
-- ---------------------------------------------------------------------

-- | Someone wrote this instance. It compiles.
newtype Diff = Diff Int deriving (Show, Eq)

instance Semigroup Diff where
  Diff a <> Diff b = Diff (a - b)

-- - [ ] **i** The instance above breaks a law. Choose three `Diff` values
-- @(x, y, z)@ for which @(x <> y) <> z@ and @x <> (y <> z)@ differ.
assocCounterexample :: (Diff, Diff, Diff)
-- SOLUTION-BEGIN
assocCounterexample = (Diff 1, Diff 2, Diff 3)
-- SOLUTION-END

-- | A running total and how many numbers went into it.
data Tally = Tally Int Int deriving (Show, Eq)

-- | A tally of exactly one number.
single :: Int -> Tally
single x = Tally x 1

-- - [ ] **j** Write both instances for `Tally`. Combining adds the totals
-- and adds the counts. Then check the three laws on a few values by hand.
-- SOLUTION-BEGIN stub: instance Semigroup Tally where (<>) = todo\ninstance Monoid Tally where mempty = todo
instance Semigroup Tally where
  Tally a b <> Tally c d = Tally (a + c) (b + d)

instance Monoid Tally where
  mempty = Tally 0 0
-- SOLUTION-END

-- - [ ] **k** The mean of a list, or `Nothing` for an empty list. Build a
-- `Tally` for the whole list with `single` and `mconcat`, then divide.
-- Why can't you combine two means directly?
meanOf :: [Int] -> Maybe Double
-- SOLUTION-BEGIN
meanOf xs = case mconcat (map single xs) of
  Tally _ 0 -> Nothing
  Tally t n -> Just (fromIntegral t / fromIntegral n)
-- SOLUTION-END

-- MENTOR: Must-cover: laws as expectations. GHC accepts the `Diff` instance and `mempty = HighWater 0`. Ask "who checks the laws, and how could we become more sure?" The learner should check identity for a negative HighWater by hand (exercise e) and say why `HighWater 0` would be wrong.
-- MENTOR: Ask why `Int` has no Semigroup instance of its own (sum? product? max?) and what the Sum/Product wrappers are for. Let them state it; do not hand them the answer.
-- MENTOR: Exercises f/g: ask what the empty list gives for each and why that follows from `mempty` of `Any` and `All`. Which value is the identity of "or", and of "and"?
-- MENTOR: Exercise k: ask what is wrong with averaging two averages (give them [1,2,6] split as [1,2] and [6]). The learner should see that the mean is not a Monoid but the (total, count) pair is.
-- MENTOR: Exercise d: ask what `EQ` means in the first comparison and how that makes the second one matter. Ask how to flip to "smaller amount first" and what changes.

main :: IO ()
main =
  runChecks "Set 6 / C_SemigroupMonoid"
    [ check "a" "Hello, Ada!" (greet "Ada")
    , check "a (empty)" "Hello, !" (greet "")
    , check "b" "abc" (joinAll ["a", "b", "c"])
    , check "b (empty)" "" (joinAll [])
    , check "c" (Just "ab") (mergeNotes (Just "a") (Just "b"))
    , check "c (first missing)" (Just "b") (mergeNotes Nothing (Just "b"))
    , check "c (second missing)" (Just "a") (mergeNotes (Just "a") Nothing)
    , check "c (both missing)" Nothing (mergeNotes Nothing Nothing)
    , check "d" LT (compareOrders (Order "ada" 1) (Order "bo" 1))
    , check "d (customer first)" LT (compareOrders (Order "ada" 1) (Order "bo" 99))
    , check "d (larger first)" GT (compareOrders (Order "ada" 5) (Order "ada" 9))
    , check "d (equal)" EQ (compareOrders (Order "ada" 5) (Order "ada" 5))
    , check "d (sorted)" [Order "ada" 30, Order "ada" 10, Order "bo" 5] (sortBy compareOrders [Order "bo" 5, Order "ada" 10, Order "ada" 30])
    , check "e" (HighWater 7) (HighWater 3 <> HighWater 7)
    , check "e (other way)" (HighWater 7) (HighWater 7 <> HighWater 3)
    , check "e (mconcat)" (HighWater 9) (mconcat [HighWater 3, HighWater 9, HighWater 4])
    , check "e (left identity)" (HighWater 5) (mempty <> HighWater 5)
    , check "e (right identity, negative)" (HighWater (-5)) (HighWater (-5) <> mempty)
    , check "e (empty)" (HighWater minBound) (mconcat [])
    , check "f" True (anyOverdrawn [5, -1, 3])
    , check "f (none)" False (anyOverdrawn [5, 0])
    , check "f (empty)" False (anyOverdrawn [])
    , check "g" True (allPositive [1, 2])
    , check "g (zero)" False (allPositive [1, 0])
    , check "g (empty)" True (allPositive [])
    , check "h" (Sum 15, Sum 3) (sumAndCount [4, 5, 6])
    , check "h (empty)" (Sum 0, Sum 0) (sumAndCount [])
    , checkWith "i" (\(x, y, z) -> (x <> y) <> z /= x <> (y <> z)) assocCounterexample
    , check "j" (Tally 6 2) (Tally 1 1 <> Tally 5 1)
    , check "j (mempty)" (Tally 0 0) mempty
    , check "j (identity)" (Tally 4 1) (mempty <> single 4 <> mempty)
    , check "j (mconcat)" (Tally 10 2) (mconcat [single 4, single 6])
    , check "k" (Just 5) (meanOf [2, 4, 9])
    , check "k (empty)" Nothing (meanOf [])
    , check "k (single)" (Just 7) (meanOf [7])
    , check "k (not average of averages)" (Just 3) (meanOf [1, 2, 6])
    ]

-- $> main
