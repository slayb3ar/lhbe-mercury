-- | Set 3, Module A: Enumerations
--
-- You can define your own type by listing every value it can have:
--
-- > data Colour = Red | Green | Blue
--
-- @Colour@ is the new type. @Red@, @Green@ and @Blue@ are its
-- /constructors/: ordinary values of type Colour, written with a capital
-- letter. Nothing else is a Colour.
--
-- To use a value, write one equation per constructor. This is /pattern
-- matching/, and GHC tries the equations from top to bottom:
--
-- > isWarm :: Colour -> Bool
-- > isWarm Red = True
-- > isWarm _   = False
--
-- The underscore @_@ matches anything and ignores it. A lowercase name in a
-- pattern also matches anything, and gives it that name.
--
-- Adding @deriving (Show, Eq)@ after a type lets GHC write @show@ and @==@
-- for it. Set 4 explains how. For now, just use them.
--
-- A set of equations is /exhaustive/ if it covers every constructor. To
-- see GHC's warnings about missing cases, load with @:set -Wall@ in GHCi.
module Set03.A_Enums where

import Lhbe.Check

data OrderStatus = Placed | Shipped | Delivered | Cancelled
  deriving (Show, Eq)

data Payment = Card | BankTransfer | Cash
  deriving (Show, Eq)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- One equation per constructor.
statusLabel :: OrderStatus -> String
statusLabel Placed = "waiting to ship"
statusLabel Shipped = "on its way"
statusLabel Delivered = "arrived"
statusLabel Cancelled = "cancelled"

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Is the order finished: delivered or cancelled? One equation
-- per constructor, as in the example.
isFinal :: OrderStatus -> Bool
-- SOLUTION-BEGIN
isFinal Placed = False
isFinal Shipped = False
isFinal Delivered = True
isFinal Cancelled = True
-- SOLUTION-END

-- - [ ] **b** A code for each status: Placed 1, Shipped 2, Delivered 3,
-- Cancelled 0.
statusCode :: OrderStatus -> Int
-- SOLUTION-BEGIN
statusCode Placed = 1
statusCode Shipped = 2
statusCode Delivered = 3
statusCode Cancelled = 0
-- SOLUTION-END

-- - [ ] **c** The next stage of an order: Placed becomes Shipped, Shipped
-- becomes Delivered. A delivered or cancelled order stays as it is. Here
-- the result is a constructor too.
nextStatus :: OrderStatus -> OrderStatus
-- SOLUTION-BEGIN
nextStatus Placed = Shipped
nextStatus Shipped = Delivered
nextStatus Delivered = Delivered
nextStatus Cancelled = Cancelled
-- SOLUTION-END

-- - [ ] **d** Only a Placed order can be cancelled. Write one equation for
-- Placed, and use `_` for all the others. Where must that equation go?
canCancel :: OrderStatus -> Bool
-- SOLUTION-BEGIN
canCancel Placed = True
canCancel _ = False
-- SOLUTION-END

-- - [ ] **e** The fee percentage for each payment method: Card 3,
-- BankTransfer 1, Cash 0. A second type, same technique.
feePercent :: Payment -> Int
-- SOLUTION-BEGIN
feePercent Card = 3
feePercent BankTransfer = 1
feePercent Cash = 0
-- SOLUTION-END

-- - [ ] **f** Can the order be refunded? Only a Cancelled order, and only
-- if it was not paid in Cash. Match on both arguments; the order of the
-- equations matters.
canRefund :: OrderStatus -> Payment -> Bool
-- SOLUTION-BEGIN
canRefund Cancelled Cash = False
canRefund Cancelled _ = True
canRefund _ _ = False
-- SOLUTION-END

-- - [ ] **g** A list of all four statuses, in the order Placed, Shipped,
-- Delivered, Cancelled. Constructors are values, so they can go in lists.
allStatuses :: [OrderStatus]
-- SOLUTION-BEGIN
allStatuses = [Placed, Shipped, Delivered, Cancelled]
-- SOLUTION-END

-- - [ ] **h** How many orders in the list are finished? Reuse `isFinal`.
countFinal :: [OrderStatus] -> Int
-- SOLUTION-BEGIN
countFinal statuses = length (filter isFinal statuses)
-- SOLUTION-END

-- - [ ] **i** The ids of the orders that are still Placed, from a list of
-- (id, status) pairs. You can compare constructors with `==`.
placedIds :: [(Int, OrderStatus)] -> [Int]
-- SOLUTION-BEGIN
placedIds orders = map fst (filter (\order -> snd order == Placed) orders)
-- SOLUTION-END

-- - [ ] **j** Read a status from text: "placed", "shipped", "delivered"
-- and "cancelled" give a Just; anything else gives Nothing. You can match
-- on string literals.
parseStatus :: String -> Maybe OrderStatus
-- SOLUTION-BEGIN
parseStatus "placed" = Just Placed
parseStatus "shipped" = Just Shipped
parseStatus "delivered" = Just Delivered
parseStatus "cancelled" = Just Cancelled
parseStatus _ = Nothing
-- SOLUTION-END

-- - [ ] **k** The name of each status as GHC shows it, for example
-- "Placed". The `deriving` line gives you `show`.
statusNames :: [OrderStatus] -> [String]
-- SOLUTION-BEGIN
statusNames statuses = map show statuses
-- SOLUTION-END

-- - [ ] **l** Stretch: define a type of your own. It is called @Priority@
-- and has three constructors, @Low@, @Medium@ and @High@, and the same
-- @deriving (Show, Eq)@ line. Then write @exL@ so that it is the list of
-- their names as shown by `show`, built from the constructors themselves
-- (not by typing the names as Strings).
-- SOLUTION-BEGIN stub: data Priority = ReplaceMe deriving (Show, Eq)\n\nexL :: [String]\nexL = todo
data Priority = Low | Medium | High
  deriving (Show, Eq)

exL :: [String]
exL = map show [Low, Medium, High]
-- SOLUTION-END

-- MENTOR: Must-cover: constructors are values. Ask "what is the type of `Shipped`? of `Just Shipped`? of `OrderStatus`?" and have them check with `:t`. Ask whether `OrderStatus` itself can appear in an expression.
-- MENTOR: Must-cover: matching is exhaustive (or should be). Have the learner delete one equation from `statusLabel`, load with `:set -Wall`, and read the warning; then call the function on the missing constructor and read the runtime error. Ask "what did GHC know before we ran it?"
-- MENTOR: Exercise d: trap. A lowercase name in a pattern (for example `canCancel placed = True`) matches everything. Ask what a pattern with a lowercase name matches, and how we could find out. Also ask what happens if the `_` equation comes first.
-- MENTOR: Exercise f: ask the learner to list the four-by-three combinations and say which equation answers each. Ask what changes if the equations are reordered.
-- MENTOR: Exercise l: check that the learner can say what each word in the `data` line is (type, constructor) and why the constructors start with capitals. Check that `exL` really uses the constructors.

main :: IO ()
main =
  runChecks "Set 3 / A_Enums"
    [ check "a" True (isFinal Delivered)
    , check "a (cancelled)" True (isFinal Cancelled)
    , check "a (placed)" False (isFinal Placed)
    , check "a (shipped)" False (isFinal Shipped)
    , check "b" [1, 2, 3, 0] (map statusCode [Placed, Shipped, Delivered, Cancelled])
    , check "c" [Shipped, Delivered, Delivered, Cancelled] (map nextStatus [Placed, Shipped, Delivered, Cancelled])
    , check "d" [True, False, False, False] (map canCancel [Placed, Shipped, Delivered, Cancelled])
    , check "e" [3, 1, 0] (map feePercent [Card, BankTransfer, Cash])
    , check "f" True (canRefund Cancelled Card)
    , check "f (bank)" True (canRefund Cancelled BankTransfer)
    , check "f (cash)" False (canRefund Cancelled Cash)
    , check "f (not cancelled)" False (canRefund Delivered Card)
    , check "f (shipped cash)" False (canRefund Shipped Cash)
    , check "g" [Placed, Shipped, Delivered, Cancelled] allStatuses
    , check "h" 2 (countFinal [Placed, Delivered, Cancelled, Shipped])
    , check "h (edge)" 0 (countFinal [])
    , check "i" [1, 3] (placedIds [(1, Placed), (2, Shipped), (3, Placed), (4, Cancelled)])
    , check "i (edge)" [] (placedIds [])
    , check "j" Nothing (parseStatus "lost")
    , check "j (all)" [Just Placed, Just Shipped, Just Delivered, Just Cancelled] (map parseStatus ["placed", "shipped", "delivered", "cancelled"])
    , check "j (case)" Nothing (parseStatus "Placed")
    , check "k" ["Placed", "Cancelled"] (statusNames [Placed, Cancelled])
    , check "l" ["Low", "Medium", "High"] exL
    ]

-- $> main
