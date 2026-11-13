-- | Set 3, Module B: Constructors with fields; products and sums
--
-- A constructor can carry values, called /fields/:
--
-- > data Shape = Circle Double | Rect Double Double
--
-- @Circle@ carries one Double (the radius). @Rect@ carries two (width and
-- height). The type of the constructor is a function:
-- @Circle :: Double -> Shape@. A pattern names the fields:
--
-- > area :: Shape -> Double
-- > area (Circle r) = pi * r * r
-- > area (Rect w h) = w * h
--
-- Brackets are needed around a constructor and its fields in a pattern.
--
-- Two ideas appear together here:
--
-- * A /sum/ type offers alternatives, separated by @|@. A value is exactly
--   ONE of them.
-- * A /product/ type has several fields side by side. A value has ALL of
--   them. A tuple is a product too, but with a name and named fields it
--   is easier to read.
--
-- Choosing between them is the main design decision when modelling data.
module Set03.B_ProductsAndSums where

import Data.Maybe (catMaybes)
import Lhbe.Check

data Shape = Circle Double | Rect Double Double
  deriving (Show, Eq)

-- A product: name, quantity, unit price in cents.
data Item = Item String Int Int
  deriving (Show, Eq)

-- A sum: how to reach a customer.
data Contact = Email String | Phone String | NoContact
  deriving (Show, Eq)

-- A sum whose alternatives carry different numbers of fields: the last
-- four digits of a card; a bank name and a reference; nothing.
data Payment = Card String | Transfer String String | Cash
  deriving (Show, Eq)

-- Search result: found an item, or not found, with the name searched for.
data Response = Ok Item | NotFound String
  deriving (Show, Eq)

-- Provided helper: the name of an item.
itemName :: Item -> String
itemName (Item name _ _) = name

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

area :: Shape -> Double
area (Circle r) = pi * r * r
area (Rect w h) = w * h

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** The perimeter of a shape. A circle's perimeter is 2 * pi * r.
perimeter :: Shape -> Double
perimeter = todo

-- - [ ] **b** Is the shape a square? A rectangle with equal width and
-- height is; a circle is not.
isSquare :: Shape -> Bool
isSquare = todo

-- - [ ] **c** Scale every dimension of a shape by a factor. The result is
-- a Shape, so you build one with a constructor.
scale :: Double -> Shape -> Shape
scale = todo

-- - [ ] **d** The total for one item: quantity times unit price. Item has
-- only one constructor, so there is only one equation.
itemTotal :: Item -> Int
itemTotal = todo

-- - [ ] **e** Describe an item: @Item "Widget" 3 250@ is "3 x Widget".
describeItem :: Item -> String
describeItem = todo

-- - [ ] **f** The total of a whole order. Reuse `itemTotal`.
orderTotal :: [Item] -> Int
orderTotal = todo

-- - [ ] **g** One line about a contact: "email: <address>",
-- "phone: <number>" or "no contact".
contactLine :: Contact -> String
contactLine = todo

-- - [ ] **h** The email address of a contact, if it has one. Which type
-- says "if"?
emailOf :: Contact -> Maybe String
emailOf = todo

-- - [ ] **i** All the email addresses in a list of contacts. Reuse
-- `emailOf`; `catMaybes` is imported for you.
allEmails :: [Contact] -> [String]
allEmails = todo

-- - [ ] **j** Describe a payment: "card ending 4242",
-- "transfer via ACME, ref 77", "cash". The alternatives have different
-- numbers of fields.
describePayment :: Payment -> String
describePayment = todo

-- - [ ] **k** Choosing a design. For each description, answer "sum" or
-- "product" for the type it needs:
-- 1. A payment is by card, or by bank transfer, or in cash.
-- 2. An invoice has a customer name, a date and an amount.
-- 3. A search gives either an item that was found, or a not-found message.
-- 4. A postal address has a street, a city and a postcode.
exK :: [String]
exK = todo

-- - [ ] **l** Turn a tuple into an Item: you can match on a tuple in the
-- pattern.
toItem :: (String, Int, Int) -> Item
toItem = todo

-- - [ ] **m** Stretch: find an item by name in a list. @Ok item@ for the
-- first match, or @NotFound name@ if there is none. `itemName` and
-- `lookup` may help.
findItem :: String -> [Item] -> Response
findItem = todo


main :: IO ()
main =
  runChecks "Set 3 / B_ProductsAndSums"
    [ checkApprox "a" (2 * pi) (perimeter (Circle 1))
    , checkApprox "a (rect)" 10 (perimeter (Rect 2 3))
    , check "b" True (isSquare (Rect 2 2))
    , check "b (not square)" False (isSquare (Rect 2 3))
    , check "b (circle)" False (isSquare (Circle 1))
    , check "c" (Circle 3) (scale 2 (Circle 1.5))
    , check "c (rect)" (Rect 3 6) (scale 3 (Rect 1 2))
    , check "d" 750 (itemTotal (Item "Widget" 3 250))
    , check "d (zero)" 0 (itemTotal (Item "Widget" 0 250))
    , check "e" "3 x Widget" (describeItem (Item "Widget" 3 250))
    , check "f" 1750 (orderTotal [Item "Widget" 3 250, Item "Gadget" 1 1000])
    , check "f (edge)" 0 (orderTotal [])
    , check "g" "email: a@b.c" (contactLine (Email "a@b.c"))
    , check "g (phone)" "phone: 555" (contactLine (Phone "555"))
    , check "g (none)" "no contact" (contactLine NoContact)
    , check "h" (Just "a@b.c") (emailOf (Email "a@b.c"))
    , check "h (phone)" Nothing (emailOf (Phone "555"))
    , check "h (none)" Nothing (emailOf NoContact)
    , check "i" ["a@b.c", "d@e.f"] (allEmails [Email "a@b.c", Phone "555", NoContact, Email "d@e.f"])
    , check "i (edge)" [] (allEmails [])
    , check "j" "card ending 4242" (describePayment (Card "4242"))
    , check "j (transfer)" "transfer via ACME, ref 77" (describePayment (Transfer "ACME" "77"))
    , check "j (cash)" "cash" (describePayment Cash)
    , check "k" ["sum", "product", "sum", "product"] exK
    , check "l" (Item "Widget" 3 250) (toItem ("Widget", 3, 250))
    , check "m" (Ok (Item "Gadget" 1 1000)) (findItem "Gadget" [Item "Widget" 3 250, Item "Gadget" 1 1000])
    , check "m (missing)" (NotFound "Gizmo") (findItem "Gizmo" [Item "Widget" 3 250])
    , check "m (first match)" (Ok (Item "Widget" 1 10)) (findItem "Widget" [Item "Widget" 1 10, Item "Widget" 2 20])
    ]

-- $> main
