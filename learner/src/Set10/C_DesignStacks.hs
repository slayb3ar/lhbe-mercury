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
getBalance = todo

-- - [ ] **b** Set the balance of an account. The account moves to the
-- FRONT of the list (add it if it is new). The State layer is one layer in.
setBalance :: String -> Int -> Bank ()
setBalance = todo

-- - [ ] **c** Fail with `OverLimit amount` if the amount is MORE than the
-- configured limit. The Reader layer is the outermost: no lift.
checkLimit :: Int -> Bank ()
checkLimit = todo

-- - [ ] **d** Withdraw from an account. In this order: log the line
-- "withdraw NAME AMOUNT"; check the limit; get the balance; fail with
-- `Insufficient name balance` if the balance is lower than the amount;
-- set the new balance. Look at the log of a failing withdrawal in the
-- tests: the log line is there, and the balances are not.
withdraw :: String -> Int -> Bank ()
withdraw = todo

-- - [ ] **e** Deposit into an account: log "deposit NAME AMOUNT", then add
-- the amount to the balance minus the configured fee. An unknown account
-- fails. There is no limit check for deposits.
deposit :: String -> Int -> Bank ()
deposit = todo

-- - [ ] **f** Transfer: withdraw from one account, then deposit into the
-- other. If the deposit fails, what do the results of the tests tell you
-- about the withdrawal's effect on the balances, and on the log?
transfer :: String -> String -> Int -> Bank ()
transfer = todo

-- - [ ] **g** Run a batch of transfers in order, stopping at the first
-- failure. Each triple is (from, to, amount).
runBatch :: [(String, String, Int)] -> Bank ()
runBatch = todo

-- ---------------------------------------------------------------------
-- Part 2: choose the stack from the run function's type
-- ---------------------------------------------------------------------

-- The type of `runParser` is fixed. A parser is a state (the remaining
-- input) that can fail. Which order of layers makes `runParser` return
-- `Maybe (a, String)`? Replace the placeholder synonym with that stack.
-- Note: the placeholder `Maybe` compiles, but is not enough.

-- - [ ] **h** Define `Parser`, the runner, and `item`, which consumes and
-- returns the first character, failing on empty input.
type Parser = Maybe -- replace with a transformer stack

runParser :: Parser a -> String -> Maybe (a, String)
runParser = todo

item :: Parser Char
item = todo

-- - [ ] **i** Consume one character, but only if it satisfies the
-- predicate; otherwise fail. Build it from `item`.
satisfy :: (Char -> Bool) -> Parser Char
satisfy = todo

-- - [ ] **j** Parse one or more digits as a number. Use `satisfy isDigit`
-- and `<|>` for "or else": `a <|> b` tries `a`, and if it fails tries `b`
-- from the SAME starting input. Why does this stack give you that for free?
-- Oversized decimal input must fail rather than wrap; use the supplied
-- decimalInt helper after collecting the digits.
number :: Parser Int
number = todo

-- Same job, different required shape: the failed parser still reports the
-- input it had consumed, `(Maybe a, String)`. Choose the other order.

-- - [ ] **k** Define `Parser2`, its runner, `item2` (as `item`) and
-- `twoItems2` (two items, as a pair). Run `twoItems2` on "a" and compare
-- the leftover input with what `item >> item` leaves in the first stack.
type Parser2 = Maybe -- replace with a transformer stack

runParser2 :: Parser2 a -> String -> (Maybe a, String)
runParser2 = todo

item2 :: Parser2 Char
item2 = todo

twoItems2 :: Parser2 (Char, Char)
twoItems2 = todo

-- Requirement: a job that can fail with a String, and writes log lines. The
-- log lines written BEFORE a failure must be kept.

-- - [ ] **l** Define `Job`, with `runJob :: Job a -> (Either String a, [String])`,
-- `jobLog` (append a line) and `jobFail` (stop with a reason).
type Job = Maybe -- replace with a transformer stack

runJob :: Job a -> (Either String a, [String])
runJob = todo

jobLog :: String -> Job ()
jobLog = todo

jobFail :: String -> Job a
jobFail = todo

-- The requirement changes: a failed job must throw its log away.
-- `runJob2` returns the log only on success.

-- - [ ] **m** Define `Job2` with `runJob2 :: Job2 a -> Either String (a, [String])`,
-- `jobLog2` and `jobFail2`. Which operation needs `lift` in l, and which
-- needs it here?
type Job2 = Maybe -- replace with a transformer stack

runJob2 :: Job2 a -> Either String (a, [String])
runJob2 = todo

jobLog2 :: String -> Job2 ()
jobLog2 = todo

jobFail2 :: String -> Job2 a
jobFail2 = todo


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
