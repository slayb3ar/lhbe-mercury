{-# LANGUAGE DuplicateRecordFields #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE MultiWayIf #-}
{-# LANGUAGE OverloadedRecordDot #-}
{-# LANGUAGE RecordWildCards #-}
-- | Set 5, Module B: Language extensions
--
-- GHC has optional language features called /extensions/. A file turns them
-- on with a @LANGUAGE@ pragma, which must come before @module@ (see the top
-- of this file). This project also picks a language edition, @GHC2021@,
-- that already turns on many extensions (such as @TupleSections@ and
-- @ScopedTypeVariables@). The five here are NOT part of it:
--
-- > RecordWildCards      Invoice{..} brings all the fields into scope
-- > OverloadedRecordDot  inv.customer selects a field
-- > LambdaCase           \case ...
-- > MultiWayIf           if | cond -> a | cond -> b
-- > DuplicateRecordFields two records may share a field name
--
-- Each buys some convenience and costs something: a reader must know the
-- extension, and some code means something new. Try deleting a pragma and
-- read the error that results.
module Set05.B_Extensions where

import Lhbe.Check

data Invoice = Invoice
  { invoiceId :: Int
  , customer :: String
  , amountCents :: Int
  , paid :: Bool
  }
  deriving (Eq, Show)

data Address = Address
  { street :: String
  , city :: String
  }
  deriving (Eq, Show)

data Person = Person
  { fullName :: String
  , address :: Address
  }
  deriving (Eq, Show)

-- Two records sharing the field name @name@: needs DuplicateRecordFields.
data Customer = Customer
  { name :: String
  , email :: String
  }
  deriving (Eq, Show)

data Item = Item
  { name :: String
  , priceCents :: Int
  }
  deriving (Eq, Show)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- @Invoice{..}@ in a pattern binds a variable for EVERY field, named after
-- the field. So @customer@ and @amountCents@ below are those variables, not
-- the accessor functions.
summary :: Invoice -> String
summary Invoice{..} = customer ++ ": " ++ show amountCents

-- ---------------------------------------------------------------------
-- Exercises: RecordWildCards
-- ---------------------------------------------------------------------

-- - [ ] **a** The invoice number, then " for ", then the customer, like
-- "7 for ada". Use @Invoice{..}@.
describeInvoice :: Invoice -> String
-- SOLUTION-BEGIN
describeInvoice Invoice{..} = show invoiceId ++ " for " ++ customer
-- SOLUTION-END

-- - [ ] **b** What is still owed: nothing if paid, otherwise the whole
-- amount.
outstanding :: Invoice -> Int
-- SOLUTION-BEGIN
outstanding Invoice{..} = if paid then 0 else amountCents
-- SOLUTION-END

-- - [ ] **c** Build an unpaid invoice, using @Invoice{..}@ as an EXPRESSION.
-- It takes each field from the variable of the same name that is in scope.
-- The parameters are already named like fields; @paid@ you must provide.
mkInvoice :: Int -> String -> Int -> Invoice
-- SOLUTION-BEGIN stub: mkInvoice invoiceId customer amountCents = todo
mkInvoice invoiceId customer amountCents = Invoice{..}
  where
    paid = False
-- SOLUTION-END

-- - [ ] **d** A refund: the same invoice with the amount negated. Match
-- with @Invoice{..}@ and build the result with @Invoice{..}@ too, but name
-- the one field that changes.
refund :: Invoice -> Invoice
-- SOLUTION-BEGIN
refund Invoice{..} = Invoice{amountCents = negate amountCents, ..}
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: OverloadedRecordDot
-- ---------------------------------------------------------------------

-- - [ ] **e** The customer of an invoice, using @inv.customer@.
customerOf :: Invoice -> String
-- SOLUTION-BEGIN
customerOf inv = inv.customer
-- SOLUTION-END

-- - [ ] **f** The sum of all amounts. @(.amountCents)@ is a function that
-- selects the field, so it can go straight into `map`.
totalAmount :: [Invoice] -> Int
-- SOLUTION-BEGIN
totalAmount invoices = sum (map (.amountCents) invoices)
-- SOLUTION-END

-- - [ ] **g** The city of a person's address. Dots can be chained.
cityOf :: Person -> String
-- SOLUTION-BEGIN
cityOf p = p.address.city
-- SOLUTION-END

-- - [ ] **h** The sum of the amounts of the unpaid invoices. Use `filter`
-- with a lambda, and dots inside the lambda.
unpaidTotal :: [Invoice] -> Int
-- SOLUTION-BEGIN
unpaidTotal invoices = sum (map (.amountCents) (filter (\i -> not i.paid) invoices))
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: other extensions
-- ---------------------------------------------------------------------

-- - [ ] **i** A word for an optional invoice: "none" for Nothing, "paid" or
-- "open" for an invoice. Use @\case@ and no argument name.
labelOf :: Maybe Invoice -> String
-- SOLUTION-BEGIN
labelOf = \case
  Nothing -> "none"
  Just inv -> if inv.paid then "paid" else "open"
-- SOLUTION-END

-- - [ ] **j** Size of an invoice: "small" under 1000 cents, "medium" under
-- 100000, otherwise "large". Use @if |@ with several branches.
sizeOf :: Invoice -> String
-- SOLUTION-BEGIN
sizeOf inv =
  if | inv.amountCents < 1000 -> "small"
     | inv.amountCents < 100000 -> "medium"
     | otherwise -> "large"
-- SOLUTION-END

-- - [ ] **k** Both @Customer@ and @Item@ have a field called @name@. Write
-- "ada bought pen" from a customer and an item. Use dots: they tell GHC
-- which @name@ you mean. (Try the plain function @name c@ in a scratch
-- file and read the error.)
purchaseLine :: Customer -> Item -> String
-- SOLUTION-BEGIN
purchaseLine c i = c.name ++ " bought " ++ i.name
-- SOLUTION-END

-- - [ ] **l** Which of these are ALREADY on with GHC2021 (no pragma
-- needed)? True means yes. In order: @TupleSections@, @LambdaCase@,
-- @ScopedTypeVariables@, @RecordWildCards@, @TypeApplications@,
-- @MultiWayIf@, @BangPatterns@, @OverloadedRecordDot@. Find the list in the
-- GHC User's Guide.
onByDefault :: [Bool]
-- SOLUTION-BEGIN
onByDefault = [True, False, True, False, True, False, True, False]
-- SOLUTION-END

-- MENTOR: What each extension buys and costs. For RecordWildCards ask "where does `customer` come from in this body, and how would a new reader know?" and "what happens to this function if someone adds a field to Invoice?"
-- MENTOR: Ask the learner to delete a pragma and read the error for each of RecordWildCards, LambdaCase and MultiWayIf, and say which part of the message points at the missing extension. They should be able to fix it without help.
-- MENTOR: OverloadedRecordDot: ask what `inv.customer` buys over `customer inv`, and what happens to function composition written without spaces once this extension is on. Have them find out rather than be told.
-- MENTOR: Exercise k: ask why two same-named fields are a problem for the plain accessor function but not for the dot. Ask about the cost of the extension for readers and tools.
-- MENTOR: Exercise l: the learner should be looking things up (the GHC User's Guide, or `:set` in GHCi) rather than guessing. Ask them which of these they would turn on in a team project, and who decides.

main :: IO ()
main =
  runChecks "Set 5 / B_Extensions"
    [ check "a" "7 for ada" (describeInvoice (Invoice 7 "ada" 500 False))
    , check "b" 500 (outstanding (Invoice 1 "ada" 500 False))
    , check "b (paid)" 0 (outstanding (Invoice 1 "ada" 500 True))
    , check "c" (Invoice 1 "ada" 500 False) (mkInvoice 1 "ada" 500)
    , check "d" (Invoice 1 "ada" (-500) True) (refund (Invoice 1 "ada" 500 True))
    , check "d (other)" (Invoice 2 "bo" (-20) False) (refund (Invoice 2 "bo" 20 False))
    , check "e" "ada" (customerOf (Invoice 1 "ada" 500 False))
    , check "f" 800 (totalAmount [Invoice 1 "ada" 500 False, Invoice 2 "bo" 300 True])
    , check "f (empty)" 0 (totalAmount [])
    , check "g" "Lyon" (cityOf (Person "ada" (Address "1 Rue X" "Lyon")))
    , check "h" 300 (unpaidTotal [Invoice 1 "ada" 500 True, Invoice 2 "bo" 300 False])
    , check "h (none)" 0 (unpaidTotal [Invoice 1 "ada" 500 True])
    , check "i" "none" (labelOf Nothing)
    , check "i (paid)" "paid" (labelOf (Just (Invoice 1 "ada" 5 True)))
    , check "i (open)" "open" (labelOf (Just (Invoice 1 "ada" 5 False)))
    , check "j" "small" (sizeOf (Invoice 1 "a" 999 False))
    , check "j (boundary)" "medium" (sizeOf (Invoice 1 "a" 1000 False))
    , check "j (upper)" "medium" (sizeOf (Invoice 1 "a" 99999 False))
    , check "j (large)" "large" (sizeOf (Invoice 1 "a" 100000 False))
    , check "k" "ada bought pen" (purchaseLine (Customer "ada" "a@x.org") (Item "pen" 150))
    , check "l" [True, False, True, False, True, False, True, False] onByDefault
    ]

-- $> main
