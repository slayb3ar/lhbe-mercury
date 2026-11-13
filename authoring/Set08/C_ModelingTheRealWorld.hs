-- | Set 8, Module C: Modeling the real world
--
-- A type is a claim about what can exist in your program. A /good/ type has
-- exactly as many values as there are legal situations in the domain; a
-- /bad/ type has many more, and your code must defend against the extras
-- forever.
--
-- Two shapes do most of the work:
--
-- * A /record/ (product): every field is always present. Several optional
--   fields multiply the number of states.
-- * A /sum type/: exactly one of several cases, each carrying only the data
--   that case needs.
--
-- Type synonyms (@type Reason = String@) cost nothing and document what a
-- value means, but do not stop you mixing them up.
--
-- In this module you first find illegal states in a sloppy design, then
-- use a better one, then design types yourself. For the design exercises
-- the tests cannot see your constructors, so they test behaviour through
-- functions with fixed signatures. Your type is free: pick the one that
-- cannot represent nonsense.
module Set08.C_ModelingTheRealWorld where

import Data.Char (isDigit)
import Data.Either (fromRight)
import Data.Maybe (isJust, isNothing)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- A subscription is either a free trial with some days left, or an active
-- paid plan. Sloppy design: one record for everything.
data BadSub = BadSub
  { bsIsTrial :: Bool
  , bsTrialDaysLeft :: Maybe Int
  , bsPlan :: String
  } deriving (Show, Eq)

-- Illegal values that still compile:
--   BadSub True Nothing "gold"    -- a trial with no days left recorded
--   BadSub False (Just 3) "basic" -- paid, yet has trial days
--   BadSub False Nothing "bsaic"  -- a typo in the plan name
-- Every function over BadSub has to decide what to do with those.

-- Better design: each case carries exactly the data it needs.
data Plan = Basic | Pro deriving (Show, Eq)

data Subscription = Trial Int | Active Plan deriving (Show, Eq)

-- No wildcard pattern: if we add a Plan or a case, GHC (with the warning
-- -Wincomplete-patterns switched on) can point at every function that
-- needs updating.
describeSub :: Subscription -> String
describeSub (Trial days) = show days ++ " trial days left"
describeSub (Active Basic) = "basic plan"
describeSub (Active Pro) = "pro plan"

-- ---------------------------------------------------------------------
-- The shop's orders. An order starts Pending. It becomes Paid (with a
-- payment reference), then Shipped (with a tracking number), then
-- Delivered. A Pending or Paid order can be Cancelled, with a reason.
-- ---------------------------------------------------------------------

type PaymentRef = String

type TrackingNumber = String

type Reason = String

-- The sloppy design: a status string plus optional fields.
data BadOrder = BadOrder
  { boStatus :: String -- "pending", "paid", "shipped", "delivered" or "cancelled"
  , boPayment :: Maybe PaymentRef
  , boTracking :: Maybe TrackingNumber
  , boReason :: Maybe Reason
  } deriving (Show, Eq)

-- The better design (given).
data Order
  = Pending
  | Paid PaymentRef
  | Shipped PaymentRef TrackingNumber
  | Delivered PaymentRef TrackingNumber
  | Cancelled Reason
  deriving (Show, Eq)

-- Which sloppy orders make sense? (Given. Used by the tests.)
--
-- > pending    : no other fields
-- > paid       : payment only
-- > shipped    : payment and tracking
-- > delivered  : payment and tracking
-- > cancelled  : reason only
isLegal :: BadOrder -> Bool
isLegal b = case (boStatus b, boPayment b, boTracking b, boReason b) of
  ("pending", Nothing, Nothing, Nothing) -> True
  ("paid", Just _, Nothing, Nothing) -> True
  ("shipped", Just _, Just _, Nothing) -> True
  ("delivered", Just _, Just _, Nothing) -> True
  ("cancelled", Nothing, Nothing, Just _) -> True
  _ -> False

-- ---------------------------------------------------------------------
-- Exercises: find the illegal states
-- ---------------------------------------------------------------------

-- - [ ] **a** Write a BadOrder with status "pending" that already has a
-- tracking number. `isLegal` must say False.
pendingWithTracking :: BadOrder
-- SOLUTION-BEGIN
pendingWithTracking = BadOrder "pending" Nothing (Just "T123") Nothing
-- SOLUTION-END

-- - [ ] **b** Write a BadOrder with status "shipped" and NO tracking number.
-- (Give it a payment reference, so that this is the only thing wrong.)
shippedWithoutTracking :: BadOrder
-- SOLUTION-BEGIN
shippedWithoutTracking = BadOrder "shipped" (Just "P1") Nothing Nothing
-- SOLUTION-END

-- - [ ] **c** Write a BadOrder whose fields are exactly right for a "paid"
-- order (a payment reference, nothing else) but whose status is a typo of
-- "paid". How does the better design stop this from compiling?
misspelledStatus :: BadOrder
-- SOLUTION-BEGIN
misspelledStatus = BadOrder "pad" (Just "P1") Nothing Nothing
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: using the better design
-- ---------------------------------------------------------------------

-- - [ ] **d** Describe an order for a customer, with no wildcard pattern:
-- "waiting for payment", "paid (REF)", "shipped, tracking T",
-- "delivered, tracking T", "cancelled: REASON".
describeOrder :: Order -> String
-- SOLUTION-BEGIN
describeOrder Pending = "waiting for payment"
describeOrder (Paid ref) = "paid (" ++ ref ++ ")"
describeOrder (Shipped _ t) = "shipped, tracking " ++ t
describeOrder (Delivered _ t) = "delivered, tracking " ++ t
describeOrder (Cancelled r) = "cancelled: " ++ r
-- SOLUTION-END

-- - [ ] **e** Convert a good Order to the sloppy BadOrder (for an old
-- database table, say), using the lower-case status names. Notice there is
-- no `Either` in the type: this direction cannot fail.
toBad :: Order -> BadOrder
-- SOLUTION-BEGIN
toBad Pending = BadOrder "pending" Nothing Nothing Nothing
toBad (Paid p) = BadOrder "paid" (Just p) Nothing Nothing
toBad (Shipped p t) = BadOrder "shipped" (Just p) (Just t) Nothing
toBad (Delivered p t) = BadOrder "delivered" (Just p) (Just t) Nothing
toBad (Cancelled r) = BadOrder "cancelled" Nothing Nothing (Just r)
-- SOLUTION-END

-- - [ ] **f** Convert a BadOrder (as loaded from that table) to a good
-- Order. Only the legal combinations (see `isLegal`) convert; anything else
-- is `Left "inconsistent order"`. Do not call `isLegal`.
fromBad :: BadOrder -> Either String Order
-- SOLUTION-BEGIN
fromBad b = case (boStatus b, boPayment b, boTracking b, boReason b) of
  ("pending", Nothing, Nothing, Nothing) -> Right Pending
  ("paid", Just p, Nothing, Nothing) -> Right (Paid p)
  ("shipped", Just p, Just t, Nothing) -> Right (Shipped p t)
  ("delivered", Just p, Just t, Nothing) -> Right (Delivered p t)
  ("cancelled", Nothing, Nothing, Just r) -> Right (Cancelled r)
  _ -> Left "inconsistent order"
-- SOLUTION-END

-- - [ ] **g** Record a payment. Only a Pending order can be paid; otherwise
-- `Left "order is not pending"`.
pay :: PaymentRef -> Order -> Either String Order
-- SOLUTION-BEGIN
pay ref Pending = Right (Paid ref)
pay _ _ = Left "order is not pending"
-- SOLUTION-END

-- - [ ] **h** Ship an order with a tracking number. Only a Paid order can
-- be shipped (keep its payment reference); otherwise
-- `Left "order is not paid"`.
ship :: TrackingNumber -> Order -> Either String Order
-- SOLUTION-BEGIN
ship t (Paid p) = Right (Shipped p t)
ship _ _ = Left "order is not paid"
-- SOLUTION-END

-- - [ ] **i** Cancel an order with a reason. Allowed for Pending and Paid
-- orders only; otherwise `Left "order cannot be cancelled"`. Look at what
-- the Cancelled case can and cannot remember about a paid order.
cancel :: Reason -> Order -> Either String Order
-- SOLUTION-BEGIN
cancel r Pending = Right (Cancelled r)
cancel r (Paid _) = Right (Cancelled r)
cancel _ _ = Left "order cannot be cancelled"
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: design your own types
-- ---------------------------------------------------------------------

-- - [ ] **j** Discounts. A discount is one of: a percentage off (1 to 100),
-- a fixed amount off in cents (more than 0), or free shipping. Design the
-- type `Discount` (replace the placeholder) and parse it from text:
-- "10%" and "100%" are percentages, "500c" is an amount, "freeship" is
-- free shipping. Anything else (including "0%", "101%", "0c", "10") is a
-- `Left` with any message you like. Parse digits as Integer and validate
-- before conversion; amounts must fit in Int. These financial examples
-- simplify real pricing, currency, overflow and rounding policies.
-- SOLUTION-BEGIN stub: data Discount = DesignDiscount\n\nparseDiscount :: String -> Either String Discount\nparseDiscount = todo
data Discount
  = PercentOff Int
  | AmountOff Int
  | FreeShipping
  deriving (Show, Eq)

parseDiscount :: String -> Either String Discount
parseDiscount "freeship" = Right FreeShipping
parseDiscount s = case span isDigit s of
  (ds@(_ : _), "%") -> percent (read ds)
  (ds@(_ : _), "c") -> amount (read ds)
  _ -> Left ("unrecognised discount: " ++ s)

percent :: Integer -> Either String Discount
percent n
  | n >= 1 && n <= 100 = Right (PercentOff (fromInteger n))
  | otherwise = Left "percentage must be between 1 and 100"

amount :: Integer -> Either String Discount
amount n
  | n >= 1 && n <= toInteger (maxBound :: Int) = Right (AmountOff (fromInteger n))
  | otherwise = Left "amount must be positive and fit in Int"
-- SOLUTION-END

-- - [ ] **k** Apply a discount to a price in cents. A percentage takes off
-- `price * p `div` 100` (so the discount rounds down). An amount takes off
-- that many cents, but the price never goes below 0. Free shipping does not
-- change the price. Write it without a wildcard pattern.
applyDiscount :: Discount -> Int -> Int
-- SOLUTION-BEGIN
applyDiscount (PercentOff p) price = price - price * p `div` 100
applyDiscount (AmountOff a) price = max 0 (price - a)
applyDiscount FreeShipping price = price
-- SOLUTION-END

-- - [ ] **l** Airline seats. A seat is free, or held for one named customer
-- until a given minute (an Int), or booked by one named customer. Design the
-- type `Seat` (replace the placeholder), give the free seat, and summarise a
-- seat as "free", "held by NAME until MINUTE" or "booked by NAME".
-- SOLUTION-BEGIN stub: data Seat = DesignSeat\n\nemptySeat :: Seat\nemptySeat = todo\n\nseatSummary :: Seat -> String\nseatSummary = todo
data Seat
  = Free
  | Held String Int
  | Booked String
  deriving (Show, Eq)

emptySeat :: Seat
emptySeat = Free

seatSummary :: Seat -> String
seatSummary Free = "free"
seatSummary (Held who deadline) = "held by " ++ who ++ " until " ++ show deadline
seatSummary (Booked who) = "booked by " ++ who
-- SOLUTION-END

-- - [ ] **m** Hold a seat for a customer until a minute. Only a free seat
-- can be held; otherwise `Left` with any message.
holdSeat :: String -> Int -> Seat -> Either String Seat
-- SOLUTION-BEGIN
holdSeat who deadline Free = Right (Held who deadline)
holdSeat _ _ (Held _ _) = Left "seat is already held"
holdSeat _ _ (Booked _) = Left "seat is already booked"
-- SOLUTION-END

-- - [ ] **n** Book a seat for a customer. A free seat can be booked by
-- anyone. A held seat can only be booked by the customer who holds it. A
-- booked seat cannot be booked again, even by the same customer. Failures
-- are `Left` with any message.
bookSeat :: String -> Seat -> Either String Seat
-- SOLUTION-BEGIN
bookSeat who Free = Right (Booked who)
bookSeat who (Held holder _)
  | who == holder = Right (Booked who)
  | otherwise = Left "seat is held by someone else"
bookSeat _ (Booked _) = Left "seat is already booked"
-- SOLUTION-END

-- MENTOR: Worked example and exercises a to c: ask the learner to count the values of BadSub (or BadOrder) versus the legal ones, and to explain in words why each illegal state is illegal without looking at `isLegal`. Ask what every function over the sloppy type has to do about them.
-- MENTOR: Exercises e and f: ask why `toBad` needs no Either but `fromBad` does. Ask which direction is "parsing" and how it connects to module B. Ask what a database column of type String can never promise.
-- MENTOR: Exercise i: a cancelled order forgets its payment reference. Ask what the business would need if refunds mattered and how the type should change. Do not give the design; let the learner sketch two options and compare them.
-- MENTOR: Exercises j to n accept any design that passes the tests. At PR review, ask of each learner's type: "which values of this type are nonsense?" (for example a negative percentage, or a Held seat with no customer) and "what keeps them out?". If they used Maybe fields in Seat, ask them to list all combinations.
-- MENTOR: Ask the learner to read `Order` aloud as if it were the spec and compare with reading BadOrder aloud. The point is "types as documentation": what can a new teammate learn from the type alone?
-- MENTOR: Wildcards: in exercises d and k ask what happens to the compiler's help if a new Order case or Discount case is added and the function ends with `_ ->`.

-- Test harness (functions the tests use).
allOrders :: [Order]
allOrders =
  [ Pending
  , Paid "r1"
  , Shipped "r1" "t1"
  , Delivered "r1" "t1"
  , Cancelled "oops"
  ]

parsesOk :: String -> Bool
parsesOk s = either (const False) (const True) (parseDiscount s)

priceAfter :: String -> Int -> Either String Int
priceAfter s price = fmap (\d -> applyDiscount d price) (parseDiscount s)

outcome :: Either String Seat -> Either () String
outcome = either (const (Left ())) (Right . seatSummary)

heldByAnn :: Seat
heldByAnn = fromRight emptySeat (holdSeat "ann" 10 emptySeat)

bookedByAnn :: Seat
bookedByAnn = fromRight emptySeat (bookSeat "ann" emptySeat)

main :: IO ()
main =
  runChecks "Set 8 / C_ModelingTheRealWorld"
    [ check "worked example" ["5 trial days left", "basic plan", "pro plan"] (map describeSub [Trial 5, Active Basic, Active Pro])
    , check "a" False (isLegal pendingWithTracking)
    , check "a (status)" "pending" (boStatus pendingWithTracking)
    , check "a (tracking)" True (isJust (boTracking pendingWithTracking))
    , check "b" False (isLegal shippedWithoutTracking)
    , check "b (status)" "shipped" (boStatus shippedWithoutTracking)
    , check "b (tracking)" True (isNothing (boTracking shippedWithoutTracking))
    , check "b (payment)" True (isJust (boPayment shippedWithoutTracking))
    , check "c" False (isLegal misspelledStatus)
    , check "c (status)" False (boStatus misspelledStatus `elem` ["pending", "paid", "shipped", "delivered", "cancelled"])
    , check "c (rest looks like paid)" (True, True, True) (isJust (boPayment misspelledStatus), isNothing (boTracking misspelledStatus), isNothing (boReason misspelledStatus))
    , check "d" ["waiting for payment", "paid (r1)", "shipped, tracking t1", "delivered, tracking t1", "cancelled: oops"] (map describeOrder allOrders)
    , check "e" (BadOrder "paid" (Just "r1") Nothing Nothing) (toBad (Paid "r1"))
    , check "e (shipped)" (BadOrder "shipped" (Just "r1") (Just "t1") Nothing) (toBad (Shipped "r1" "t1"))
    , check "e (cancelled)" (BadOrder "cancelled" Nothing Nothing (Just "oops")) (toBad (Cancelled "oops"))
    , check "e (always legal)" (replicate 5 True) (map (isLegal . toBad) allOrders)
    , check "f" (map Right allOrders) (map (fromBad . toBad) allOrders)
    , check "f (pending with tracking)" (Left "inconsistent order") (fromBad (BadOrder "pending" Nothing (Just "T1") Nothing))
    , check "f (shipped without tracking)" (Left "inconsistent order") (fromBad (BadOrder "shipped" (Just "P1") Nothing Nothing))
    , check "f (typo)" (Left "inconsistent order") (fromBad (BadOrder "pad" (Just "P1") Nothing Nothing))
    , check "f (cancelled with payment)" (Left "inconsistent order") (fromBad (BadOrder "cancelled" (Just "P1") Nothing (Just "x")))
    , check "g" (Right (Paid "r2")) (pay "r2" Pending)
    , check "g (already paid)" (Left "order is not pending") (pay "r2" (Paid "r1"))
    , check "g (cancelled)" (Left "order is not pending") (pay "r2" (Cancelled "x"))
    , check "h" (Right (Shipped "r1" "t9")) (ship "t9" (Paid "r1"))
    , check "h (pending)" (Left "order is not paid") (ship "t9" Pending)
    , check "h (shipped)" (Left "order is not paid") (ship "t9" (Shipped "r1" "t1"))
    , check "i" (Right (Cancelled "changed mind")) (cancel "changed mind" Pending)
    , check "i (paid)" (Right (Cancelled "changed mind")) (cancel "changed mind" (Paid "r1"))
    , check "i (shipped)" (Left "order cannot be cancelled") (cancel "late" (Shipped "r1" "t1"))
    , check "i (delivered)" (Left "order cannot be cancelled") (cancel "late" (Delivered "r1" "t1"))
    , check "i (already cancelled)" (Left "order cannot be cancelled") (cancel "again" (Cancelled "x"))
    , check "j" (True, True, True) (parsesOk "10%", parsesOk "500c", parsesOk "freeship")
    , check "j (100%)" True (parsesOk "100%")
    , check "j (bad numbers)" [False, False, False] (map parsesOk ["0%", "101%", "0c"])
    , check "j (bad shape)" [False, False, False, False, False] (map parsesOk ["", "%", "10", "10x", "abc"])
    , check "k" (Right 1800) (priceAfter "10%" 2000)
    , check "k (amount)" (Right 1500) (priceAfter "500c" 2000)
    , check "k (amount too big)" (Right 0) (priceAfter "5000c" 2000)
    , check "k (free shipping)" (Right 2000) (priceAfter "freeship" 2000)
    , check "k (100%)" (Right 0) (priceAfter "100%" 2000)
    , check "k (rounds down)" (Right 1340) (priceAfter "33%" 1999)
    , check "k (tiny)" (Right 3) (priceAfter "50%" 5)
    , check "l" "free" (seatSummary emptySeat)
    , check "m" (Right "held by ann until 10") (outcome (holdSeat "ann" 10 emptySeat))
    , check "j (oversized percentage)" True (either (const True) (const False) (parseDiscount (show (2 * (toInteger (maxBound :: Int) + 1) + 10) ++ "%")))
    , check "j (oversized amount)" True (either (const True) (const False) (parseDiscount (show (toInteger (maxBound :: Int) + 1) ++ "c")))
    , check "j (huge percentage)" True (either (const True) (const False) (parseDiscount (replicate 100 '9' ++ "%")))
    , check "m (already held)" (Left ()) (outcome (holdSeat "bob" 20 heldByAnn))
    , check "m (already booked)" (Left ()) (outcome (holdSeat "bob" 20 bookedByAnn))
    , check "n" (Right "booked by ann") (outcome (bookSeat "ann" emptySeat))
    , check "n (holder books)" (Right "booked by ann") (outcome (bookSeat "ann" heldByAnn))
    , check "n (someone else)" (Left ()) (outcome (bookSeat "bob" heldByAnn))
    , check "n (already booked)" (Left ()) (outcome (bookSeat "bob" bookedByAnn))
    , check "n (same customer again)" (Left ()) (outcome (bookSeat "ann" bookedByAnn))
    ]

-- $> main
