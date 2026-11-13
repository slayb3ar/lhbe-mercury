-- | Set 10, Module A: MaybeT and ExceptT
--
-- Code in IO often returns @IO (Maybe a)@ or @IO (Either e a)@. Chaining
-- such steps gives a nested @case@ for every step.
--
-- A /monad transformer/ adds an effect to ANY underlying monad @m@:
--
-- > newtype MaybeT m a    = MaybeT { runMaybeT :: m (Maybe a) }
-- > newtype ExceptT e m a = ExceptT (m (Either e a))
--
-- So @MaybeT IO a@ is an IO action that may produce nothing. Its @Monad@
-- instance does the @case@ for you: a @Nothing@ (or @Left@) skips the rest
-- of the block, but IO effects that already ran stay done. Nesting
-- monads this way is called a /stack/.
--
-- > lift :: m a -> MaybeT m a      -- same for ExceptT e m a
--
-- Use the constructor (@MaybeT@, @ExceptT@) when you hold an @m (Maybe a)@
-- or @m (Either e a)@; use @lift@ when you hold a plain @m a@. Unwrap with
-- @runMaybeT@ or @runExceptT@ at the edge.
--
-- The services below log every call into an @IORef@, so the tests can see
-- exactly which effects ran, and in what order.
module Set10.A_MaybeTExceptT where

import Control.Applicative ((<|>))
import Control.Monad (when)
import Control.Monad.Trans.Class (lift)
import Control.Monad.Trans.Except (ExceptT (..), catchE, except, runExceptT, throwE, withExceptT)
import Control.Monad.Trans.Maybe (MaybeT (..))
import Data.Char (isDigit)
import Data.Functor.Identity (Identity (..))
import Data.IORef
import Data.List (isPrefixOf)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Services (all given). Each logs a line when it is called.
-- ---------------------------------------------------------------------

type Log = IORef [String]

record :: Log -> String -> IO ()
record ref msg = modifyIORef ref (++ [msg])

users :: [(String, Int)]
users = [("ann", 1), ("bob", 2), ("cat", 3), ("guest", 9)]

accounts :: [(Int, Int)]
accounts = [(1, 100), (2, 200), (9, 900)]

balances :: [(Int, Int)]
balances = [(100, 50), (900, 0)]

emails :: [(Int, String)]
emails = [(1, "ann@example.com"), (3, "cat@example.com")]

findUser :: Log -> String -> IO (Maybe Int)
findUser ref name = do
  record ref ("findUser " ++ name)
  pure (lookup name users)

findAccount :: Log -> Int -> IO (Maybe Int)
findAccount ref uid = do
  record ref ("findAccount " ++ show uid)
  pure (lookup uid accounts)

findBalance :: Log -> Int -> IO (Maybe Int)
findBalance ref acct = do
  record ref ("findBalance " ++ show acct)
  pure (lookup acct balances)

findEmail :: Log -> Int -> IO (Maybe String)
findEmail ref uid = do
  record ref ("findEmail " ++ show uid)
  pure (lookup uid emails)

parseInt :: String -> Maybe Int
parseInt s
  | not (null s) && all isDigit s = Just (read s)
  | otherwise = Nothing

funds :: [(String, Int)]
funds = [("ann", 100), ("bob", 20)]

balanceOf :: Log -> String -> IO (Either String Int)
balanceOf ref name = do
  record ref ("balanceOf " ++ name)
  pure (maybe (Left ("no such account: " ++ name)) Right (lookup name funds))

ensureFunds :: Log -> Int -> Int -> IO (Either String ())
ensureFunds ref bal amount = do
  record ref ("ensureFunds " ++ show amount)
  pure (if amount <= bal then Right () else Left "insufficient funds")

checkName :: Log -> String -> IO (Either String String)
checkName ref name = do
  record ref ("checkName " ++ name)
  pure
    ( if length name < 3
        then Left "name too short"
        else if name `elem` ["admin", "root"] then Left "name reserved" else Right name
    )

checkEmail :: Log -> String -> IO (Either String String)
checkEmail ref email = do
  record ref ("checkEmail " ++ email)
  pure (if '@' `elem` email then Right email else Left "email invalid")

saveUser :: Log -> String -> String -> IO (Either String Int)
saveUser ref name email = do
  record ref ("saveUser " ++ name)
  pure (if name == "taken" then Left "name taken" else Right (length name + length email))

parseAmount :: String -> Either String Int
parseAmount s
  | not (null s) && all isDigit s = Right (read s)
  | otherwise = Left ("bad amount: " ++ s)

-- ---------------------------------------------------------------------
-- Worked example (done for you), part 1: MaybeT
-- ---------------------------------------------------------------------

-- Original: three steps in IO, each of which may find nothing. One nested
-- `case` per step.
balanceOfNested :: Log -> String -> IO (Maybe Int)
balanceOfNested ref name = do
  mUser <- findUser ref name
  case mUser of
    Nothing -> pure Nothing
    Just uid -> do
      mAcct <- findAccount ref uid
      case mAcct of
        Nothing -> pure Nothing
        Just acct -> findBalance ref acct

-- With MaybeT: each step is wrapped in the constructor, so `<-` gives the
-- unwrapped value and a Nothing ends the block. The `case`s are gone. The
-- stack is `MaybeT IO`; `runMaybeT` unwraps it back to `IO (Maybe Int)`.
balanceOfT :: Log -> String -> MaybeT IO Int
balanceOfT ref name = do
  uid <- MaybeT (findUser ref name)
  acct <- MaybeT (findAccount ref uid)
  MaybeT (findBalance ref acct)

-- ---------------------------------------------------------------------
-- Worked example, part 2: ExceptT
-- ---------------------------------------------------------------------

-- Original: the same shape with Either. Each Left is passed on unchanged.
transferNested :: Log -> String -> String -> Int -> IO (Either String String)
transferNested ref from to amount = do
  r1 <- balanceOf ref from
  case r1 of
    Left e -> pure (Left e)
    Right bal -> do
      r2 <- balanceOf ref to
      case r2 of
        Left e -> pure (Left e)
        Right _ -> do
          r3 <- ensureFunds ref bal amount
          case r3 of
            Left e -> pure (Left e)
            Right () -> do
              record ref "commit"
              pure (Right ("moved " ++ show amount))

-- With ExceptT. The plain IO step (`record`) is not an Either at all, so
-- it needs `lift`.
transferT :: Log -> String -> String -> Int -> ExceptT String IO String
transferT ref from to amount = do
  bal <- ExceptT (balanceOf ref from)
  _ <- ExceptT (balanceOf ref to)
  ExceptT (ensureFunds ref bal amount)
  lift (record ref "commit")
  pure ("moved " ++ show amount)

-- ---------------------------------------------------------------------
-- Exercises: MaybeT
-- ---------------------------------------------------------------------

-- - [ ] **a** Look up a user, then that user's email address
-- (`findUser`, then `findEmail`), in `MaybeT IO`.
userEmailT :: Log -> String -> MaybeT IO String
-- SOLUTION-BEGIN
userEmailT ref name = do
  uid <- MaybeT (findUser ref name)
  MaybeT (findEmail ref uid)
-- SOLUTION-END

-- Original (given): user, account, balance, then a summary line.
accountSummaryNested :: Log -> String -> IO (Maybe String)
accountSummaryNested ref name = do
  mUser <- findUser ref name
  case mUser of
    Nothing -> pure Nothing
    Just uid -> do
      mAcct <- findAccount ref uid
      case mAcct of
        Nothing -> pure Nothing
        Just acct -> do
          mBal <- findBalance ref acct
          case mBal of
            Nothing -> pure Nothing
            Just bal -> pure (Just (name ++ ": " ++ show bal))

-- - [ ] **b** Collapse `accountSummaryNested` into `MaybeT IO`. Same
-- behaviour: the same result AND the same log. No `case` and no
-- `runMaybeT` inside.
accountSummaryT :: Log -> String -> MaybeT IO String
-- SOLUTION-BEGIN
accountSummaryT ref name = do
  uid <- MaybeT (findUser ref name)
  acct <- MaybeT (findAccount ref uid)
  bal <- MaybeT (findBalance ref acct)
  pure (name ++ ": " ++ show bal)
-- SOLUTION-END

-- - [ ] **c** Like `balanceOfT`, but record the line "audit NAME" right
-- after the user is found (use `record` and `lift`). Look at the log for a
-- user who does not exist: why is there no audit line?
auditedBalance :: Log -> String -> MaybeT IO Int
-- SOLUTION-BEGIN
auditedBalance ref name = do
  uid <- MaybeT (findUser ref name)
  lift (record ref ("audit " ++ name))
  acct <- MaybeT (findAccount ref uid)
  MaybeT (findBalance ref acct)
-- SOLUTION-END

-- - [ ] **d** Put a plain `Maybe` into `MaybeT m`, for any monad `m`. You
-- hold an `m (Maybe a)` after one `return`, so which of `lift` and the
-- constructor do you want?
liftMaybe :: Monad m => Maybe a -> MaybeT m a
-- SOLUTION-BEGIN
liftMaybe = MaybeT . return
-- SOLUTION-END

-- - [ ] **e** The user id arrives as text. Parse it with the pure
-- `parseInt` (lifted with your `liftMaybe`) and then look up the email with
-- `findEmail`. Bad text must not call `findEmail` at all.
emailByIdText :: Log -> String -> MaybeT IO String
-- SOLUTION-BEGIN
emailByIdText ref txt = do
  uid <- liftMaybe (parseInt txt)
  MaybeT (findEmail ref uid)
-- SOLUTION-END

-- - [ ] **f** Look up a user; if there is none, look up "guest" instead.
-- `MaybeT m` has an Alternative instance, so `<|>` does this. If the first
-- lookup works, the second must not run.
userOrGuest :: Log -> String -> MaybeT IO Int
-- SOLUTION-BEGIN
userOrGuest ref name = MaybeT (findUser ref name) <|> MaybeT (findUser ref "guest")
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: ExceptT
-- ---------------------------------------------------------------------

-- - [ ] **g** Fetch the balances of two accounts, in that order, as a pair.
-- Any lookup failure ends the block with its error.
bothBalances :: Log -> String -> String -> ExceptT String IO (Int, Int)
-- SOLUTION-BEGIN
bothBalances ref a b = do
  x <- ExceptT (balanceOf ref a)
  y <- ExceptT (balanceOf ref b)
  pure (x, y)
-- SOLUTION-END

-- Original (given): sign up a new user in three steps.
signupNested :: Log -> String -> String -> IO (Either String Int)
signupNested ref name email = do
  r1 <- checkName ref name
  case r1 of
    Left e -> pure (Left e)
    Right n -> do
      r2 <- checkEmail ref email
      case r2 of
        Left e -> pure (Left e)
        Right m -> saveUser ref n m

-- - [ ] **h** Collapse `signupNested` into `ExceptT String IO`. Same result
-- and same log.
signupT :: Log -> String -> String -> ExceptT String IO Int
-- SOLUTION-BEGIN
signupT ref name email = do
  n <- ExceptT (checkName ref name)
  m <- ExceptT (checkEmail ref email)
  ExceptT (saveUser ref n m)
-- SOLUTION-END

-- - [ ] **i** Reject an amount that is zero or negative with the error
-- "amount must be positive" BEFORE any lookup happens (use `when` and
-- `throwE`), then do `transferT`.
transferChecked :: Log -> String -> String -> Int -> ExceptT String IO String
-- SOLUTION-BEGIN
transferChecked ref from to amount = do
  when (amount <= 0) (throwE "amount must be positive")
  transferT ref from to amount
-- SOLUTION-END

-- - [ ] **j** The amount arrives as text. Turn the pure
-- `Either String Int` from `parseAmount` into an `ExceptT` step (find the
-- function in Control.Monad.Trans.Except, already imported), then do
-- `transferT`. Bad text must not touch any service.
transferFromText :: Log -> String -> String -> String -> ExceptT String IO String
-- SOLUTION-BEGIN
transferFromText ref from to txt = do
  amount <- except (parseAmount txt)
  transferT ref from to amount
-- SOLUTION-END

-- - [ ] **k** Try the transfer. If it fails, record "skipped: ERROR" and
-- succeed with the same text "skipped: ERROR" instead of failing. Look at
-- `catchE`'s type: what is its handler allowed to return?
transferOrSkip :: Log -> String -> String -> Int -> ExceptT String IO String
-- SOLUTION-BEGIN
transferOrSkip ref from to amount =
  catchE (transferT ref from to amount) handler
  where
    handler :: String -> ExceptT String IO String
    handler e = do
      lift (record ref ("skipped: " ++ e))
      pure ("skipped: " ++ e)
-- SOLUTION-END

data TransferError
  = NoSuchAccount String
  | NotEnoughFunds
  | OtherError String
  deriving (Show, Eq)

-- Given: turn a message into a structured error.
classify :: String -> TransferError
classify msg
  | msg == "insufficient funds" = NotEnoughFunds
  | "no such account: " `isPrefixOf` msg = NoSuchAccount (drop 17 msg)
  | otherwise = OtherError msg

-- - [ ] **l** Run `transferT` but with the error type `TransferError`,
-- using `classify`. One function from Control.Monad.Trans.Except changes
-- the error type of a whole block.
transferTyped :: Log -> String -> String -> Int -> ExceptT TransferError IO String
-- SOLUTION-BEGIN
transferTyped ref from to amount = withExceptT classify (transferT ref from to amount)
-- SOLUTION-END

-- - [ ] **m** Turn "no value" into an error with a message, for any
-- monad: run the MaybeT; Nothing becomes `Left` of the given error.
maybeToExcept :: Monad m => e -> MaybeT m a -> ExceptT e m a
-- SOLUTION-BEGIN
maybeToExcept e m = ExceptT (runMaybeT m >>= \r -> return (maybe (Left e) Right r))
-- SOLUTION-END

-- - [ ] **n** At the edge of the program, run the stack: do the transfer
-- and return "moved N" on success or "failed: ERROR" on failure, as a plain
-- `IO String`.
runTransfer :: Log -> String -> String -> Int -> IO String
-- SOLUTION-BEGIN
runTransfer ref from to amount =
  fmap (either ("failed: " ++) id) (runExceptT (transferT ref from to amount))
-- SOLUTION-END

-- MENTOR: Stacks as nesting of effects: ask the learner to expand `MaybeT IO Int` to its underlying type and match each `Nothing` branch in the nested original to what the MaybeT instance does. Ask for the type of `MaybeT (findUser ref name)`, and what `runMaybeT` of the whole block gives back.
-- MENTOR: `lift` or constructor: for each line of exercises c, e and h ask "what is the type of the thing in your hand?" and let that choose. Do not give the rule. Ask why `liftMaybe` is just the constructor and not `lift`.
-- MENTOR: Read the log in exercise c for a missing user: ask what ran, what did not, and why. The learner should say that effects before the failure stay done (IO cannot be undone) and later ones never start.
-- MENTOR: Exercises b and h: the tests check behaviour only. Read the code: no `case`, and no runMaybeT or runExceptT in the middle of a block (only at the edge). If the learner keeps a `case`, ask what the instance already does for them.
-- MENTOR: ExceptT versus MaybeT: ask what ExceptT keeps that MaybeT throws away, and how exercise m converts between them. Ask when `withExceptT` (exercise l) is needed, and what happens if two blocks with different error types are combined without it.
-- MENTOR: Exercise k: ask what the handler can and cannot change (the error type may differ, the result type may not). Ask where the log shows the failed transfer's earlier steps and why they are still there.

-- Test harness: run an action with a fresh log, return its result and the log.
runLogged :: (Log -> IO a) -> IO (a, [String])
runLogged act = do
  ref <- newIORef []
  r <- act ref
  logged <- readIORef ref
  pure (r, logged)

-- Passes when the original and the rewrite agree on result and log.
sameBehaviour :: (Eq a, Show a) => String -> IO (a, [String]) -> IO (a, [String]) -> Check
sameBehaviour label original rewritten =
  checkIO label (Right ()) $ do
    o <- original
    r <- rewritten
    pure (if o == r then Right () else Left (o, r))

okLog :: [String]
okLog = ["balanceOf ann", "balanceOf bob", "ensureFunds 30", "commit"]

tooMuchLog :: [String]
tooMuchLog = ["balanceOf ann", "balanceOf bob", "ensureFunds 500"]

main :: IO ()
main =
  runChecks "Set 10 / A_MaybeTExceptT"
    [ checkIO "worked example" (Just 50, ["findUser ann", "findAccount 1", "findBalance 100"]) (runLogged (\l -> runMaybeT (balanceOfT l "ann"))) -- check "worked example"
    , sameBehaviour "worked example (same as nested)" (runLogged (\l -> balanceOfNested l "cat")) (runLogged (\l -> runMaybeT (balanceOfT l "cat")))
    , checkIO "worked example (transfer)" (Right "moved 30", okLog) (runLogged (\l -> runExceptT (transferT l "ann" "bob" 30))) -- check "worked example (transfer)"
    , checkIO "a" (Just "ann@example.com", ["findUser ann", "findEmail 1"]) (runLogged (\l -> runMaybeT (userEmailT l "ann")))
    , checkIO "a (no email)" (Nothing, ["findUser bob", "findEmail 2"]) (runLogged (\l -> runMaybeT (userEmailT l "bob"))) -- check "a (no email)"
    , checkIO "a (no user)" (Nothing, ["findUser zed"]) (runLogged (\l -> runMaybeT (userEmailT l "zed"))) -- check "a (no user)"
    , checkIO "b" (Just "ann: 50", ["findUser ann", "findAccount 1", "findBalance 100"]) (runLogged (\l -> runMaybeT (accountSummaryT l "ann")))
    , checkIO "b (zero balance)" (Just "guest: 0", ["findUser guest", "findAccount 9", "findBalance 900"]) (runLogged (\l -> runMaybeT (accountSummaryT l "guest"))) -- check "b (zero balance)"
    , checkIO "b (no balance row)" (Nothing, ["findUser bob", "findAccount 2", "findBalance 200"]) (runLogged (\l -> runMaybeT (accountSummaryT l "bob"))) -- check "b (no balance row)"
    , checkIO "b (no account)" (Nothing, ["findUser cat", "findAccount 3"]) (runLogged (\l -> runMaybeT (accountSummaryT l "cat"))) -- check "b (no account)"
    , checkIO "b (no user)" (Nothing, ["findUser zed"]) (runLogged (\l -> runMaybeT (accountSummaryT l "zed"))) -- check "b (no user)"
    , sameBehaviour "b (same as nested)" (runLogged (\l -> accountSummaryNested l "ann")) (runLogged (\l -> runMaybeT (accountSummaryT l "ann")))
    , checkIO "c" (Just 50, ["findUser ann", "audit ann", "findAccount 1", "findBalance 100"]) (runLogged (\l -> runMaybeT (auditedBalance l "ann")))
    , checkIO "c (no user)" (Nothing, ["findUser zed"]) (runLogged (\l -> runMaybeT (auditedBalance l "zed"))) -- check "c (no user)"
    , checkIO "c (no account)" (Nothing, ["findUser cat", "audit cat", "findAccount 3"]) (runLogged (\l -> runMaybeT (auditedBalance l "cat"))) -- check "c (no account)"
    , check "d" (Just (3 :: Int)) (runIdentity (runMaybeT (liftMaybe (Just 3))))
    , check "d (nothing)" Nothing (runIdentity (runMaybeT (liftMaybe (Nothing :: Maybe Int))))
    , checkIO "e" (Just "ann@example.com", ["findEmail 1"]) (runLogged (\l -> runMaybeT (emailByIdText l "1")))
    , checkIO "e (bad text)" (Nothing, []) (runLogged (\l -> runMaybeT (emailByIdText l "x"))) -- check "e (bad text)"
    , checkIO "e (empty text)" (Nothing, []) (runLogged (\l -> runMaybeT (emailByIdText l ""))) -- check "e (empty text)"
    , checkIO "e (no email)" (Nothing, ["findEmail 2"]) (runLogged (\l -> runMaybeT (emailByIdText l "2"))) -- check "e (no email)"
    , checkIO "f" (Just 1, ["findUser ann"]) (runLogged (\l -> runMaybeT (userOrGuest l "ann")))
    , checkIO "f (guest)" (Just 9, ["findUser zed", "findUser guest"]) (runLogged (\l -> runMaybeT (userOrGuest l "zed"))) -- check "f (guest)"
    , checkIO "g" (Right (100, 20), ["balanceOf ann", "balanceOf bob"]) (runLogged (\l -> runExceptT (bothBalances l "ann" "bob")))
    , checkIO "g (first fails)" (Left "no such account: zed", ["balanceOf zed"]) (runLogged (\l -> runExceptT (bothBalances l "zed" "bob"))) -- check "g (first fails)"
    , checkIO "g (second fails)" (Left "no such account: zed", ["balanceOf ann", "balanceOf zed"]) (runLogged (\l -> runExceptT (bothBalances l "ann" "zed"))) -- check "g (second fails)"
    , checkIO "h" (Right 6, ["checkName ann", "checkEmail a@b", "saveUser ann"]) (runLogged (\l -> runExceptT (signupT l "ann" "a@b")))
    , checkIO "h (short name)" (Left "name too short", ["checkName ab"]) (runLogged (\l -> runExceptT (signupT l "ab" "a@b"))) -- check "h (short name)"
    , checkIO "h (reserved name)" (Left "name reserved", ["checkName admin"]) (runLogged (\l -> runExceptT (signupT l "admin" "a@b"))) -- check "h (reserved name)"
    , checkIO "h (bad email)" (Left "email invalid", ["checkName ann", "checkEmail nope"]) (runLogged (\l -> runExceptT (signupT l "ann" "nope"))) -- check "h (bad email)"
    , checkIO "h (save fails)" (Left "name taken", ["checkName taken", "checkEmail a@b", "saveUser taken"]) (runLogged (\l -> runExceptT (signupT l "taken" "a@b"))) -- check "h (save fails)"
    , sameBehaviour "h (same as nested)" (runLogged (\l -> signupNested l "ann" "nope")) (runLogged (\l -> runExceptT (signupT l "ann" "nope")))
    , checkIO "i" (Right "moved 30", okLog) (runLogged (\l -> runExceptT (transferChecked l "ann" "bob" 30)))
    , checkIO "i (zero)" (Left "amount must be positive", []) (runLogged (\l -> runExceptT (transferChecked l "ann" "bob" 0))) -- check "i (zero)"
    , checkIO "i (negative)" (Left "amount must be positive", []) (runLogged (\l -> runExceptT (transferChecked l "ann" "bob" (-5)))) -- check "i (negative)"
    , checkIO "i (insufficient)" (Left "insufficient funds", tooMuchLog) (runLogged (\l -> runExceptT (transferChecked l "ann" "bob" 500))) -- check "i (insufficient)"
    , checkIO "j" (Right "moved 30", okLog) (runLogged (\l -> runExceptT (transferFromText l "ann" "bob" "30")))
    , checkIO "j (bad text)" (Left "bad amount: x", []) (runLogged (\l -> runExceptT (transferFromText l "ann" "bob" "x"))) -- check "j (bad text)"
    , checkIO "j (empty text)" (Left "bad amount: ", []) (runLogged (\l -> runExceptT (transferFromText l "ann" "bob" ""))) -- check "j (empty text)"
    , checkIO "j (unknown account)" (Left "no such account: zed", ["balanceOf zed"]) (runLogged (\l -> runExceptT (transferFromText l "zed" "bob" "30"))) -- check "j (unknown account)"
    , checkIO "k" (Right "moved 30", okLog) (runLogged (\l -> runExceptT (transferOrSkip l "ann" "bob" 30)))
    , checkIO "k (skipped)" (Right "skipped: insufficient funds", tooMuchLog ++ ["skipped: insufficient funds"]) (runLogged (\l -> runExceptT (transferOrSkip l "ann" "bob" 500))) -- check "k (skipped)"
    , checkIO "l" (Right "moved 30", okLog) (runLogged (\l -> runExceptT (transferTyped l "ann" "bob" 30)))
    , checkIO "l (no account)" (Left (NoSuchAccount "zed"), ["balanceOf ann", "balanceOf zed"]) (runLogged (\l -> runExceptT (transferTyped l "ann" "zed" 30))) -- check "l (no account)"
    , checkIO "l (funds)" (Left NotEnoughFunds, tooMuchLog) (runLogged (\l -> runExceptT (transferTyped l "ann" "bob" 500))) -- check "l (funds)"
    , check "m" (Right (3 :: Int)) (runIdentity (runExceptT (maybeToExcept "gone" (MaybeT (Identity (Just 3))))))
    , check "m (nothing)" (Left "gone") (runIdentity (runExceptT (maybeToExcept "gone" (MaybeT (Identity (Nothing :: Maybe Int))))))
    , checkIO "n" ("moved 30", okLog) (runLogged (\l -> runTransfer l "ann" "bob" 30))
    , checkIO "n (failure)" ("failed: insufficient funds", tooMuchLog) (runLogged (\l -> runTransfer l "ann" "bob" 500)) -- check "n (failure)"
    , checkIO "n (unknown)" ("failed: no such account: zed", ["balanceOf zed"]) (runLogged (\l -> runTransfer l "zed" "bob" 30)) -- check "n (unknown)"
    ]

-- $> main
