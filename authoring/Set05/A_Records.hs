-- | Set 5, Module A: Records
--
-- A /record/ is a data type whose fields have names:
--
-- > data User = User { userName :: String, userAge :: Int }
--
-- You build one with the names, in any order, or positionally as before:
--
-- > User { userName = "ada", userAge = 36 }
-- > User "ada" 36
--
-- Each field name is also an ordinary function, an /accessor/, from the
-- record to that field: @userName :: User -> String@.
--
-- A /record update/ builds a NEW record, equal to the old one except for the
-- fields you name. The old value is never changed:
--
-- > u { userAge = 37 }
--
-- You can also match fields in a pattern: @User { userName = n }@ binds @n@
-- and ignores the other fields.
--
-- Field names are ordinary top-level names, so they must be unique in a
-- module. That is why they are usually prefixed with the type (@userName@,
-- not @name@). The @deriving@ line in the type below is from Module C of
-- Set 4.
module Set05.A_Records where

import Data.List (maximumBy)
import Data.Ord (comparing)
import Lhbe.Check

data Account = Account
  { accountId :: Int
  , owner :: String
  , balanceCents :: Int
  , frozen :: Bool
  }
  deriving (Eq, Show)

ada :: Account
ada = Account { accountId = 1, owner = "ada", balanceCents = 500, frozen = False }

bo :: Account
bo = Account 2 "bo" 1000 False

cy :: Account
cy = Account { frozen = True, owner = "cy", accountId = 3, balanceCents = 50 }

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- A record update. Everything but the balance is copied from the old
-- account. Notice that @balanceCents acc@ on the right is the accessor
-- function applied to the old account.
deposit :: Int -> Account -> Account
deposit n acc = acc { balanceCents = balanceCents acc + n }

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** The owner of every account. Pass the accessor to `map`.
ownerNames :: [Account] -> [String]
-- SOLUTION-BEGIN
ownerNames accounts = map owner accounts
-- SOLUTION-END

-- - [ ] **b** The accounts holding AT LEAST this many cents.
richAccounts :: Int -> [Account] -> [Account]
-- SOLUTION-BEGIN
richAccounts limit accounts = filter (\a -> balanceCents a >= limit) accounts
-- SOLUTION-END

-- - [ ] **c** The total of all balances.
totalBalance :: [Account] -> Int
-- SOLUTION-BEGIN
totalBalance accounts = sum (map balanceCents accounts)
-- SOLUTION-END

-- - [ ] **d** Freeze an account: a record update, like @deposit@.
freeze :: Account -> Account
-- SOLUTION-BEGIN
freeze acc = acc { frozen = True }
-- SOLUTION-END

-- - [ ] **e** A new account with this id and owner, a zero balance and not
-- frozen. Write it with record syntax and name every field.
newAccount :: Int -> String -> Account
-- SOLUTION-BEGIN
newAccount i name = Account { accountId = i, owner = name, balanceCents = 0, frozen = False }
-- SOLUTION-END

-- - [ ] **f** Close an account: set the balance to zero AND freeze it, in
-- one update with two fields.
closeAccount :: Account -> Account
-- SOLUTION-BEGIN
closeAccount acc = acc { balanceCents = 0, frozen = True }
-- SOLUTION-END

-- - [ ] **g** Add interest: the percentage given, of the current balance,
-- rounded down by whole-number division. @applyInterest 10@ on 1000 gives
-- 1100.
applyInterest :: Int -> Account -> Account
-- SOLUTION-BEGIN
applyInterest pct acc =
  acc { balanceCents = balanceCents acc + balanceCents acc * pct `div` 100 }
-- SOLUTION-END

-- - [ ] **h** Take money out. It fails (Nothing) if the account is frozen
-- or the amount is more than the balance. Taking exactly the balance is
-- allowed.
withdraw :: Int -> Account -> Maybe Account
-- SOLUTION-BEGIN
withdraw n acc
  | frozen acc = Nothing
  | n > balanceCents acc = Nothing
  | otherwise = Just (acc { balanceCents = balanceCents acc - n })
-- SOLUTION-END

-- - [ ] **i** A line like "ada: 500". Take the account apart with a record
-- pattern that names only the two fields you need, not with accessors.
summary :: Account -> String
-- SOLUTION-BEGIN
summary (Account { owner = o, balanceCents = b }) = o ++ ": " ++ show b
-- SOLUTION-END

-- - [ ] **j** The account with the largest balance, or Nothing for an empty
-- list. `maximumBy` takes a comparison function and `comparing` builds one
-- from a function that extracts a key. What do you pass to `comparing`?
richest :: [Account] -> Maybe Account
-- SOLUTION-BEGIN
richest [] = Nothing
richest accounts = Just (maximumBy (comparing balanceCents) accounts)
-- SOLUTION-END

-- - [ ] **k** Freeze every account that belongs to the given owner, and
-- leave the others as they are.
freezeOwned :: String -> [Account] -> [Account]
-- SOLUTION-BEGIN
freezeOwned name accounts =
  map (\a -> if owner a == name then a { frozen = True } else a) accounts
-- SOLUTION-END

-- - [ ] **l** Could the same module also define @data Customer = Customer
-- { owner :: String }@, next to Account? Answer True or False, then try it
-- in a scratch file and read the error.
canShareFieldName :: Bool
-- SOLUTION-BEGIN
canShareFieldName = False
-- SOLUTION-END

sample :: Account
sample = Account { accountId = 1, owner = "ada", balanceCents = -5, frozen = False }

-- - [ ] **m** Predict exactly the text that @show sample@ produces, then
-- check it in GHCi. Mind the spaces, braces and the minus sign.
sampleShown :: String
-- SOLUTION-BEGIN
sampleShown = "Account {accountId = 1, owner = \"ada\", balanceCents = -5, frozen = False}"
-- SOLUTION-END

-- MENTOR: Accessors are functions. Ask the learner to run `:t owner` and `:t balanceCents`, then to say why `map owner accounts` and `comparing balanceCents` need no lambda.
-- MENTOR: Updates build new values. After `freeze ada`, ask what `ada` is now and how they can be sure. Ask what would be different in a language where the update changed the original.
-- MENTOR: Exercise g: `acc { ... }` is an update, but the right-hand side still sees the OLD account. Ask what `balanceCents acc` means in there. Also check the learner is not confused by the order of `*` and `div`.
-- MENTOR: Exercise i versus a-c: ask when a pattern is clearer than an accessor, and the other way around. Ask what the pattern ignores.
-- MENTOR: Exercise l: ask why the name clash exists, why we prefix field names, and what that costs us when reading the code. Set 5 B shows ways around it; do not preview them.

main :: IO ()
main =
  runChecks "Set 5 / A_Records"
    [ check "a" ["ada", "bo", "cy"] (ownerNames [ada, bo, cy])
    , check "a (empty)" [] (ownerNames [])
    , check "b" [ada, bo] (richAccounts 500 [ada, bo, cy])
    , check "b (none)" [] (richAccounts 2000 [ada, bo, cy])
    , check "c" 1550 (totalBalance [ada, bo, cy])
    , check "c (empty)" 0 (totalBalance [])
    , check "d" (Account 1 "ada" 500 True) (freeze ada)
    , check "d (original)" False (frozen ada)
    , check "e" (Account 7 "di" 0 False) (newAccount 7 "di")
    , check "f" (Account 2 "bo" 0 True) (closeAccount bo)
    , check "g" (Account 2 "bo" 1100 False) (applyInterest 10 bo)
    , check "g (rounds down)" (Account 9 "x" 16 False) (applyInterest 10 (Account 9 "x" 15 False))
    , check "g (zero)" bo (applyInterest 0 bo)
    , check "h" (Just (Account 1 "ada" 400 False)) (withdraw 100 ada)
    , check "h (exact)" (Just (Account 1 "ada" 0 False)) (withdraw 500 ada)
    , check "h (too much)" Nothing (withdraw 501 ada)
    , check "h (frozen)" Nothing (withdraw 10 cy)
    , check "i" "ada: 500" (summary ada)
    , check "i (other)" "bo: 1000" (summary bo)
    , check "j" (Just bo) (richest [ada, bo, cy])
    , check "j (empty)" Nothing (richest [])
    , check "j (single)" (Just cy) (richest [cy])
    , check "k" [Account 1 "ada" 500 True, bo] (freezeOwned "ada" [ada, bo])
    , check "k (no match)" [ada, bo] (freezeOwned "zed" [ada, bo])
    , check "k (two)" [Account 2 "bo" 1000 True, Account 5 "bo" 1 True] (freezeOwned "bo" [bo, Account 5 "bo" 1 False])
    , check "l" False canShareFieldName
    , check "m" "Account {accountId = 1, owner = \"ada\", balanceCents = -5, frozen = False}" sampleShown
    ]

-- $> main
