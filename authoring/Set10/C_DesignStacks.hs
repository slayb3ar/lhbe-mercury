-- | Set 10, Module C: Designing with stacks
--
-- To design a stack, list what the program must do and match each
-- requirement to an effect:
--
-- > read-only settings        ReaderT
-- > values that change        StateT
-- > stop with a reason        ExceptT
-- > output to collect         WriterT
-- > real I/O                  IO at the bottom, reached with liftIO
--
-- Then choose the ORDER. Ask what must survive a failure. The type of the
-- run function answers it: @Either e (a, s)@ means the state is lost on
-- failure; @(Either e a, w)@ means the log is kept.
--
-- Operations from deep layers need several @lift@s. Wrap them once in small
-- named helpers, so the rest of the program does not mention layers.
--
-- Part 1: a stack is given, and you write operations in it. Part 2: only the
-- run function's type is given, and you choose the stack. The tests use
-- nothing but the run function and your own functions, so any stack with the
-- right shape passes.
module Set10.C_DesignStacks where

import Control.Applicative (empty, (<|>))
import Control.Monad (when)
import Control.Monad.Trans.Class (lift)
import Control.Monad.Trans.Except (ExceptT, runExceptT, throwE)
import Control.Monad.Trans.Maybe (MaybeT (..))
import Control.Monad.Trans.Reader (ReaderT, asks, runReaderT)
import Control.Monad.Trans.State.Strict (State, StateT (..), get, modify, put, runState)
import Control.Monad.Trans.Writer.Strict (Writer, WriterT (..), runWriter, tell)
import Data.Char (isDigit)
import Lhbe.Parse (decimalInt)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you): a bank-transfer batch
-- ---------------------------------------------------------------------

-- Requirements, and the layer that gives each one:
--
-- > read the limit and the fee, never change them      ReaderT Config
-- > balances change as transfers happen                StateT Balances
-- > a bad transfer stops the batch, with a reason      ExceptT BankError
-- > audit lines kept even when a transfer fails        Writer [String]
--
-- The Writer is innermost, below the ExceptT, so the log survives a failure.
-- The StateT is above the ExceptT, so the balances do NOT: a failed batch
-- gives back an error and no balances.

data Config = Config {cfgLimit :: Int, cfgFee :: Int} deriving (Show, Eq)

type Balances = [(String, Int)]

data BankError
  = UnknownAccount String
  | OverLimit Int
  | Insufficient String Int
  deriving (Show, Eq)

type Bank = ReaderT Config (StateT Balances (ExceptT BankError (Writer [String])))

-- Unwrap from the outside in: Reader, State, Except, Writer.
runBank :: Bank a -> Config -> Balances -> (Either BankError (a, Balances), [String])
runBank m c s = runWriter (runExceptT (runStateT (runReaderT m c) s))

-- One lift per layer crossed. Writer is three layers in; ExceptT is two.
logLine :: String -> Bank ()
logLine msg = lift (lift (lift (tell [msg])))

failWith :: BankError -> Bank a
failWith e = lift (lift (throwE e))

getBalances :: Bank Balances
getBalances = lift get

-- ---------------------------------------------------------------------
-- Part 1: write operations in the given stack
-- ---------------------------------------------------------------------

-- - [ ] **a** The balance of one account. An unknown account fails with
-- `UnknownAccount name`. Use `getBalances` and `failWith`; no `lift`.
getBalance :: String -> Bank Int
-- SOLUTION-BEGIN
getBalance name = do
  bs <- getBalances
  case lookup name bs of
    Nothing -> failWith (UnknownAccount name)
    Just b -> return b
-- SOLUTION-END

-- - [ ] **b** Set the balance of an account. The account moves to the
-- FRONT of the list (add it if it is new). The State layer is one layer in.
setBalance :: String -> Int -> Bank ()
-- SOLUTION-BEGIN
setBalance name amount =
  lift (modify (\bs -> (name, amount) : filter (\(n, _) -> n /= name) bs))
-- SOLUTION-END

-- - [ ] **c** Fail with `OverLimit amount` if the amount is MORE than the
-- configured limit. The Reader layer is the outermost: no lift.
checkLimit :: Int -> Bank ()
-- SOLUTION-BEGIN
checkLimit amount = do
  limit <- asks cfgLimit
  when (amount > limit) (failWith (OverLimit amount))
-- SOLUTION-END

-- - [ ] **d** Withdraw from an account. In this order: log the line
-- "withdraw NAME AMOUNT"; check the limit; get the balance; fail with
-- `Insufficient name balance` if the balance is lower than the amount;
-- set the new balance. Look at the log of a failing withdrawal in the
-- tests: the log line is there, and the balances are not.
withdraw :: String -> Int -> Bank ()
-- SOLUTION-BEGIN
withdraw name amount = do
  logLine ("withdraw " ++ name ++ " " ++ show amount)
  checkLimit amount
  b <- getBalance name
  when (b < amount) (failWith (Insufficient name b))
  setBalance name (b - amount)
-- SOLUTION-END

-- - [ ] **e** Deposit into an account: log "deposit NAME AMOUNT", then add
-- the amount to the balance minus the configured fee. An unknown account
-- fails. There is no limit check for deposits.
deposit :: String -> Int -> Bank ()
-- SOLUTION-BEGIN
deposit name amount = do
  logLine ("deposit " ++ name ++ " " ++ show amount)
  fee <- asks cfgFee
  b <- getBalance name
  setBalance name (b + amount - fee)
-- SOLUTION-END

-- - [ ] **f** Transfer: withdraw from one account, then deposit into the
-- other. If the deposit fails, what do the results of the tests tell you
-- about the withdrawal's effect on the balances, and on the log?
transfer :: String -> String -> Int -> Bank ()
-- SOLUTION-BEGIN
transfer from to amount = do
  withdraw from amount
  deposit to amount
-- SOLUTION-END

-- - [ ] **g** Run a batch of transfers in order, stopping at the first
-- failure. Each triple is (from, to, amount).
runBatch :: [(String, String, Int)] -> Bank ()
-- SOLUTION-BEGIN
runBatch = mapM_ (\(from, to, amount) -> transfer from to amount)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Part 2: choose the stack from the run function's type
-- ---------------------------------------------------------------------

-- The type of `runParser` is fixed. A parser is a state (the remaining
-- input) that can fail. Which order of layers makes `runParser` return
-- `Maybe (a, String)`? Replace the placeholder synonym with that stack.
-- Note: the placeholder `Maybe` compiles, but is not enough.

-- - [ ] **h** Define `Parser`, the runner, and `item`, which consumes and
-- returns the first character, failing on empty input.
-- SOLUTION-BEGIN stub: type Parser = Maybe -- replace with a transformer stack\n\nrunParser :: Parser a -> String -> Maybe (a, String)\nrunParser = todo\n\nitem :: Parser Char\nitem = todo
type Parser = StateT String Maybe

runParser :: Parser a -> String -> Maybe (a, String)
runParser = runStateT

item :: Parser Char
item = do
  s <- get
  case s of
    [] -> lift Nothing
    (c : cs) -> put cs >> return c
-- SOLUTION-END

-- - [ ] **i** Consume one character, but only if it satisfies the
-- predicate; otherwise fail. Build it from `item`.
satisfy :: (Char -> Bool) -> Parser Char
-- SOLUTION-BEGIN
satisfy p = do
  c <- item
  if p c then return c else lift Nothing
-- SOLUTION-END

-- - [ ] **j** Parse one or more digits as a number. Use `satisfy isDigit`
-- and `<|>` for "or else": `a <|> b` tries `a`, and if it fails tries `b`
-- from the SAME starting input. Why does this stack give you that for free?
-- Oversized decimal input must fail rather than wrap; use the supplied
-- decimalInt helper after collecting the digits.
number :: Parser Int
-- SOLUTION-BEGIN
number = do
  d <- satisfy isDigit
  ds <- manyDigits
  case decimalInt (d : ds) of
    Nothing -> empty
    Just n -> return n

manyDigits :: Parser String
manyDigits = digitThenMore <|> return []
  where
    digitThenMore = do
      d <- satisfy isDigit
      ds <- manyDigits
      return (d : ds)
-- SOLUTION-END

-- Same job, different required shape: the failed parser still reports the
-- input it had consumed, `(Maybe a, String)`. Choose the other order.

-- - [ ] **k** Define `Parser2`, its runner, `item2` (as `item`) and
-- `twoItems2` (two items, as a pair). Run `twoItems2` on "a" and compare
-- the leftover input with what `item >> item` leaves in the first stack.
-- SOLUTION-BEGIN stub: type Parser2 = Maybe -- replace with a transformer stack\n\nrunParser2 :: Parser2 a -> String -> (Maybe a, String)\nrunParser2 = todo\n\nitem2 :: Parser2 Char\nitem2 = todo\n\ntwoItems2 :: Parser2 (Char, Char)\ntwoItems2 = todo
type Parser2 = MaybeT (State String)

runParser2 :: Parser2 a -> String -> (Maybe a, String)
runParser2 p s = runState (runMaybeT p) s

item2 :: Parser2 Char
item2 = do
  s <- lift get
  case s of
    [] -> MaybeT (return Nothing)
    (c : cs) -> lift (put cs) >> return c

twoItems2 :: Parser2 (Char, Char)
twoItems2 = do
  a <- item2
  b <- item2
  return (a, b)
-- SOLUTION-END

-- Requirement: a job that can fail with a String, and writes log lines. The
-- log lines written BEFORE a failure must be kept.

-- - [ ] **l** Define `Job`, with `runJob :: Job a -> (Either String a, [String])`,
-- `jobLog` (append a line) and `jobFail` (stop with a reason).
-- SOLUTION-BEGIN stub: type Job = Maybe -- replace with a transformer stack\n\nrunJob :: Job a -> (Either String a, [String])\nrunJob = todo\n\njobLog :: String -> Job ()\njobLog = todo\n\njobFail :: String -> Job a\njobFail = todo
type Job = ExceptT String (Writer [String])

runJob :: Job a -> (Either String a, [String])
runJob job = runWriter (runExceptT job)

jobLog :: String -> Job ()
jobLog msg = lift (tell [msg])

jobFail :: String -> Job a
jobFail = throwE
-- SOLUTION-END

-- The requirement changes: a failed job must throw its log away.
-- `runJob2` returns the log only on success.

-- - [ ] **m** Define `Job2` with `runJob2 :: Job2 a -> Either String (a, [String])`,
-- `jobLog2` and `jobFail2`. Which operation needs `lift` in l, and which
-- needs it here?
-- SOLUTION-BEGIN stub: type Job2 = Maybe -- replace with a transformer stack\n\nrunJob2 :: Job2 a -> Either String (a, [String])\nrunJob2 = todo\n\njobLog2 :: String -> Job2 ()\njobLog2 = todo\n\njobFail2 :: String -> Job2 a\njobFail2 = todo
type Job2 = WriterT [String] (Either String)

runJob2 :: Job2 a -> Either String (a, [String])
runJob2 = runWriterT

jobLog2 :: String -> Job2 ()
jobLog2 msg = tell [msg]

jobFail2 :: String -> Job2 a
jobFail2 msg = lift (Left msg)
-- SOLUTION-END

-- MENTOR: Choosing the stack: for each layer in the worked example, ask the learner to point at the requirement that needs it. Then ask what happens to the result type of `runBank` if the Writer were the outermost layer, and where a failed transfer's log would go. Let them write the type down and check it in GHCi.
-- MENTOR: What survives a failure: ask for the three result shapes (bank, job, job2) and which of state or log each keeps on failure. Ask whether the bank should really lose all balances when one transfer in a batch fails, and what requirement would change the stack. Do not give a design.
-- MENTOR: Helpers: ask why logLine and failWith exist instead of writing lifts at every use. Ask what has to change in them (and only them) if a layer is added to the stack.
-- MENTOR: Part 2 (h to m): ask the learner to read the runner's signature and derive the stack layer by layer from it, saying which function unwraps which layer. The `Maybe` placeholder compiling is the point: ask why it is not an answer. Ask how this connects to the parsers in Set 6.
-- MENTOR: Exercises h to k: ask which stack gives `a <|> b` its "start again from the same input" behaviour and why (what the failing branch does to the state). Ask which one a real parser library would want, and why.
-- MENTOR: Wrap-up: ask when a stack is too big for the problem, and what the learner would do in this program instead of adding a fifth layer. Accept any reasoned answer.

-- Test harness.
cfg :: Config
cfg = Config 100 1

balances0 :: Balances
balances0 = [("ann", 100), ("bob", 20)]

main :: IO ()
main =
  runChecks "Set 10 / C_DesignStacks"
    [ check "worked example" (Right ((), balances0), ["hi"]) (runBank (logLine "hi") cfg balances0)
    , check "worked example (failure keeps log)" (Left (OverLimit 1), ["a"]) (runBank (logLine "a" >> failWith (OverLimit 1) >> logLine "b") cfg balances0)
    , check "a" (Right (100, balances0), []) (runBank (getBalance "ann") cfg balances0)
    , check "a (second)" (Right (20, balances0), []) (runBank (getBalance "bob") cfg balances0)
    , check "a (unknown)" (Left (UnknownAccount "zed"), []) (runBank (getBalance "zed") cfg balances0)
    , check "b" (Right ((), [("bob", 5), ("ann", 100)]), []) (runBank (setBalance "bob" 5) cfg balances0)
    , check "b (new account)" (Right ((), [("cat", 1), ("ann", 100), ("bob", 20)]), []) (runBank (setBalance "cat" 1) cfg balances0)
    , check "b (already first)" (Right ((), [("ann", 7), ("bob", 20)]), []) (runBank (setBalance "ann" 7) cfg balances0)
    , check "c" (Right ((), balances0), []) (runBank (checkLimit 100) cfg balances0)
    , check "c (over)" (Left (OverLimit 101), []) (runBank (checkLimit 101) cfg balances0)
    , check "c (other limit)" (Left (OverLimit 6), []) (runBank (checkLimit 6) (Config 5 1) balances0)
    , check "d" (Right ((), [("ann", 70), ("bob", 20)]), ["withdraw ann 30"]) (runBank (withdraw "ann" 30) cfg balances0)
    , check "d (moves to front)" (Right ((), [("bob", 15), ("ann", 100)]), ["withdraw bob 5"]) (runBank (withdraw "bob" 5) cfg balances0)
    , check "d (exact balance)" (Right ((), [("bob", 0), ("ann", 100)]), ["withdraw bob 20"]) (runBank (withdraw "bob" 20) cfg balances0)
    , check "d (insufficient)" (Left (Insufficient "bob" 20), ["withdraw bob 50"]) (runBank (withdraw "bob" 50) cfg balances0)
    , check "d (over limit)" (Left (OverLimit 500), ["withdraw ann 500"]) (runBank (withdraw "ann" 500) cfg balances0)
    , check "d (unknown)" (Left (UnknownAccount "zed"), ["withdraw zed 5"]) (runBank (withdraw "zed" 5) cfg balances0)
    , check "e" (Right ((), [("ann", 149), ("bob", 20)]), ["deposit ann 50"]) (runBank (deposit "ann" 50) cfg balances0)
    , check "e (other fee)" (Right ((), [("bob", 25), ("ann", 100)]), ["deposit bob 5"]) (runBank (deposit "bob" 5) (Config 100 0) balances0)
    , check "e (unknown)" (Left (UnknownAccount "zed"), ["deposit zed 50"]) (runBank (deposit "zed" 50) cfg balances0)
    , check "e (no limit on deposits)" (Right ((), [("ann", 1099), ("bob", 20)]), ["deposit ann 1000"]) (runBank (deposit "ann" 1000) cfg balances0)
    , check "f" (Right ((), [("bob", 49), ("ann", 70)]), ["withdraw ann 30", "deposit bob 30"]) (runBank (transfer "ann" "bob" 30) cfg balances0)
    , check "f (deposit fails)" (Left (UnknownAccount "zed"), ["withdraw ann 30", "deposit zed 30"]) (runBank (transfer "ann" "zed" 30) cfg balances0)
    , check "f (withdraw fails)" (Left (Insufficient "bob" 20), ["withdraw bob 50"]) (runBank (transfer "bob" "ann" 50) cfg balances0)
    , check "g" (Right ((), [("ann", 79), ("bob", 39)]), ["withdraw ann 30", "deposit bob 30", "withdraw bob 10", "deposit ann 10"]) (runBank (runBatch [("ann", "bob", 30), ("bob", "ann", 10)]) cfg balances0)
    , check "g (second fails)" (Left (OverLimit 1000), ["withdraw ann 30", "deposit bob 30", "withdraw bob 1000"]) (runBank (runBatch [("ann", "bob", 30), ("bob", "ann", 1000), ("ann", "bob", 1)]) cfg balances0)
    , check "g (empty)" (Right ((), balances0), []) (runBank (runBatch []) cfg balances0)
    , check "h" (Just ('a', "bc")) (runParser item "abc")
    , check "h (empty)" Nothing (runParser item "")
    , check "i" (Just ('7', "x")) (runParser (satisfy isDigit) "7x")
    , check "i (no match)" Nothing (runParser (satisfy isDigit) "x7")
    , check "i (empty)" Nothing (runParser (satisfy isDigit) "")
    , check "j" (Just (123, "abc")) (runParser number "123abc")
    , check "j (single digit)" (Just (7, "")) (runParser number "7")
    , check "j (no digits)" Nothing (runParser number "abc")
    , check "j (empty)" Nothing (runParser number "")
    , check "k" (Just 'a', "bc") (runParser2 item2 "abc")
    , check "k (empty)" (Nothing, "") (runParser2 item2 "")
    , check "k (two items)" (Just ('a', 'b'), "") (runParser2 twoItems2 "ab")
    , check "k (second item missing, input consumed)" (Nothing, "") (runParser2 twoItems2 "a")
    , check "l (success)" (Right (3 :: Int), ["a"]) (runJob (jobLog "a" >> pure 3))
    , check "l" (Left "boom", ["a"]) (runJob (jobLog "a" >> jobFail "boom" >> jobLog "b"))
    , check "m (success)" (Right (3 :: Int, ["a"])) (runJob2 (jobLog2 "a" >> pure 3))
    , check "m" (Left "boom") (runJob2 (jobLog2 "a" >> jobFail2 "boom" >> jobLog2 "b"))
    ]

-- $> main
