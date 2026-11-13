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
-- SOLUTION-BEGIN
perimeter (Circle r) = 2 * pi * r
perimeter (Rect w h) = 2 * (w + h)
-- SOLUTION-END

-- - [ ] **b** Is the shape a square? A rectangle with equal width and
-- height is; a circle is not.
isSquare :: Shape -> Bool
-- SOLUTION-BEGIN
isSquare (Circle _) = False
isSquare (Rect w h) = w == h
-- SOLUTION-END

-- - [ ] **c** Scale every dimension of a shape by a factor. The result is
-- a Shape, so you build one with a constructor.
scale :: Double -> Shape -> Shape
-- SOLUTION-BEGIN
scale k (Circle r) = Circle (k * r)
scale k (Rect w h) = Rect (k * w) (k * h)
-- SOLUTION-END

-- - [ ] **d** The total for one item: quantity times unit price. Item has
-- only one constructor, so there is only one equation.
itemTotal :: Item -> Int
-- SOLUTION-BEGIN
itemTotal (Item _ qty price) = qty * price
-- SOLUTION-END

-- - [ ] **e** Describe an item: @Item "Widget" 3 250@ is "3 x Widget".
describeItem :: Item -> String
-- SOLUTION-BEGIN
describeItem (Item name qty _) = show qty ++ " x " ++ name
-- SOLUTION-END

-- - [ ] **f** The total of a whole order. Reuse `itemTotal`.
orderTotal :: [Item] -> Int
-- SOLUTION-BEGIN
orderTotal items = sum (map itemTotal items)
-- SOLUTION-END

-- - [ ] **g** One line about a contact: "email: <address>",
-- "phone: <number>" or "no contact".
contactLine :: Contact -> String
-- SOLUTION-BEGIN
contactLine (Email address) = "email: " ++ address
contactLine (Phone number) = "phone: " ++ number
contactLine NoContact = "no contact"
-- SOLUTION-END

-- - [ ] **h** The email address of a contact, if it has one. Which type
-- says "if"?
emailOf :: Contact -> Maybe String
-- SOLUTION-BEGIN
emailOf (Email address) = Just address
emailOf _ = Nothing
-- SOLUTION-END

-- - [ ] **i** All the email addresses in a list of contacts. Reuse
-- `emailOf`; `catMaybes` is imported for you.
allEmails :: [Contact] -> [String]
-- SOLUTION-BEGIN
allEmails contacts = catMaybes (map emailOf contacts)
-- SOLUTION-END

-- - [ ] **j** Describe a payment: "card ending 4242",
-- "transfer via ACME, ref 77", "cash". The alternatives have different
-- numbers of fields.
describePayment :: Payment -> String
-- SOLUTION-BEGIN
describePayment (Card lastFour) = "card ending " ++ lastFour
describePayment (Transfer bank ref) = "transfer via " ++ bank ++ ", ref " ++ ref
describePayment Cash = "cash"
-- SOLUTION-END

-- - [ ] **k** Choosing a design. For each description, answer "sum" or
-- "product" for the type it needs:
-- 1. A payment is by card, or by bank transfer, or in cash.
-- 2. An invoice has a customer name, a date and an amount.
-- 3. A search gives either an item that was found, or a not-found message.
-- 4. A postal address has a street, a city and a postcode.
exK :: [String]
-- SOLUTION-BEGIN
exK = ["sum", "product", "sum", "product"]
-- SOLUTION-END

-- - [ ] **l** Turn a tuple into an Item: you can match on a tuple in the
-- pattern.
toItem :: (String, Int, Int) -> Item
-- SOLUTION-BEGIN
toItem (name, qty, price) = Item name qty price
-- SOLUTION-END

-- - [ ] **m** Stretch: find an item by name in a list. @Ok item@ for the
-- first match, or @NotFound name@ if there is none. `itemName` and
-- `lookup` may help.
findItem :: String -> [Item] -> Response
-- SOLUTION-BEGIN
findItem name items =
  maybe (NotFound name) Ok (lookup name (map (\item -> (itemName item, item)) items))
-- SOLUTION-END

-- MENTOR: Must-cover: choosing between sum and product. For exercise k, have the learner justify each answer in their own words, then invent a fifth case of each kind from their own work.
-- MENTOR: Ask "what is the type of `Rect`? of `Rect 2`? of `Rect 2 3`?" and have them check with `:t`. Constructors with fields are functions.
-- MENTOR: Exercise b: ask what the `_` in the Circle equation is hiding, and what would be lost if we wrote a name instead.
-- MENTOR: Exercise l: ask "what does `Item` give us that a tuple of three does not?" Ask what mistake a tuple would allow (swapping quantity and price) that the type system could catch with named types.
-- MENTOR: Exercise m: ask for the type of each piece (`map (\item -> ...) items`, `lookup name ...`) before the whole. Ask what happens when there are two items with the same name.
-- MENTOR: Ask the learner to try an equation with the wrong number of fields, such as `area (Rect w) = w`, and read the error.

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
