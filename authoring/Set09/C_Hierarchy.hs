-- | Set 9, Module C: The Functor, Applicative and Monad hierarchy
--
-- Every @Monad@ is an @Applicative@, and every @Applicative@ is a @Functor@:
--
-- > class Functor f     => Applicative f
-- > class Applicative m => Monad m
--
-- Each step up gives the user more power and the implementer less freedom.
--
-- > fmap  :: (a -> b) -> f a -> f b       change values, keep the structure
-- > (<*>) :: f (a -> b) -> f a -> f b     combine; effects don't depend on values
-- > (>>=) :: m a -> (a -> m b) -> m b     later effects depend on earlier values
--
-- You will write all three instances for a type of your own, derive each
-- class's operations from the one above it, and find out what the weaker
-- classes cannot do.
--
-- Read the constraint in every signature below: it is part of the
-- specification. Where it says @Functor f@, your code may not use anything
-- from @Applicative@ or @Monad@, and GHC will hold you to that.
module Set09.C_Hierarchy where

import Data.IORef
import Lhbe.Check

-- Two types with a success case and an error case.
data Result e a = Err e | Ok a deriving (Show, Eq)

-- Same shape, but its Applicative instance (given) keeps ALL the errors.
data Accum e a = Fail e | Fine a deriving (Show, Eq)

instance Functor (Accum e) where
  fmap _ (Fail e) = Fail e
  fmap f (Fine a) = Fine (f a)

instance Semigroup e => Applicative (Accum e) where
  pure = Fine
  Fail e1 <*> Fail e2 = Fail (e1 <> e2)
  Fail e1 <*> Fine _ = Fail e1
  Fine _ <*> Fail e2 = Fail e2
  Fine f <*> Fine a = Fine (f a)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- The simplest container: it adds no effect at all. Its three instances
-- show the order to write them in. Each later one uses the one before.
data Box a = Box a deriving (Show, Eq)

instance Functor Box where
  fmap f (Box a) = Box (f a)

instance Applicative Box where
  pure = Box
  Box f <*> Box a = Box (f a)

instance Monad Box where
  Box a >>= f = f a

-- ---------------------------------------------------------------------
-- Exercises: instances for Result
-- ---------------------------------------------------------------------

-- - [ ] **a** Functor for Result: change the Ok value; leave an Err alone.
-- SOLUTION-BEGIN stub: instance Functor (Result e) where\n  fmap = todo
instance Functor (Result e) where
  fmap _ (Err e) = Err e
  fmap f (Ok a) = Ok (f a)
-- SOLUTION-END

-- - [ ] **b** Applicative for Result. An Err on either side gives that Err;
-- if both sides are errors, the LEFT one wins. Write `pure` first.
-- SOLUTION-BEGIN stub: instance Applicative (Result e) where\n  pure = todo\n  (<*>) = todo
instance Applicative (Result e) where
  pure = Ok
  Err e <*> _ = Err e
  Ok f <*> r = fmap f r
-- SOLUTION-END

-- - [ ] **c** Monad for Result. Only `>>=` is needed; `return` already
-- defaults to `pure`. If the first value is an Err, the function is never
-- called.
-- SOLUTION-BEGIN stub: instance Monad (Result e) where\n  (>>=) = todo
instance Monad (Result e) where
  Err e >>= _ = Err e
  Ok a >>= f = f a
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: deriving the lower classes from the higher
-- ---------------------------------------------------------------------

-- - [ ] **d** Write `fmap` using only `>>=` and `return`.
fmapViaBind :: Monad m => (a -> b) -> m a -> m b
-- SOLUTION-BEGIN
fmapViaBind f m = m >>= \a -> return (f a)
-- SOLUTION-END

-- - [ ] **e** Write `<*>` using only `>>=` and `return`. Which effect runs
-- first, the function's or the argument's? For lists, check that the order
-- of results matches the real `<*>`.
apViaBind :: Monad m => m (a -> b) -> m a -> m b
-- SOLUTION-BEGIN
apViaBind mf ma = mf >>= \f -> ma >>= \a -> return (f a)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: what each class can do
-- ---------------------------------------------------------------------

-- - [ ] **f** Pair a fixed value with each value inside any Functor.
-- Only `fmap` is available.
pairWith :: Functor f => a -> f b -> f (a, b)
-- SOLUTION-BEGIN
pairWith a fb = fmap (\b -> (a, b)) fb
-- SOLUTION-END

-- - [ ] **g** Combine three independent effects into a triple, for any
-- Applicative.
both3 :: Applicative f => f a -> f b -> f c -> f (a, b, c)
-- SOLUTION-BEGIN
both3 fa fb fc = (,,) <$> fa <*> fb <*> fc
-- SOLUTION-END

-- - [ ] **h** "If" for any Applicative: given an effect that produces a
-- Bool and two effects, produce the first one's result when True and the
-- second's otherwise. Only <$>, <*> and `pure` are allowed. Run it in IO
-- (the tests do) and look at which effects happened.
ifA :: Applicative f => f Bool -> f a -> f a -> f a
-- SOLUTION-BEGIN
ifA c t e = (\b x y -> if b then x else y) <$> c <*> t <*> e
-- SOLUTION-END

-- - [ ] **i** The same "if", but for any Monad, so that only the chosen
-- branch's effects happen.
ifM :: Monad m => m Bool -> m a -> m a -> m a
-- SOLUTION-BEGIN
ifM c t e = c >>= \b -> if b then t else e
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: an Applicative that is not (consistently) a Monad
-- ---------------------------------------------------------------------

-- Given: two programs of the same shape in two types.
bothFailResult :: Result [String] (Int, Int)
bothFailResult = (,) <$> Err ["name missing"] <*> Err ["age missing"]

bothFailAccum :: Accum [String] (Int, Int)
bothFailAccum = (,) <$> Fail ["name missing"] <*> Fail ["age missing"]

-- - [ ] **j** WITHOUT running anything, write the value that
-- `bothFailResult` evaluates to. Then run it in GHCi to check yourself.
predictResult :: Result [String] (Int, Int)
-- SOLUTION-BEGIN
predictResult = Err ["name missing"]
-- SOLUTION-END

-- - [ ] **k** Same question for `bothFailAccum`.
predictAccum :: Accum [String] (Int, Int)
-- SOLUTION-BEGIN
predictAccum = Fail ["name missing", "age missing"]
-- SOLUTION-END

-- - [ ] **l** Write `>>=` for Accum as a plain function. The tests ask what
-- happens when the first value is a Fail and the function would also have
-- failed. What would you need in order to keep both errors? Why is that
-- impossible here?
bindAccum :: Accum e a -> (a -> Accum e b) -> Accum e b
-- SOLUTION-BEGIN
bindAccum (Fail e) _ = Fail e
bindAccum (Fine a) f = f a
-- SOLUTION-END

-- MENTOR: Exercises h and i: ask the learner to explain, from the test output, why ifA ran all three effects and ifM only two. They should say that with <*> the structure of the computation is fixed before any value is known, and that >>= lets a value choose the next effect.
-- MENTOR: Exercises j to l: ask why Accum can keep both errors with <*> but bindAccum cannot. The learner should notice that the function in >>= needs an `a` to run at all, and there is none after a Fail. Ask what that means for a Monad instance whose <*> should agree with `ap` (exercise e).
-- MENTOR: Instance order: ask what GHC says if the Monad instance is written without an Applicative instance, and where in the error the superclass shows up. Then ask why `return` needs no definition.
-- MENTOR: Exercises d and e: ask "if every Monad gives us fmap and <*>, why do we still write all three instances?" and "how would you find these on Hoogle?" (liftM and ap). Ask for the weakest class in each signature and what they gained by choosing it.
-- MENTOR: Laws: ask the learner how they could become more sure their instances are right, and have them write at least one law (identity for fmap, or return x >>= f equals f x) as a test of their own. The tests here check some, but the learner should say why.

-- Test harness for h and i.
ifRun :: (IO Bool -> IO Int -> IO Int -> IO Int) -> Bool -> IO ([String], Int)
ifRun f cond = do
  ref <- newIORef []
  let say :: String -> a -> IO a
      say tag v = do
        modifyIORef ref (++ [tag])
        pure v
  r <- f (say "cond" cond) (say "then" 1) (say "else" 2)
  logged <- readIORef ref
  pure (logged, r)

main :: IO ()
main =
  runChecks "Set 9 / C_Hierarchy"
    [ check "worked example" (Box 4) (Box 3 >>= \x -> Box (x + (1 :: Int)))
    , check "a" (Ok (2 :: Int)) (fmap (+ 1) (Ok 1 :: Result String Int))
    , check "a (err)" (Err "e") (fmap (+ 1) (Err "e" :: Result String Int))
    , check "a (identity)" (Ok 'x') (fmap id (Ok 'x' :: Result String Char))
    , check "b (pure)" (Ok (3 :: Int)) (pure 3 :: Result String Int)
    , check "b" (Ok (3 :: Int)) ((Ok (+ 1) :: Result String (Int -> Int)) <*> Ok 2)
    , check "b (function err)" (Err "f") ((Err "f" :: Result String (Int -> Int)) <*> Ok 2)
    , check "b (argument err)" (Err "x") ((Ok (+ 1) :: Result String (Int -> Int)) <*> Err "x")
    , check "b (both err)" (Err "a") ((Err "a" :: Result String (Int -> Int)) <*> Err "b")
    , check "b (with <$>)" (Ok (5 :: Int)) ((+) <$> Ok 2 <*> (Ok 3 :: Result String Int))
    , check "c" (Ok (4 :: Int)) ((Ok 3 :: Result String Int) >>= \x -> Ok (x + 1))
    , check "c (err)" (Err "e") ((Err "e" :: Result String Int) >>= \x -> Ok (x + 1))
    , check "c (function fails)" (Err "late") ((Ok 3 :: Result String Int) >>= \_ -> (Err "late" :: Result String Int))
    , check "c (left identity)" (Err "big") ((return 5 :: Result String Int) >>= \x -> if x > 3 then Err "big" else Ok x)
    , check "c (right identity)" (Ok (7 :: Int)) ((Ok 7 :: Result String Int) >>= return)
    , check "c (do block)" (Ok (3 :: Int)) (do { x <- Ok 1; y <- Ok 2; return (x + y) } :: Result String Int)
    , check "d" (Just (2 :: Int)) (fmapViaBind (+ 1) (Just 1))
    , check "d (nothing)" Nothing (fmapViaBind (+ 1) (Nothing :: Maybe Int))
    , check "d (list)" [2, 4, 6 :: Int] (fmapViaBind (* 2) [1, 2, 3])
    , check "e" (Just (3 :: Int)) (apViaBind (Just (+ 1)) (Just 2))
    , check "e (function nothing)" Nothing (apViaBind (Nothing :: Maybe (Int -> Int)) (Just 2))
    , check "e (argument nothing)" Nothing (apViaBind (Just (+ 1)) (Nothing :: Maybe Int))
    , check "e (list order)" [11, 21, 20, 40 :: Int] (apViaBind [(+ 1), (* 2)] [10, 20])
    , check "f" (Just ('k', 1 :: Int)) (pairWith 'k' (Just 1))
    , check "f (nothing)" Nothing (pairWith 'k' (Nothing :: Maybe Int))
    , check "f (list)" [("k", 1), ("k", 2 :: Int)] (pairWith "k" [1, 2])
    , check "g" (Just (1 :: Int, 'a', True)) (both3 (Just 1) (Just 'a') (Just True))
    , check "g (middle missing)" Nothing (both3 (Just (1 :: Int)) (Nothing :: Maybe Char) (Just True))
    , check "g (either)" (Left "second") (both3 (Right (1 :: Int)) (Left "second" :: Either String Char) (Left "third" :: Either String Bool))
    , checkIO "h" (["cond", "then", "else"], 1) (ifRun ifA True)
    , checkIO "h (false)" (["cond", "then", "else"], 2) (ifRun ifA False) -- check "h (false)"
    , checkIO "i" (["cond", "then"], 1) (ifRun ifM True)
    , checkIO "i (false)" (["cond", "else"], 2) (ifRun ifM False) -- check "i (false)"
    , check "i (Maybe)" (Just (1 :: Int)) (ifM (Just True) (Just 1) (Just 2))
    , check "i (Nothing condition)" Nothing (ifM Nothing (Just (1 :: Int)) (Just 2))
    , check "i (list)" [1, 2, 3 :: Int] (ifM [True, False] [1, 2] [3])
    , check "j" (Err ["name missing"]) predictResult
    , check "k" (Fail ["name missing", "age missing"]) predictAccum
    , check "l" (Fine (4 :: Int)) (bindAccum (Fine 3 :: Accum [String] Int) (\x -> Fine (x + 1)))
    , check "l (first fails)" (Fail ["a"]) (bindAccum (Fail ["a"] :: Accum [String] Int) (\_ -> Fail ["b"] :: Accum [String] Int))
    , check "l (function fails)" (Fail ["b"]) (bindAccum (Fine 3 :: Accum [String] Int) (\_ -> Fail ["b"] :: Accum [String] Int))
    ]

-- $> main
