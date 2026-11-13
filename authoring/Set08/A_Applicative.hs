-- | Set 8, Module A: Applicative
--
-- In Set 7, @fmap@ applied a one-argument function inside a container. What
-- if the function takes two arguments? @fmap (+) (Just 1)@ has type
-- @Maybe (Int -> Int)@: a function stuck inside a @Just@.
--
-- @Applicative@ is the class that gets it out:
--
-- > pure  :: a -> f a                     -- wrap a plain value, no effect
-- > (<*>) :: f (a -> b) -> f a -> f b     -- apply a wrapped function
--
-- With @<$>@ you can feed any number of wrapped arguments to a plain
-- function:
--
-- > f <$> a <*> b <*> c
--
-- Here @a@, @b@ and @c@ may each be a @Maybe@, an @Either e@, a list or an
-- @IO@ action. What "combine" means depends on the type. Discovering what
-- it means for each is the job of this module.
--
-- An /effect/ is whatever the type adds to a plain value: possible absence,
-- possible error, many results, or I/O. /Parsing/ means turning raw
-- @String@s into richer values.
module Set08.A_Applicative where

import Data.Char (isDigit)
import Data.IORef
import Lhbe.Check

-- Domain types and helpers (all given).

data User = User { userName :: String, userAge :: Int } deriving (Show, Eq)

data Config = Config
  { cfgHost :: String
  , cfgPort :: Int
  , cfgDebug :: Bool
  } deriving (Show, Eq)

nonEmpty :: String -> Maybe String
nonEmpty "" = Nothing
nonEmpty s = Just s

parseInt :: String -> Maybe Int
parseInt s
  | not (null s) && all isDigit s = Just (read s)
  | otherwise = Nothing

parseBool :: String -> Maybe Bool
parseBool "true" = Just True
parseBool "false" = Just False
parseBool _ = Nothing

nameE :: String -> Either String String
nameE "" = Left "name is required"
nameE s = Right s

ageE :: String -> Either String Int
ageE s = case parseInt s of
  Nothing -> Left "age must be a whole number"
  Just n -> Right n

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Build a User from two optional pieces. If either is missing, there is
-- no User.
--
-- Step by step (the constructor @User@ is an ordinary function):
--
-- > User                      :: String -> Int -> User
-- > User <$> name             :: Maybe (Int -> User)   -- function inside Just
-- > User <$> name <*> age     :: Maybe User            -- <*> feeds the Int
--
-- Nothing in either argument gives Nothing overall.
mkUser :: Maybe String -> Maybe Int -> Maybe User
mkUser name age = User <$> name <*> age

-- ---------------------------------------------------------------------
-- Exercises: Maybe
-- ---------------------------------------------------------------------

-- - [ ] **a** Pair up two optional values. If either is Nothing, so is the
-- result. Use <$> and <*>; the pair constructor as a function is `(,)`.
pairUp :: Maybe a -> Maybe b -> Maybe (a, b)
-- SOLUTION-BEGIN
pairUp ma mb = (,) <$> ma <*> mb
-- SOLUTION-END

-- - [ ] **b** Parse a name and an age (both raw Strings) into a User. The
-- name must be non-empty and the age a whole number: use `nonEmpty` and
-- `parseInt`.
parseUser :: String -> String -> Maybe User
-- SOLUTION-BEGIN
parseUser name age = User <$> nonEmpty name <*> parseInt age
-- SOLUTION-END

-- - [ ] **c** Three arguments now. Build a Config from three raw Strings
-- (host, port, debug flag) using `nonEmpty`, `parseInt` and `parseBool`.
parseConfig :: String -> String -> String -> Maybe Config
-- SOLUTION-BEGIN
parseConfig host port dbg =
  Config <$> nonEmpty host <*> parseInt port <*> parseBool dbg
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: other types
-- ---------------------------------------------------------------------

-- - [ ] **d** The same pattern with Either, so that a failure says what was
-- wrong. Use `nameE` and `ageE`. Before you read our tests, predict what you
-- get when BOTH inputs are bad, and check it in GHCi.
parseUserE :: String -> String -> Either String User
-- SOLUTION-BEGIN
parseUserE name age = User <$> nameE name <*> ageE age
-- SOLUTION-END

-- - [ ] **e** A coffee shop menu: every size with every drink, as
-- "size drink". All drinks of the first size come first. Use <$> and <*> on
-- lists. What does "combine" mean here?
orders :: [String] -> [String] -> [String]
-- SOLUTION-BEGIN
orders sizes drinks = (\size drink -> size ++ " " ++ drink) <$> sizes <*> drinks
-- SOLUTION-END

-- - [ ] **f** Combine two IO actions that each produce a String into one
-- action that produces "first last". Both actions must run, the first one
-- before the second.
fullName :: IO String -> IO String -> IO String
-- SOLUTION-BEGIN
fullName askFirst askLast = (\f l -> f ++ " " ++ l) <$> askFirst <*> askLast
-- SOLUTION-END

-- - [ ] **g** A user who gave no age gets the default age 18. Validate only
-- the name (with `nameE`) and fill in the age using `pure`. Which type does
-- `pure 18` have here, and how does GHC know?
parseUserDefaultAge :: String -> Either String User
-- SOLUTION-BEGIN
parseUserDefaultAge name = User <$> nameE name <*> pure 18
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: generalising
-- ---------------------------------------------------------------------

-- - [ ] **h** Write `liftA2` yourself. It works for ANY Applicative, so use
-- only <$> and <*>. Notice that the body looks just like exercise a.
myLiftA2 :: Applicative f => (a -> b -> c) -> f a -> f b -> f c
-- SOLUTION-BEGIN
myLiftA2 f fa fb = f <$> fa <*> fb
-- SOLUTION-END

-- - [ ] **i** Apply `parseInt` to an optional raw String, using only
-- `fmap`/`<$>`. Look at the result type. Then try, in a scratch file, to get
-- a plain `Maybe Int` out of it using only `<$>`, `<*>` and `pure`. Leave a
-- comment saying what happened.
parseOptional :: Maybe String -> Maybe (Maybe Int)
-- SOLUTION-BEGIN
parseOptional = fmap parseInt
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: your own Applicative
-- ---------------------------------------------------------------------

-- Like Either, but with its own Applicative instance (next exercises).
data Validation e a = Failure e | Success a deriving (Show, Eq)

nameV :: String -> Validation [String] String
nameV "" = Failure ["name is required"]
nameV s = Success s

ageV :: String -> Validation [String] Int
ageV s = case parseInt s of
  Nothing -> Failure ["age must be a whole number"]
  Just n -> Success n

-- - [ ] **j** Write the Functor instance for Validation. Failures pass
-- through untouched.
-- SOLUTION-BEGIN stub: instance Functor (Validation e) where\n  fmap = todo
instance Functor (Validation e) where
  fmap _ (Failure e) = Failure e
  fmap f (Success a) = Success (f a)
-- SOLUTION-END

-- - [ ] **k** Write the Applicative instance for Validation. Unlike Either,
-- when BOTH sides are failures, keep both: combine the errors with `<>`
-- (the left error first). That needs a constraint on `e`: which one?
-- SOLUTION-BEGIN stub: instance Semigroup e => Applicative (Validation e) where\n  pure = todo\n  (<*>) = todo
instance Semigroup e => Applicative (Validation e) where
  pure = Success
  Failure e1 <*> Failure e2 = Failure (e1 <> e2)
  Failure e1 <*> Success _ = Failure e1
  Success _ <*> Failure e2 = Failure e2
  Success f <*> Success a = Success (f a)
-- SOLUTION-END

-- - [ ] **l** Validate a User with `nameV` and `ageV`, so that the caller
-- sees every problem at once. The body should look just like exercise d.
validateUser :: String -> String -> Validation [String] User
-- SOLUTION-BEGIN
validateUser name age = User <$> nameV name <*> ageV age
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: many effects at once
-- ---------------------------------------------------------------------

-- - [ ] **m** Run an effectful function on every element of a list and
-- collect the results, for ANY Applicative. `myTraverse f [x, y]` should
-- behave like `(\a b -> [a, b]) <$> f x <*> f y`. Recurse on the list; use
-- `pure []` for the empty list.
myTraverse :: Applicative f => (a -> f b) -> [a] -> f [b]
-- SOLUTION-BEGIN
myTraverse _ [] = pure []
myTraverse f (x : xs) = (:) <$> f x <*> myTraverse f xs
-- SOLUTION-END

-- - [ ] **n** Parse a list of raw Strings into numbers; one bad String
-- spoils the whole list. Find the standard function with the type of
-- `myTraverse` on Hoogle (it is in the Prelude) and use it instead of
-- writing recursion.
parseAges :: [String] -> Maybe [Int]
-- SOLUTION-BEGIN
parseAges = traverse parseInt
-- SOLUTION-END

-- MENTOR: Worked example: ask for the type of `User <$> name` and why `<$>` alone cannot finish the job. The learner should say that out loud before touching exercise a.
-- MENTOR: Exercises e and f: ask the learner to predict `[(+ 1), (* 2)] <*> [10, 20]` and the order IO effects run, then find out in GHCi. Make sure they can say "what combining means" for Maybe, Either, [] and IO in their own words.
-- MENTOR: Exercises d vs l: ask why Either gives only the first error and what the type of `<*>` would need for it to give both. Ask why the Validation instance needs a Semigroup constraint and Either's does not. Do not mention Monad yet.
-- MENTOR: Exercise i: do not explain. Make sure the learner tried to flatten `Maybe (Maybe Int)` with only <$>, <*> and pure and wrote down that it failed. This is the setup for Set 9; ask "what would we need that Applicative doesn't give us?".
-- MENTOR: Exercises m and n: ask the learner to say what `traverse` does for an empty list at Maybe, Either and []. Ask how they found `traverse` on Hoogle and what the type told them. Hold off on the Traversable class.
-- MENTOR: Exercise g: ask how GHC decided which `pure` was meant (the answer is in the types, not in the name).

-- Test harness for exercise f: logs which action ran, in what order.
fullNameRun :: IO ([String], String)
fullNameRun = do
  ref <- newIORef []
  let say :: String -> String -> IO String
      say tag v = do
        modifyIORef ref (++ [tag])
        pure v
  r <- fullName (say "first" "Ada") (say "last" "Lovelace")
  logged <- readIORef ref
  pure (logged, r)

main :: IO ()
main =
  runChecks "Set 8 / A_Applicative"
    [ check "worked example" (Just (User "Ada" 36)) (mkUser (Just "Ada") (Just 36))
    , check "a" (Just (1 :: Int, "x")) (pairUp (Just 1) (Just "x"))
    , check "a (first missing)" Nothing (pairUp (Nothing :: Maybe Int) (Just 'x'))
    , check "a (second missing)" Nothing (pairUp (Just 'x') (Nothing :: Maybe Int))
    , check "b" (Just (User "Ada" 36)) (parseUser "Ada" "36")
    , check "b (empty name)" Nothing (parseUser "" "36")
    , check "b (bad age)" Nothing (parseUser "Ada" "x")
    , check "b (empty age)" Nothing (parseUser "Ada" "")
    , check "c" (Just (Config "localhost" 8080 True)) (parseConfig "localhost" "8080" "true")
    , check "c (bad flag)" Nothing (parseConfig "localhost" "8080" "yes")
    , check "c (bad port)" Nothing (parseConfig "localhost" "http" "true")
    , check "c (empty host)" Nothing (parseConfig "" "8080" "false")
    , check "d" (Right (User "Ada" 36)) (parseUserE "Ada" "36")
    , check "d (bad age)" (Left "age must be a whole number") (parseUserE "Ada" "x")
    , check "d (both bad)" (Left "name is required") (parseUserE "" "x")
    , check "e" ["small tea", "small mocha", "large tea", "large mocha"] (orders ["small", "large"] ["tea", "mocha"])
    , check "e (no sizes)" [] (orders [] ["tea"])
    , check "e (no drinks)" [] (orders ["small"] [])
    , checkIO "f" (["first", "last"], "Ada Lovelace") fullNameRun
    , check "g" (Right (User "Ada" 18)) (parseUserDefaultAge "Ada")
    , check "g (bad name)" (Left "name is required") (parseUserDefaultAge "")
    , check "h (Maybe)" (Just (3 :: Int)) (myLiftA2 (+) (Just 1) (Just 2))
    , check "h (Nothing)" Nothing (myLiftA2 (+) (Just 1) (Nothing :: Maybe Int))
    , check "h (Either)" (Left "e1") (myLiftA2 (+) (Left "e1") (Left "e2" :: Either String Int))
    , check "h (list)" [(1 :: Int, 'a'), (1, 'b'), (2, 'a'), (2, 'b')] (myLiftA2 (,) [1, 2] "ab")
    , check "h" (Just "ab") (myLiftA2 (++) (Just "a") (Just "b"))
    , check "i" (Just (Just 12)) (parseOptional (Just "12"))
    , check "i (bad)" (Just Nothing) (parseOptional (Just "x"))
    , check "i (absent)" Nothing (parseOptional Nothing)
    , check "j" (Success (2 :: Int)) (fmap (+ 1) (Success 1 :: Validation [String] Int))
    , check "j (failure)" (Failure ["e"]) (fmap (+ 1) (Failure ["e"] :: Validation [String] Int))
    , check "k (pure)" (Success (3 :: Int)) (pure 3 :: Validation [String] Int)
    , check "k" (Success (3 :: Int)) ((+) <$> Success 1 <*> (Success 2 :: Validation [String] Int))
    , check "k (left failure)" (Failure ["a"]) ((+) <$> Failure ["a"] <*> (Success 2 :: Validation [String] Int))
    , check "k (right failure)" (Failure ["b"]) ((+) <$> Success 1 <*> (Failure ["b"] :: Validation [String] Int))
    , check "k (both)" (Failure ["a", "b"]) ((+) <$> Failure ["a"] <*> (Failure ["b"] :: Validation [String] Int))
    , check "l" (Success (User "Ada" 36)) (validateUser "Ada" "36")
    , check "l (one bad)" (Failure ["age must be a whole number"]) (validateUser "Ada" "x")
    , check "l (both bad)" (Failure ["name is required", "age must be a whole number"]) (validateUser "" "x")
    , check "m" (Just [1, 2, 3]) (myTraverse parseInt ["1", "2", "3"])
    , check "m (one bad)" Nothing (myTraverse parseInt ["1", "x", "3"])
    , check "m (empty)" (Just []) (myTraverse parseInt [])
    , check "m (Either)" (Left "age must be a whole number") (myTraverse ageE ["1", "x", ""])
    , check "m (list)" [[1, 2], [1, 20], [10, 2], [10, 20 :: Int]] (myTraverse (\x -> [x, x * 10]) [1, 2])
    , check "n" (Just [4, 5]) (parseAges ["4", "5"])
    , check "n (one bad)" Nothing (parseAges ["4", "five"])
    , check "n (empty)" (Just []) (parseAges [])
    ]

-- $> main
