-- | Set 6, Module A: Either
--
-- @Maybe@ can say that something failed (@Nothing@), but not why. @Either@
-- carries the reason:
--
-- > data Either e a = Left e | Right a
--
-- By convention @Left@ holds the failure and @Right@ holds the success. A
-- value of type @Either String Int@ is either a @Left@ with a message or a
-- @Right@ with an @Int@. The failure does not have to be a @String@: it can
-- be a type of your own, such as @PaymentError@ below, so that other code
-- can react to each kind of failure.
--
-- To use an @Either@ you must handle both cases, with @case@ or with
-- @either@:
--
-- > either :: (e -> c) -> (a -> c) -> Either e a -> c
--
-- Choosing the error type is a design decision. Ask who reads the error: a
-- person, or other code?
module Set06.A_Either where

import Lhbe.Check

-- | Why a payment operation failed. @InsufficientFunds balance requested@.
data PaymentError
  = InsufficientFunds Int Int
  | InvalidAmount Int
  | LimitExceeded Int
  | UnknownAccount String
  deriving (Show, Eq)

-- | No account may hold more than this.
accountLimit :: Int
accountLimit = 1000

-- | Add money to a balance. Provided for you.
deposit :: Int -> Int -> Either PaymentError Int
deposit balance amount
  | amount <= 0 = Left (InvalidAmount amount)
  | balance + amount > accountLimit = Left (LimitExceeded accountLimit)
  | otherwise = Right (balance + amount)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | An amount must be positive. The failure says which value was rejected,
-- which a plain @Nothing@ could not do.
validateAmount :: Int -> Either String Int
validateAmount n
  | n > 0 = Right n
  | otherwise = Left ("not positive: " ++ show n)

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** An age is valid from 0 to 150 inclusive. Return it in `Right`,
-- otherwise `Left` with the message @"age out of range: "@ followed by the
-- number.
validateAge :: Int -> Either String Int
validateAge = todo

-- - [ ] **b** A name is empty if it has no characters other than spaces. An
-- empty name is @Left "name is empty"@; any other name is returned unchanged
-- in `Right`.
validateName :: String -> Either String String
validateName = todo

-- - [ ] **c** Withdraw from a balance (balance first, then amount). An
-- amount of zero or less is `InvalidAmount` with that amount. An amount
-- larger than the balance is `InsufficientFunds balance amount`. Otherwise
-- return the new balance. Failures now have structure, not just text.
withdraw :: Int -> Int -> Either PaymentError Int
withdraw = todo

-- - [ ] **d** Turn a `PaymentError` into a message for a person. Use these
-- texts: @"insufficient funds: balance 50, requested 80"@,
-- @"invalid amount: 0"@, @"limit exceeded: 1000"@ and
-- @"unknown account: bob"@.
describeError :: PaymentError -> String
describeError = todo

-- - [ ] **e** Summarise any result for a person. A failure uses
-- `describeError`; a success says @"new balance: "@ followed by the number.
-- Use `either`, not `case`.
report :: Either PaymentError Int -> String
report = todo

-- - [ ] **f** Is the failure specifically `InsufficientFunds`? A success is
-- `False`. This is something other code can do with a structured error.
isInsufficient :: Either PaymentError a -> Bool
isInsufficient = todo

-- - [ ] **g** Turn a `Maybe` into an `Either` by supplying the error to use
-- for `Nothing`.
orError :: e -> Maybe a -> Either e a
orError = todo

-- - [ ] **h** Find an account's balance by name. A missing account is
-- @UnknownAccount@ with the name that was asked for. Use `lookup` and
-- `orError`.
lookupAccount :: String -> [(String, Int)] -> Either PaymentError Int
lookupAccount = todo

-- - [ ] **i** Go the other way: keep the success, drop the failure. What
-- information is lost?
eitherToMaybe :: Either e a -> Maybe a
eitherToMaybe = todo

-- - [ ] **j** Validate a name and an age together, using `validateName` and
-- `validateAge`. Check the name first. If it fails, report that failure and
-- do not look at the age. Use nested `case`.
validateUser :: String -> Int -> Either String (String, Int)
validateUser = todo

-- - [ ] **k** Move money between two accounts: source balance, destination
-- balance, amount. Withdraw from the source with `withdraw`, then deposit
-- into the destination with `deposit`. Return both new balances (source,
-- destination). The first failure wins, and nothing is returned on failure.
transfer :: Int -> Int -> Int -> Either PaymentError (Int, Int)
transfer = todo

-- - [ ] **l** Validate every amount in a list with `validateAmount`. If all
-- pass, return them all in `Right`. Otherwise return the FIRST failure and
-- stop. Write it with recursion and `case`.
validateAll :: [Int] -> Either String [Int]
validateAll = todo

-- - [ ] **m** Split a list of results into all the failures and all the
-- successes, each in their original order. Find the function on Hoogle by its
-- type, and add the import yourself.
partitionResults :: [Either e a] -> ([e], [a])
partitionResults = todo


main :: IO ()
main =
  runChecks "Set 6 / A_Either"
    [ check "a" (Right 36) (validateAge 36)
    , check "a (zero)" (Right 0) (validateAge 0)
    , check "a (max)" (Right 150) (validateAge 150)
    , check "a (too high)" (Left "age out of range: 151") (validateAge 151)
    , check "a (negative)" (Left "age out of range: -1") (validateAge (-1))
    , check "b" (Right "Ada") (validateName "Ada")
    , check "b (empty)" (Left "name is empty") (validateName "")
    , check "b (spaces)" (Left "name is empty") (validateName "   ")
    , check "b (unchanged)" (Right " Bo") (validateName " Bo")
    , check "c" (Right 70) (withdraw 100 30)
    , check "c (all)" (Right 0) (withdraw 100 100)
    , check "c (too much)" (Left (InsufficientFunds 50 80)) (withdraw 50 80)
    , check "c (zero)" (Left (InvalidAmount 0)) (withdraw 100 0)
    , check "c (negative)" (Left (InvalidAmount (-5))) (withdraw 100 (-5))
    , check "d" "insufficient funds: balance 50, requested 80" (describeError (InsufficientFunds 50 80))
    , check "d (invalid)" "invalid amount: 0" (describeError (InvalidAmount 0))
    , check "d (limit)" "limit exceeded: 1000" (describeError (LimitExceeded 1000))
    , check "d (unknown)" "unknown account: bob" (describeError (UnknownAccount "bob"))
    , check "e" "new balance: 70" (report (withdraw 100 30))
    , check "e (failure)" "invalid amount: 0" (report (withdraw 100 0))
    , check "f" True (isInsufficient (withdraw 10 20))
    , check "f (other failure)" False (isInsufficient (withdraw 10 0))
    , check "f (success)" False (isInsufficient (withdraw 10 5))
    , check "g" (Right 3) (orError "missing" (Just (3 :: Int)))
    , check "g (nothing)" (Left "missing") (orError "missing" (Nothing :: Maybe Int))
    , check "h" (Right 10) (lookupAccount "ada" [("ada", 10), ("bo", 20)])
    , check "h (missing)" (Left (UnknownAccount "cy")) (lookupAccount "cy" [("ada", 10), ("bo", 20)])
    , check "h (no accounts)" (Left (UnknownAccount "ada")) (lookupAccount "ada" [])
    , check "i" (Just 5) (eitherToMaybe (Right 5 :: Either String Int))
    , check "i (left)" Nothing (eitherToMaybe (Left "boom" :: Either String Int))
    , check "j" (Right ("Ada", 36)) (validateUser "Ada" 36)
    , check "j (name)" (Left "name is empty") (validateUser "" 36)
    , check "j (age)" (Left "age out of range: 200") (validateUser "Ada" 200)
    , check "j (both)" (Left "name is empty") (validateUser "" 200)
    , check "k" (Right (70, 80)) (transfer 100 50 30)
    , check "k (source fails)" (Left (InsufficientFunds 20 30)) (transfer 20 50 30)
    , check "k (zero)" (Left (InvalidAmount 0)) (transfer 100 50 0)
    , check "k (destination fails)" (Left (LimitExceeded 1000)) (transfer 500 900 200)
    , check "l" (Right [3, 5]) (validateAll [3, 5])
    , check "l (first failure)" (Left "not positive: -1") (validateAll [3, -1, 0])
    , check "l (empty)" (Right []) (validateAll [])
    , check "m" (["a", "b"], [1, 2 :: Int]) (partitionResults [Right 1, Left "a", Right 2, Left "b"])
    , check "m (all right)" ([] :: [String], [1, 2 :: Int]) (partitionResults [Right 1, Right 2])
    , check "m (empty)" ([] :: [String], [] :: [Int]) (partitionResults [])
    ]

-- $> main
