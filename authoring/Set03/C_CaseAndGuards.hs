-- | Set 3, Module C: case, guards and where
--
-- Three ways to choose between results.
--
-- /Guards/ test Boolean conditions, top to bottom; the first one that is
-- True wins. @otherwise@ is just another name for True, for the last case.
--
-- > size :: Int -> String
-- > size n
-- >   | n >= 100 = "big"
-- >   | n >= 10  = "medium"
-- >   | otherwise = "small"
--
-- A @case@ expression takes a value apart by its shape, like the equations
-- in the last two modules, but anywhere inside an expression:
--
-- > describe :: Maybe Int -> String
-- > describe m = case m of
-- >   Nothing -> "none"
-- >   Just n  -> "found " ++ show n
--
-- The alternatives line up in a column, and GHC tries them top to bottom.
-- A guard can also follow a pattern: @Just n | n > 0 -> ...@.
--
-- @where@ goes after an equation and names a helper value, which can use
-- the function's arguments:
--
-- > total price qty = subtotal * 2
-- >   where subtotal = price * qty
module Set03.C_CaseAndGuards where

import Lhbe.Check

data Customer = Regular | Premium | Staff
  deriving (Show, Eq)

data Destination = Domestic | International
  deriving (Show, Eq)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Shipping cost in cents, by parcel weight in grams.
shippingCost :: Int -> Int
shippingCost grams
  | grams <= 500 = 300
  | grams <= 2000 = 600
  | otherwise = 1200

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Describe a temperature in degrees: below 0 "freezing", below
-- 15 "cold", below 25 "mild", otherwise "hot". Use guards.
describeTemp :: Int -> String
-- SOLUTION-BEGIN
describeTemp t
  | t < 0 = "freezing"
  | t < 15 = "cold"
  | t < 25 = "mild"
  | otherwise = "hot"
-- SOLUTION-END

-- - [ ] **b** The discount percentage for a quantity: 20 for 100 or more,
-- 10 for 10 or more, otherwise 0.
discountPercent :: Int -> Int
-- SOLUTION-BEGIN
discountPercent qty
  | qty >= 100 = 20
  | qty >= 10 = 10
  | otherwise = 0
-- SOLUTION-END

-- - [ ] **c** A ticket price by age: free under 5; 8 for ages 5 to 17 and
-- for 65 and over; otherwise 15. A guard can combine tests with `&&` and
-- `||`.
ticketPrice :: Int -> Int
-- SOLUTION-BEGIN
ticketPrice age
  | age < 5 = 0
  | age <= 17 || age >= 65 = 8
  | otherwise = 15
-- SOLUTION-END

-- - [ ] **d** Use `case`: "none" for Nothing, "found 7" for @Just 7@.
describeResult :: Maybe Int -> String
-- SOLUTION-BEGIN
describeResult m = case m of
  Nothing -> "none"
  Just n -> "found " ++ show n
-- SOLUTION-END

-- - [ ] **e** The discount for a kind of customer: Regular 0, Premium 10,
-- Staff 25. Use `case` on the customer.
discountFor :: Customer -> Int
-- SOLUTION-BEGIN
discountFor customer = case customer of
  Regular -> 0
  Premium -> 10
  Staff -> 25
-- SOLUTION-END

-- - [ ] **f** Free shipping? Premium and Staff customers always get it.
-- A Regular customer gets it for an order total of 5000 or more. Use `case`
-- on the pair @(customer, total)@.
freeShipping :: Customer -> Int -> Bool
-- SOLUTION-BEGIN
freeShipping customer total = case (customer, total) of
  (Premium, _) -> True
  (Staff, _) -> True
  (Regular, t) -> t >= 5000
-- SOLUTION-END

-- - [ ] **g** Describe the stock level: Nothing is "unknown"; a number of
-- 0 or less is "out of stock"; below 5 is "low"; otherwise "ok". Put
-- guards inside a `case` alternative.
describeStock :: Maybe Int -> String
-- SOLUTION-BEGIN
describeStock stock = case stock of
  Nothing -> "unknown"
  Just n
    | n <= 0 -> "out of stock"
    | n < 5 -> "low"
    | otherwise -> "ok"
-- SOLUTION-END

-- - [ ] **h** The total for an order: unit price times quantity, minus the
-- discount for that quantity (use `discountPercent`, as a percentage of the
-- subtotal, with whole-number division). Name the subtotal with `where`.
invoiceTotal :: Int -> Int -> Int
-- SOLUTION-BEGIN
invoiceTotal price qty = subtotal - discount
  where
    subtotal = price * qty
    discount = subtotal * discountPercent qty `div` 100
-- SOLUTION-END

-- - [ ] **i** The delivery fee: `shippingCost` of the weight plus 10 per
-- kilometre, but never more than 2000. Name the uncapped total with
-- `where`, and use it in the guards and in the result.
deliveryFee :: Int -> Int -> Int
-- SOLUTION-BEGIN
deliveryFee grams km
  | total > 2000 = 2000
  | otherwise = total
  where
    total = shippingCost grams + km * 10
-- SOLUTION-END

-- - [ ] **j** The guards are in the wrong order. Fix them: 100 or more is
-- "large", 10 or more is "medium", otherwise "small".
sizeLabel :: Int -> String
-- SOLUTION-BEGIN stub: sizeLabel n\n  | n >= 10 = "medium"\n  | n >= 100 = "large"\n  | otherwise = "small"
sizeLabel n
  | n >= 100 = "large"
  | n >= 10 = "medium"
  | otherwise = "small"
-- SOLUTION-END

-- - [ ] **k** Turn a status word into a code: "ok" is 200, "created" is
-- 201, "missing" is 404, and anything else is 500. Use `case` on the
-- String.
statusCode :: String -> Int
-- SOLUTION-BEGIN
statusCode word = case word of
  "ok" -> 200
  "created" -> 201
  "missing" -> 404
  _ -> 500
-- SOLUTION-END

-- - [ ] **l** Stretch: the delivery cost is the `shippingCost` of the
-- weight plus a surcharge: 0 for Domestic, 500 for International. Name the
-- base cost and the surcharge in a `where`, and use `case` for the
-- surcharge.
deliveryCost :: Destination -> Int -> Int
-- SOLUTION-BEGIN
deliveryCost dest grams = base + surcharge
  where
    base = shippingCost grams
    surcharge = case dest of
      Domestic -> 0
      International -> 500
-- SOLUTION-END

-- MENTOR: Must-cover: when to use each. Ask the learner to rewrite exercise d with guards and exercise a with `case`, then say which reads better and why. Guards test Bool conditions; `case` takes values apart by shape.
-- MENTOR: Must-cover: ordering matters. Exercise j: ask "which equation does 150 reach first?" before they change anything. Then ask them to explain it as if to a new colleague.
-- MENTOR: Ask the learner to delete `otherwise` from the worked example and call it with 5000. Ask what they see and what they could do so GHC warns them earlier (`:set -Wall`).
-- MENTOR: Exercise h and i: ask what names are visible inside a `where`, and where. Ask "why can `where` see the arguments?" and what they would have to write without it.
-- MENTOR: Exercise f: ask what the type of the scrutinee `(customer, total)` is. Ask what happens if the Regular alternative comes first with a plain name.
-- MENTOR: Exercise a: if the learner writes a chain of if/else, praise it as correct and ask "can we make this code any better?" without naming guards.

main :: IO ()
main =
  runChecks "Set 3 / C_CaseAndGuards"
    [ check "a" "freezing" (describeTemp (-1))
    , check "a (zero)" "cold" (describeTemp 0)
    , check "a (14)" "cold" (describeTemp 14)
    , check "a (15)" "mild" (describeTemp 15)
    , check "a (24)" "mild" (describeTemp 24)
    , check "a (25)" "hot" (describeTemp 25)
    , check "b" 0 (discountPercent 9)
    , check "b (10)" 10 (discountPercent 10)
    , check "b (99)" 10 (discountPercent 99)
    , check "b (100)" 20 (discountPercent 100)
    , check "c" 0 (ticketPrice 4)
    , check "c (5)" 8 (ticketPrice 5)
    , check "c (17)" 8 (ticketPrice 17)
    , check "c (18)" 15 (ticketPrice 18)
    , check "c (64)" 15 (ticketPrice 64)
    , check "c (65)" 8 (ticketPrice 65)
    , check "d" "found 7" (describeResult (Just 7))
    , check "d (none)" "none" (describeResult Nothing)
    , check "e" [0, 10, 25] (map discountFor [Regular, Premium, Staff])
    , check "f" True (freeShipping Premium 10)
    , check "f (staff)" True (freeShipping Staff 10)
    , check "f (regular small)" False (freeShipping Regular 4999)
    , check "f (regular large)" True (freeShipping Regular 5000)
    , check "g" "unknown" (describeStock Nothing)
    , check "g (zero)" "out of stock" (describeStock (Just 0))
    , check "g (negative)" "out of stock" (describeStock (Just (-2)))
    , check "g (low)" "low" (describeStock (Just 4))
    , check "g (ok)" "ok" (describeStock (Just 5))
    , check "h" 900 (invoiceTotal 100 10)
    , check "h (no discount)" 500 (invoiceTotal 100 5)
    , check "h (big)" 8000 (invoiceTotal 100 100)
    , check "i" 350 (deliveryFee 400 5)
    , check "i (capped)" 2000 (deliveryFee 3000 100)
    , check "i (exact)" 2000 (deliveryFee 3000 80)
    , check "j" "small" (sizeLabel 5)
    , check "j (medium)" "medium" (sizeLabel 50)
    , check "j (10)" "medium" (sizeLabel 10)
    , check "j (large)" "large" (sizeLabel 150)
    , check "j (100)" "large" (sizeLabel 100)
    , check "k" 200 (statusCode "ok")
    , check "k (created)" 201 (statusCode "created")
    , check "k (missing)" 404 (statusCode "missing")
    , check "k (other)" 500 (statusCode "teapot")
    , check "l" 300 (deliveryCost Domestic 400)
    , check "l (international)" 800 (deliveryCost International 400)
    , check "l (heavy)" 1700 (deliveryCost International 3000)
    ]

-- $> main
