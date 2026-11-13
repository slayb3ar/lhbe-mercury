-- | Set 9, Module D: Reader, Writer and State
--
-- Three small monads, each one idea, each a newtype around a function or a
-- pair. You will write the instances yourself.
--
-- > newtype MyReader r a = MyReader (r -> a)         -- read a shared value
-- > newtype MyWriter w a = MyWriter (a, w)           -- also produce output
-- > newtype MyState s a  = MyState (s -> (a, s))     -- read and update a value
--
-- /Reader/: every step can read the same environment @r@ (a config, say),
-- but nobody can change it. /Writer/: every step may append to an output
-- @w@ (a log); the outputs are combined with @<>@, so @w@ must be a
-- @Monoid@. /State/: every step receives the current state and returns a
-- new one, which the next step receives.
--
-- A @do@ block in any of them looks the same as in @Maybe@. The monad
-- hides the plumbing: passing the config down, collecting the log, threading
-- the state. Write each instance in the order Functor, Applicative, Monad
-- and let the types guide you.
--
-- These types are named My... to avoid clashing with the library versions
-- you will meet in Set 10.
module Set09.D_ReaderWriterState where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you): Reader
-- ---------------------------------------------------------------------

data Config = Config
  { cfgName :: String
  , cfgVerbose :: Bool
  , cfgRetries :: Int
  } deriving (Show, Eq)

newtype MyReader r a = MyReader { runMyReader :: r -> a }

-- Functor: run the function, then apply f to its result.
instance Functor (MyReader r) where
  fmap f (MyReader g) = MyReader (\r -> f (g r))

-- Applicative: give the SAME environment to both sides.
instance Applicative (MyReader r) where
  pure a = MyReader (\_ -> a)
  MyReader f <*> MyReader g = MyReader (\r -> f r (g r))

-- Monad: run the first, feed its result to the next step, and give that
-- step the same environment too.
instance Monad (MyReader r) where
  MyReader g >>= f = MyReader (\r -> runMyReader (f (g r)) r)

ask :: MyReader r r
ask = MyReader (\r -> r)

asks :: (r -> a) -> MyReader r a
asks f = MyReader f

greeting :: MyReader Config String
greeting = do
  name <- asks cfgName
  return ("Hello, " ++ name)

-- ---------------------------------------------------------------------
-- Exercises: Reader
-- ---------------------------------------------------------------------

-- - [ ] **a** Read two fields: "NAME: N retries", for example
-- "ann: 3 retries".
summary :: MyReader Config String
-- SOLUTION-BEGIN
summary = do
  name <- asks cfgName
  n <- asks cfgRetries
  return (name ++ ": " ++ show n ++ " retries")
-- SOLUTION-END

-- - [ ] **b** Run a Reader computation with a modified environment. The
-- change must only be visible INSIDE the computation you pass in, not to
-- steps that come after it. Write it with the constructor, not with do.
withLocal :: (r -> r) -> MyReader r a -> MyReader r a
-- SOLUTION-BEGIN
withLocal f (MyReader g) = MyReader (\r -> g (f r))
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: Writer
-- ---------------------------------------------------------------------

newtype MyWriter w a = MyWriter { runMyWriter :: (a, w) }

-- - [ ] **c** Functor for MyWriter: change the value, keep the output.
-- SOLUTION-BEGIN stub: instance Functor (MyWriter w) where\n  fmap = todo
instance Functor (MyWriter w) where
  fmap f (MyWriter (a, w)) = MyWriter (f a, w)
-- SOLUTION-END

-- - [ ] **d** Applicative for MyWriter. `pure` produces no output. `<*>`
-- combines the outputs, left side first. What do you need to know about
-- `w` for both of those? (GHC will tell you if you leave it out.)
-- SOLUTION-BEGIN stub: instance Monoid w => Applicative (MyWriter w) where\n  pure = todo\n  (<*>) = todo
instance Monoid w => Applicative (MyWriter w) where
  pure a = MyWriter (a, mempty)
  MyWriter (f, w1) <*> MyWriter (a, w2) = MyWriter (f a, w1 <> w2)
-- SOLUTION-END

-- - [ ] **e** Monad for MyWriter. The output of the first step comes before
-- the output of the step it chooses.
-- SOLUTION-BEGIN stub: instance Monoid w => Monad (MyWriter w) where\n  (>>=) = todo
instance Monoid w => Monad (MyWriter w) where
  MyWriter (a, w1) >>= f = case f a of
    MyWriter (b, w2) -> MyWriter (b, w1 <> w2)
-- SOLUTION-END

-- - [ ] **f** Append to the output and produce nothing else.
tell :: w -> MyWriter w ()
-- SOLUTION-BEGIN
tell w = MyWriter ((), w)
-- SOLUTION-END

-- - [ ] **g** Factorial with a log: one line per call, written after the
-- recursive call returns, as "fact N = V". For example `factorialLog 2`
-- gives the value 2 and the log
-- ["fact 0 = 1", "fact 1 = 1", "fact 2 = 2"].
factorialLog :: Int -> MyWriter [String] Int
-- SOLUTION-BEGIN
factorialLog 0 = do
  tell ["fact 0 = 1"]
  return 1
factorialLog n = do
  r <- factorialLog (n - 1)
  let v = n * r
  tell ["fact " ++ show n ++ " = " ++ show v]
  return v
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: State
-- ---------------------------------------------------------------------

newtype MyState s a = MyState { runMyState :: s -> (a, s) }

-- - [ ] **h** Functor for MyState: change the value, pass the state along
-- unchanged.
-- SOLUTION-BEGIN stub: instance Functor (MyState s) where\n  fmap = todo
instance Functor (MyState s) where
  fmap f (MyState g) = MyState (\s -> case g s of (a, s') -> (f a, s'))
-- SOLUTION-END

-- - [ ] **i** Applicative for MyState. The function side runs first and its
-- resulting state goes to the argument side. If both sides received the
-- original state, `(,) <$> next <*> next` would give the same number twice.
-- SOLUTION-BEGIN stub: instance Applicative (MyState s) where\n  pure = todo\n  (<*>) = todo
instance Applicative (MyState s) where
  pure a = MyState (\s -> (a, s))
  MyState mf <*> MyState ma =
    MyState (\s -> case mf s of (f, s1) -> case ma s1 of (a, s2) -> (f a, s2))
-- SOLUTION-END

-- - [ ] **j** Monad for MyState: run the first step, then run the step it
-- chooses with the state the first step left behind.
-- SOLUTION-BEGIN stub: instance Monad (MyState s) where\n  (>>=) = todo
instance Monad (MyState s) where
  MyState m >>= f = MyState (\s -> case m s of (a, s1) -> runMyState (f a) s1)
-- SOLUTION-END

-- - [ ] **k** The three basic State operations: `getS` returns the state
-- as the value, `putS` replaces the state, `modifyS` changes it with a
-- function.
-- SOLUTION-BEGIN stub: getS :: MyState s s\ngetS = todo\n\nputS :: s -> MyState s ()\nputS = todo\n\nmodifyS :: (s -> s) -> MyState s ()\nmodifyS = todo
getS :: MyState s s
getS = MyState (\s -> (s, s))

putS :: s -> MyState s ()
putS s = MyState (\_ -> ((), s))

modifyS :: (s -> s) -> MyState s ()
modifyS f = MyState (\s -> ((), f s))
-- SOLUTION-END

-- - [ ] **l** A counter: return the current number and increase the state
-- by one. Use `getS` and `putS` in a `do` block.
fresh :: MyState Int Int
-- SOLUTION-BEGIN
fresh = do
  n <- getS
  putS (n + 1)
  return n
-- SOLUTION-END

-- - [ ] **m** Label every string with a fresh number: "1:a", "2:b", ... in
-- order, starting from the current counter. Use `fresh` for each element.
-- Hoogle for a function that runs a monadic function over a list and
-- collects the results (its name starts with `m`).
labelAll :: [String] -> MyState Int [String]
-- SOLUTION-BEGIN
labelAll = mapM (\s -> fresh >>= \n -> return (show n ++ ":" ++ s))
-- SOLUTION-END

-- - [ ] **n** Withdraw from a balance kept in the state. If the balance
-- covers the amount, subtract it and return True. Otherwise leave the
-- balance alone and return False.
withdraw :: Int -> MyState Int Bool
-- SOLUTION-BEGIN
withdraw amount = do
  balance <- getS
  if amount <= balance
    then putS (balance - amount) >> return True
    else return False
-- SOLUTION-END

-- MENTOR: One idea per monad: ask the learner for one sentence each on what Reader, Writer and State add, and what plumbing they hide. Then ask them to write factorialLog (or labelAll) once with explicit arguments and results by hand, and compare. They should see which parts the monad removed.
-- MENTOR: Reader vs State: ask what `local` (exercise b) can do that a plain `put` cannot, and why Reader's environment cannot be changed by a later step. Ask them to say each type as a function (r -> a, (a, w), s -> (a, s)).
-- MENTOR: Writer: ask where `mempty` and `<>` were needed and why the type must be a Monoid. Ask what would change if `w1 <> w2` were flipped to `w2 <> w1` in the instance, and which test shows it.
-- MENTOR: State threading: ask the learner to explain, from the type of `<*>` alone, why the argument side must get the state the function side produced. Ask what the `(,) <$> next <*> next` test would print in a wrong implementation.
-- MENTOR: Exercise m: ask which instance `mapM` uses for MyState, where the state flows through it, and how they would check it. Ask how `mapM` is related to `traverse` from Set 8 (use Hoogle).
-- MENTOR: Ask the learner to guess where these three live in the transformers library (Set 10), and how those versions differ from theirs in shape. Only a guess is needed.

-- Test harness.
next :: MyState Int Int
next = MyState (\n -> (n, n + 1))

cfg :: Config
cfg = Config "ann" False 3

-- The change made by withLocal must stay inside it.
localScopeDemo :: (String, String)
localScopeDemo = runMyReader both cfg
  where
    both = do
      inner <- withLocal (\c -> c { cfgName = "bob" }) greeting
      outer <- greeting
      return (inner, outer)

main :: IO ()
main =
  runChecks "Set 9 / D_ReaderWriterState"
    [ check "worked example" "Hello, ann" (runMyReader greeting cfg)
    , check "a" "ann: 3 retries" (runMyReader summary cfg)
    , check "a (other config)" "bo: 0 retries" (runMyReader summary (Config "bo" True 0))
    , check "b" "Hello, bob" (runMyReader (withLocal (\c -> c { cfgName = "bob" }) greeting) cfg)
    , check "b (not visible after)" ("Hello, bob", "Hello, ann") localScopeDemo
    , check "c" (2 :: Int, "log") (runMyWriter (fmap (+ 1) (MyWriter (1, "log"))))
    , check "d (pure)" (3 :: Int, "") (runMyWriter (pure 3 :: MyWriter String Int))
    , check "d" ((1 :: Int, 'x'), "ab") (runMyWriter ((,) <$> MyWriter (1, "a") <*> MyWriter ('x', "b")))
    , check "e" (2 :: Int, "ab") (runMyWriter (MyWriter (1, "a") >>= \x -> MyWriter (x + 1, "b")))
    , check "e (return)" (5 :: Int, "") (runMyWriter (return 5 :: MyWriter String Int))
    , check "e (do block order)" ((), ["a", "b", "c"]) (runMyWriter (MyWriter ((), ["a"]) >> MyWriter ((), ["b"]) >> MyWriter ((), ["c"])))
    , check "f" ((), ["a"]) (runMyWriter (tell ["a"]))
    , check "f (order)" ((), ["a", "b"]) (runMyWriter (tell ["a"] >> tell ["b"]))
    , check "g" (1 :: Int, ["fact 0 = 1"]) (runMyWriter (factorialLog 0))
    , check "g (three)" (6 :: Int, ["fact 0 = 1", "fact 1 = 1", "fact 2 = 2", "fact 3 = 6"]) (runMyWriter (factorialLog 3))
    , check "h" (2 :: Int, 11 :: Int) (runMyState (fmap (+ 1) (MyState (\s -> (s, s + 10)))) 1)
    , check "i (pure)" ('x', 7 :: Int) (runMyState (pure 'x') 7)
    , check "i" ((0 :: Int, 1 :: Int), 2 :: Int) (runMyState ((,) <$> next <*> next) 0)
    , check "i (three)" ((0 :: Int, 1 :: Int, 2 :: Int), 3 :: Int) (runMyState ((,,) <$> next <*> next <*> next) 0)
    , check "j" ((10 :: Int, 11 :: Int), 12 :: Int) (runMyState (next >>= \a -> next >>= \b -> return (a, b)) 10)
    , check "j (then)" (11 :: Int, 12 :: Int) (runMyState (next >> next) 10)
    , check "k" (5 :: Int, 5 :: Int) (runMyState getS 5)
    , check "k (put)" ((), 9 :: Int) (runMyState (putS 9) 5)
    , check "k (modify)" ((), 10 :: Int) (runMyState (modifyS (* 2)) 5)
    , check "l" (5 :: Int, 6 :: Int) (runMyState fresh 5)
    , check "l (twice)" (6 :: Int, 7 :: Int) (runMyState (fresh >> fresh) 5)
    , check "m" (["1:a", "2:b", "3:c"], 4 :: Int) (runMyState (labelAll ["a", "b", "c"]) 1)
    , check "m (empty)" ([], 1 :: Int) (runMyState (labelAll []) 1)
    , check "n" (True, 70 :: Int) (runMyState (withdraw 30) 100)
    , check "n (too much)" (False, 100 :: Int) (runMyState (withdraw 150) 100)
    , check "n (exact)" (True, 0 :: Int) (runMyState (withdraw 100) 100)
    , check "n (several)" ([True, False, True], 20 :: Int) (runMyState (mapM withdraw [30, 80, 50]) 100)
    ]

-- $> main
