-- | Set 10, Module B: ReaderT, StateT, WriterT and RWST
--
-- Reader, Writer and State from Set 9 each have a transformer version that
-- sits on top of any monad @m@:
--
-- > newtype ReaderT r m a = ReaderT (r -> m a)
-- > newtype StateT  s m a = StateT  (s -> m (a, s))
-- > newtype WriterT w m a = WriterT (m (a, w))
--
-- The plain versions are these with @Identity@ underneath:
-- @State s = StateT s Identity@, and likewise @Reader@ and @Writer@.
-- @RWST r w s m@ puts all three into ONE layer.
--
-- The order of the layers matters. The OUTERMOST layer is the one you
-- unwrap first (@runReaderT@ before @runStateT@ in a @ReaderT r (StateT s m)@).
-- An operation of an inner layer needs one @lift@ for every layer it has to
-- cross. @liftIO@ crosses all of them to reach IO.
--
-- The order also decides what survives a failure: compare
-- @StateT s (Either e)@ with @ExceptT e (State s)@. Exercises e and f let
-- you see the difference.
--
-- @RWST@ names clash with the separate Reader/State/Writer operations, so
-- its functions are used qualified as @RWS.ask@, @RWS.tell@ and so on.
module Set10.B_ReaderTStateT where

import Control.Monad (replicateM_, when)
import Control.Monad.IO.Class (liftIO)
import Control.Monad.Trans.Class (lift)
import Control.Monad.Trans.Except (ExceptT, runExceptT, throwE)
import Control.Monad.Trans.Reader (ReaderT, asks, local, runReaderT)
import qualified Control.Monad.Trans.RWS.Strict as RWS
import Control.Monad.Trans.State.Strict (State, StateT, get, modify, put, runState, runStateT)
import Control.Monad.Trans.Writer.Strict (Writer, WriterT, runWriter, runWriterT, tell)
import Data.IORef
import Lhbe.Check

data Config = Config
  { cfgStep :: Int
  , cfgLimit :: Int
  } deriving (Show, Eq)

type Log = IORef [String]

record :: Log -> String -> IO ()
record ref msg = modifyIORef ref (++ [msg])

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Stack: ReaderT on the outside, State Int inside it.
--
-- > ReaderT Config (State Int) Int
-- > runState (runReaderT tick cfg) 10   :: (Int, Int)
--
-- `asks` belongs to the outer layer, so it needs no lift. `modify` and
-- `get` belong to the State layer one step in: one `lift` each.
tick :: ReaderT Config (State Int) Int
tick = do
  n <- asks cfgStep
  lift (modify (+ n))
  lift get

-- ---------------------------------------------------------------------
-- Exercises: ReaderT over State
-- ---------------------------------------------------------------------

-- - [ ] **a** Add the configured step to the state, and return nothing.
addStep :: ReaderT Config (State Int) ()
-- SOLUTION-BEGIN
addStep = do
  n <- asks cfgStep
  lift (modify (+ n))
-- SOLUTION-END

-- - [ ] **b** Add the step `k` times (use your `addStep`). Look up
-- `replicateM_` on Hoogle; it is imported.
addSteps :: Int -> ReaderT Config (State Int) ()
-- SOLUTION-BEGIN
addSteps k = replicateM_ k addStep
-- SOLUTION-END

-- - [ ] **c** Add DOUBLE the configured step, once, by running `addStep`
-- with a changed config (use `local`). A step added afterwards must use
-- the normal step again.
doubleStep :: ReaderT Config (State Int) ()
-- SOLUTION-BEGIN
doubleStep = local (\c -> c { cfgStep = cfgStep c * 2 }) addStep
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: StateT over IO
-- ---------------------------------------------------------------------

-- - [ ] **d** Count the state down to 0. Each time, before decreasing it,
-- record the current number (as `show n`) in the log, using `lift` to reach
-- IO. Stop when the state is 0 (or below).
countdown :: Log -> StateT Int IO ()
-- SOLUTION-BEGIN
countdown ref = do
  n <- get
  when (n > 0) $ do
    lift (record ref (show n))
    put (n - 1)
    countdown ref
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: the order of layers
-- ---------------------------------------------------------------------

-- - [ ] **e** Add `n` to the state; then, if the state is above 10, fail
-- with "too big". Stack: `StateT Int (Either String)`: the state is the
-- OUTER layer, the failure is inside it. Run it with `runStateT`, and look
-- at what the result looks like when it fails.
incrementThenCheck :: Int -> StateT Int (Either String) ()
-- SOLUTION-BEGIN
incrementThenCheck n = do
  modify (+ n)
  s <- get
  when (s > 10) (lift (Left "too big"))
-- SOLUTION-END

-- - [ ] **f** The same behaviour with the layers swapped:
-- `ExceptT String (State Int)`. Now the failure is the OUTER layer. Compare
-- the results of e and f when the check fails: what happened to the state?
incrementThenCheckE :: Int -> ExceptT String (State Int) ()
-- SOLUTION-BEGIN
incrementThenCheckE n = do
  lift (modify (+ n))
  s <- lift get
  when (s > 10) (throwE "too big")
-- SOLUTION-END

-- - [ ] **g** In the stack `ExceptT String (State Int)` a failure does NOT
-- undo earlier state changes. Debit the balance (the state), but if the
-- amount is more than the balance, fail with "overdrawn" and leave the
-- balance exactly as it was.
debitAtomic :: Int -> ExceptT String (State Int) ()
-- SOLUTION-BEGIN
debitAtomic amount = do
  bal <- lift get
  when (amount > bal) (throwE "overdrawn")
  lift (put (bal - amount))
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: WriterT, and swapping its layer
-- ---------------------------------------------------------------------

-- - [ ] **h** Increase the state by one and log "was N", where N is the old
-- state. Stack: `StateT Int (Writer [String])`; `tell` belongs to the inner
-- layer.
incrementLogged :: StateT Int (Writer [String]) ()
-- SOLUTION-BEGIN
incrementLogged = do
  n <- get
  lift (tell ["was " ++ show n])
  put (n + 1)
-- SOLUTION-END

-- - [ ] **i** The same with the layers swapped: `WriterT [String] (State
-- Int)`. Which operations need `lift` now, and which no longer do? Compare
-- the shape of the result with exercise h.
incrementLoggedW :: WriterT [String] (State Int) ()
-- SOLUTION-BEGIN
incrementLoggedW = do
  n <- lift get
  tell ["was " ++ show n]
  lift (put (n + 1))
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: RWST, and unrolling it by hand
-- ---------------------------------------------------------------------

-- - [ ] **j** One step with all three effects in a single layer: read the
-- step from the config, log "added N", add N to the state, and return the
-- NEW state. Use the qualified `RWS.asks`, `RWS.tell`, `RWS.get` and
-- `RWS.put`. `runRWS` returns the result, the final state and the log (in
-- that order).
stepRWS :: RWS.RWS Config [String] Int Int
-- SOLUTION-BEGIN
stepRWS = do
  n <- RWS.asks cfgStep
  s <- RWS.get
  RWS.tell ["added " ++ show n]
  RWS.put (s + n)
  return (s + n)
-- SOLUTION-END

-- - [ ] **k** The same behaviour as exercise j, but in the explicit stack
-- `ReaderT Config (WriterT [String] (State Int))`. Count the layers each
-- operation has to cross: how many `lift`s does `get` need? `tell`?
stepStack :: ReaderT Config (WriterT [String] (State Int)) Int
-- SOLUTION-BEGIN
stepStack = do
  n <- asks cfgStep
  s <- lift (lift get)
  lift (tell ["added " ++ show n])
  lift (lift (put (s + n)))
  return (s + n)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: an application stack over IO
-- ---------------------------------------------------------------------

type App = ReaderT Config (StateT Int IO)

-- - [ ] **l** Run an App action: give it the config and the starting state;
-- get back, in IO, the result and the final state. Which layer do you
-- unwrap first?
runApp :: App a -> Config -> Int -> IO (a, Int)
-- SOLUTION-BEGIN
runApp app c s = runStateT (runReaderT app c) s
-- SOLUTION-END

-- - [ ] **m** Record a message in the log from inside an App action. Use
-- `liftIO` (imported). Why do you not need to count the layers here?
logApp :: Log -> String -> App ()
-- SOLUTION-BEGIN
logApp ref msg = liftIO (record ref msg)
-- SOLUTION-END

-- MENTOR: Order of layers: after exercises e and f, ask the learner to explain, with the two result shapes written out, why a failure loses the state in one stack and keeps it in the other. They should say it in terms of what each layer's run function returns (`Either String (a, s)` versus `(Either String a, s)`).
-- Pure State discarded by a failing result is not rollback of external
-- effects. IO, sent messages and database writes already performed remain;
-- real transactions and compensation require explicit backend mechanisms.
-- MENTOR: Exercise g: ask which stack gives "all or nothing" for free and what it costs in the other stack. Trap: learners modify first and check second in the ExceptT-over-State stack; the test catches it, so ask them to read the failing result and say why the balance is wrong.
-- MENTOR: Counting lifts (exercises h, i, k): ask the learner to write the type of each operation (`get`, `tell`, `asks`) and the stack, and count the layers between them. Ask what the compiler's complaint looks like when a lift is missing or extra, and what part of the message tells you which layer it expected.
-- MENTOR: Exercise j versus k: ask which one they would write in production and why, and what RWST gives up (separate layers cannot be reordered or reused independently). Ask where the result tuple order (result, state, log) comes from.
-- MENTOR: Exercise l: ask the learner to say the expansion of `App a` and to read off the unwrapping order from the type. Exercise m: ask what `liftIO` does that `lift` does not, and what constraint it needs on the stack.
-- MENTOR: Ask for the type of `runReaderT tick cfg` and then of `runState` applied to that, piece by piece, as in Set 1. Wrong guesses are valuable here; do not correct them, ask them to check in GHCi.

-- Test harness.
runLogged :: (Log -> IO a) -> IO (a, [String])
runLogged act = do
  ref <- newIORef []
  r <- act ref
  logged <- readIORef ref
  pure (r, logged)

cfg :: Config
cfg = Config 5 100

appDemo :: App Int
appDemo = do
  n <- asks cfgStep
  lift (modify (+ n))
  lift get

main :: IO ()
main =
  runChecks "Set 10 / B_ReaderTStateT"
    [ check "worked example" (15, 15) (runState (runReaderT tick cfg) 10)
    , check "a" ((), 15) (runState (runReaderT addStep cfg) 10)
    , check "a (other step)" ((), 12) (runState (runReaderT addStep (Config 2 100)) 10)
    , check "b" ((), 15) (runState (runReaderT (addSteps 3) cfg) 0)
    , check "b (zero times)" ((), 7) (runState (runReaderT (addSteps 0) cfg) 7)
    , check "c" ((), 10) (runState (runReaderT doubleStep cfg) 0)
    , check "c (restored afterwards)" ((), 15) (runState (runReaderT (doubleStep >> addStep) cfg) 0)
    , checkIO "d" (((), 0), ["3", "2", "1"]) (runLogged (\l -> runStateT (countdown l) 3))
    , checkIO "d (already zero)" (((), 0), []) (runLogged (\l -> runStateT (countdown l) 0)) -- check "d (already zero)"
    , check "e" (Right ((), 8)) (runStateT (incrementThenCheck 3) 5)
    , check "e (exactly ten)" (Right ((), 10)) (runStateT (incrementThenCheck 5) 5)
    , check "e (fails)" (Left "too big") (runStateT (incrementThenCheck 10) 5)
    , check "f" (Right (), 8) (runState (runExceptT (incrementThenCheckE 3)) 5)
    , check "f (exactly ten)" (Right (), 10) (runState (runExceptT (incrementThenCheckE 5)) 5)
    , check "f (fails, state kept)" (Left "too big", 15) (runState (runExceptT (incrementThenCheckE 10)) 5)
    , check "g" (Right (), 70) (runState (runExceptT (debitAtomic 30)) 100)
    , check "g (exact)" (Right (), 0) (runState (runExceptT (debitAtomic 100)) 100)
    , check "g (overdrawn, balance unchanged)" (Left "overdrawn", 100) (runState (runExceptT (debitAtomic 150)) 100)
    , check "h" (((), 6), ["was 5"]) (runWriter (runStateT incrementLogged 5))
    , check "h (twice)" (((), 7), ["was 5", "was 6"]) (runWriter (runStateT (incrementLogged >> incrementLogged) 5))
    , check "i" (((), ["was 5"]), 6) (runState (runWriterT incrementLoggedW) 5)
    , check "i (twice)" (((), ["was 5", "was 6"]), 7) (runState (runWriterT (incrementLoggedW >> incrementLoggedW)) 5)
    , check "j" (15, 15, ["added 5"]) (RWS.runRWS stepRWS cfg 10)
    , check "j (twice)" (20, 20, ["added 5", "added 5"]) (RWS.runRWS (stepRWS >> stepRWS) cfg 10)
    , check "k" ((15, ["added 5"]), 15) (runState (runWriterT (runReaderT stepStack cfg)) 10)
    , check "k (twice)" ((20, ["added 5", "added 5"]), 20) (runState (runWriterT (runReaderT (stepStack >> stepStack) cfg)) 10)
    , checkIO "l" (6, 6) (runApp appDemo cfg 1)
    , checkIO "l (pure)" ('x', 7) (runApp (pure 'x') cfg 7) -- check "l (pure)"
    , checkIO "m" (((), 0), ["hi", "there"]) (runLogged (\l -> runApp (logApp l "hi" >> logApp l "there") cfg 0))
    ]

-- $> main
