-- | Set 4, Module C: Writing instances, and deriving them
--
-- An /instance/ gives a type its implementation of a class's methods:
--
-- > instance Show Side where
-- >   show Debit = "DR"
-- >   show Credit = "CR"
--
-- For some standard classes (@Eq@, @Ord@, @Show@ among them) GHC can write
-- the instance for you from the shape of the data type. You ask with a
-- @deriving@ clause:
--
-- > data Status = Pending | Settled
-- >   deriving (Eq, Show)
--
-- Derived @Eq@ and @Show@ follow the constructors and fields. Derived @Ord@
-- orders constructors by their position in the declaration, earlier
-- smaller, then compares fields left to right. @compare@ gives an
-- @Ordering@: one of @LT@, @EQ@, @GT@.
--
-- In some exercises your copy contains placeholder instances using
-- @todo@. Replace them. Use @:info@ on a class to see which methods an
-- instance must define.
module Set04.C_InstancesDeriving where

import Data.List (sort)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

data Side = Debit | Credit

-- Written by hand: one equation per constructor.
instance Show Side where
  show Debit = "DR"
  show Credit = "CR"

-- Written by hand: equal only when the constructors match.
instance Eq Side where
  Debit == Debit = True
  Credit == Credit = True
  _ == _ = False

-- ---------------------------------------------------------------------
-- Exercises: by hand and by deriving
-- ---------------------------------------------------------------------

-- Currency already has Eq, derived. Show is up to you.
data Currency = USD | EUR | GBP
  deriving (Eq)

-- - [ ] **a** Write @Show Currency@ by hand, with the lower-case codes
-- "usd", "eur", "gbp". Then see what @show [USD, EUR]@ gives.
-- SOLUTION-BEGIN stub: instance Show Currency where show = todo
instance Show Currency where
  show USD = "usd"
  show EUR = "eur"
  show GBP = "gbp"
-- SOLUTION-END

-- - [ ] **b** Make @Status@ comparable with @==@ and printable with @show@,
-- by deriving. Delete the placeholder instances.
-- SOLUTION-BEGIN stub: data Status = Pending | Settled | Failed\ninstance Eq Status where (==) = todo\ninstance Show Status where show = todo
data Status = Pending | Settled | Failed
  deriving (Eq, Show)
-- SOLUTION-END

-- - [ ] **c** Make @Priority@ comparable, orderable and printable by
-- deriving. Declaration order is smallest to largest.
-- SOLUTION-BEGIN stub: data Priority = Low | Medium | High\ninstance Eq Priority where (==) = todo\ninstance Show Priority where show = todo\ninstance Ord Priority where compare = todo
data Priority = Low | Medium | High
  deriving (Eq, Ord, Show)
-- SOLUTION-END

data Severity = Sev1 | Sev2 | Sev3
  deriving (Eq, Ord, Show)

-- - [ ] **d** Predict, without running it: first @compare Sev1 Sev3@, then
-- @maximum [Sev1, Sev2, Sev3]@. Then check in GHCi.
severityPrediction :: (Ordering, Severity)
-- SOLUTION-BEGIN
severityPrediction = (LT, Sev3)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: when the derived instance is not what you want
-- ---------------------------------------------------------------------

data Tier = Gold | Silver | Bronze
  deriving (Eq, Show)

rank :: Tier -> Int
rank Bronze = 0
rank Silver = 1
rank Gold = 2

-- - [ ] **e** We want Gold to be the LARGEST tier, then Silver, then
-- Bronze. Declaration order says the opposite, so deriving is no good.
-- Write @Ord Tier@ by hand with `compare`. @rank@ may help.
-- SOLUTION-BEGIN stub: instance Ord Tier where compare = todo
instance Ord Tier where
  compare a b = compare (rank a) (rank b)
-- SOLUTION-END

data Money = Money Currency Int -- currency and cents

-- - [ ] **f** Write @Eq Money@ by hand: same currency and same number of
-- cents.
-- SOLUTION-BEGIN stub: instance Eq Money where (==) = todo
instance Eq Money where
  Money c1 n1 == Money c2 n2 = c1 == c2 && n1 == n2
-- SOLUTION-END

-- - [ ] **g** Write @Show Money@ by hand: whole units, a dot, two digits of
-- cents, a space, then the currency. @Money USD 1250@ shows as
-- @12.50 usd@ and @Money EUR 5@ as @0.05 eur@. Negative cents have
-- one leading minus: -5 becomes -0.05 usd. Support all Ints, including
-- minBound: convert to Integer BEFORE taking abs. It uses your Show Currency.
-- This is a formatting exercise, not a production financial model.
-- SOLUTION-BEGIN stub: instance Show Money where show = todo
instance Show Money where
  show (Money currency cents) =
    sign ++ show (magnitude `div` 100) ++ "." ++ pad (magnitude `mod` 100) ++ " " ++ show currency
    where
      magnitude = abs (toInteger cents)
      sign = if cents < 0 then "-" else ""
      pad n = if n < 10 then "0" ++ show n else show n
-- SOLUTION-END

data Invoice = Invoice Int Status
  deriving (Show)

-- - [ ] **h** Predict the text that `show` gives for each of these, in
-- order: @Invoice 7 Settled@, @Invoice (-7) Pending@,
-- @Just (Invoice 1 Failed)@. They use the derived instance for Invoice and
-- your Status from b. Then check in GHCi.
derivedShows :: [String]
-- SOLUTION-BEGIN
derivedShows =
  [ "Invoice 7 Settled"
  , "Invoice (-7) Pending"
  , "Just (Invoice 1 Failed)"
  ]
-- SOLUTION-END

-- - [ ] **i** Two invoices are the same invoice when their numbers are
-- equal, whatever their status. Write @Eq Invoice@ by hand.
-- SOLUTION-BEGIN stub: instance Eq Invoice where (==) = todo
instance Eq Invoice where
  Invoice a _ == Invoice b _ = a == b
-- SOLUTION-END

-- - [ ] **j** How many times does the value occur in the list? Use `filter`
-- and a section. Then run it on invoices (see the tests) and say why the
-- answer depends on i.
countMatching :: Eq a => a -> [a] -> Int
-- SOLUTION-BEGIN
countMatching x xs = length (filter (== x) xs)
-- SOLUTION-END

-- - [ ] **k** Order invoices by number, to agree with your @Eq Invoice@.
-- SOLUTION-BEGIN stub: instance Ord Invoice where compare = todo
instance Ord Invoice where
  compare (Invoice a _) (Invoice b _) = compare a b
-- SOLUTION-END

-- - [ ] **l** Would each of these compile? In order, with the types above
-- as they are: (1) @data Handler = Handler (Int -> Int) deriving Eq@,
-- (2) @data Price = Price Currency Int deriving (Eq, Ord)@,
-- (3) @data Pair = Pair Currency Status deriving (Eq, Show)@. Type each in
-- a scratch file and read the errors.
wouldCompile :: [Bool]
-- SOLUTION-BEGIN
wouldCompile = [False, False, True]
-- SOLUTION-END

-- MENTOR: Deriving vs hand-written: ask for each of a, b, c, e, f, i when deriving would give the same result, a different result, or would be wrong. The learner should end up able to say when hand-writing is justified.
-- MENTOR: Exercises d and e: derived Ord follows declaration order. Ask what would change if the constructors of Tier were reordered, and what that means for refactoring a data type that derives Ord.
-- MENTOR: Exercises i and k: ask whether two invoices can be `==` and still differ, and what `compare` must say about them. Ask what could go wrong in code that assumes Eq and Ord agree. Do not name laws; let them find the expectation.
-- MENTOR: Exercises a and g: `show` written for humans versus `show` derived for programmers. Ask which they would print in a customer email and which in a log, and why a hand-written Show could surprise someone reading debug output.
-- MENTOR: Exercise l: have the learner read each error fully. Ask what an instance declaration is promising and what a derived one needs from the fields.
-- MENTOR: Exercise g: expect a bug on single-digit cents. Ask them to name an input that would expose it and add it to a scratch test before running the checks.

main :: IO ()
main =
  runChecks "Set 4 / C_InstancesDeriving"
    [ check "a" "usd" (show USD)
    , check "a (all)" ["usd", "eur", "gbp"] (map show [USD, EUR, GBP])
    , check "a (list)" "[usd,eur]" (show [USD, EUR])
    , check "b" True (Pending == Pending)
    , check "b (differ)" False (Pending == Failed)
    , check "b (show)" "Settled" (show Settled)
    , check "c" LT (compare Low High)
    , check "c (middle)" GT (compare Medium Low)
    , check "c (max)" High (maximum [Medium, High, Low])
    , check "c (eq)" True (Medium == Medium)
    , check "c (show)" "Medium" (show Medium)
    , check "d" (LT, Sev3) severityPrediction
    , check "e" GT (compare Gold Bronze)
    , check "e (reverse)" LT (compare Bronze Gold)
    , check "e (equal)" EQ (compare Silver Silver)
    , check "e (max)" Gold (maximum [Silver, Gold, Bronze])
    , check "e (sort)" [Bronze, Silver, Gold] (sort [Gold, Bronze, Silver])
    , check "f" True (Money USD 5 == Money USD 5)
    , check "f (currency)" False (Money USD 5 == Money EUR 5)
    , check "f (cents)" False (Money USD 5 == Money USD 6)
    , check "g" "12.50 usd" (show (Money USD 1250))
    , check "g (small)" "0.05 eur" (show (Money EUR 5))
    , check "g (negative)" "-0.05 usd" (show (Money USD (-5)))
    , check "g (negative units)" "-1.05 usd" (show (Money USD (-105)))
    , check "g (zero)" "0.00 usd" (show (Money USD 0))
    , check "g (minBound)" (let (q, r) = abs (toInteger (minBound :: Int)) `quotRem` 100 in "-" ++ show q ++ "." ++ (if r < 10 then "0" else "") ++ show r ++ " usd") (show (Money USD minBound))
    , check "g (round)" "1.00 gbp" (show (Money GBP 100))
    , check "h" ["Invoice 7 Settled", "Invoice (-7) Pending", "Just (Invoice 1 Failed)"] derivedShows
    , check "i" True (Invoice 1 Pending == Invoice 1 Settled)
    , check "i (differ)" False (Invoice 1 Pending == Invoice 2 Pending)
    , check "j" 2 (countMatching USD [USD, EUR, USD])
    , check "j (none)" 0 (countMatching GBP [USD, EUR])
    , check "j (invoices)" 2 (countMatching (Invoice 1 Pending) [Invoice 1 Settled, Invoice 2 Pending, Invoice 1 Failed])
    , check "k" LT (compare (Invoice 1 Settled) (Invoice 2 Pending))
    , check "k (same number)" EQ (compare (Invoice 3 Pending) (Invoice 3 Failed))
    , check "k (max)" (Invoice 9 Failed) (maximum [Invoice 2 Pending, Invoice 9 Failed, Invoice 4 Settled])
    , check "l" [False, False, True] wouldCompile
    ]

-- $> main
