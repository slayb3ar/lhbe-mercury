-- | Set 9, Module A: Monad
--
-- With @Applicative@, every argument is computed independently: the effects
-- are fixed before any value is known. Often the NEXT step depends on the
-- PREVIOUS result: look up a user, then look up that user's account.
--
-- > (>>=)  :: m a -> (a -> m b) -> m b    -- "bind"
-- > (>>)   :: m a -> m b -> m b           -- run, discard the result, continue
-- > return :: a -> m a                    -- the same thing as pure
--
-- @m >>= f@ runs @m@, hands its result to the function @f@, then runs the
-- action that @f@ returns. A function of type @a -> m b@ is exactly "a next
-- step that needs the previous result".
--
-- > lookup "port" env >>= parseInt
--
-- What "runs" and "continues" mean depends on the type: @Maybe@, @Either e@,
-- lists and @IO@ all have a @Monad@ instance. You will use @>>=@ on each,
-- write its core by hand for three of them, and then look at two standard
-- tools built on it.
--
-- (@do@ notation comes in the next module. Here you write @>>=@ and lambdas
-- explicitly.)
module Set09.A_Monad where

import Control.Monad (foldM)
import Data.Char (isDigit)
import Data.IORef
import Lhbe.Check

-- Helpers (all given).

type Env = [(String, String)]

parseInt :: String -> Maybe Int
parseInt s
  | not (null s) && all isDigit s = Just (read s)
  | otherwise = Nothing

managerOf :: String -> Maybe String
managerOf name = lookup name [("ann", "bob"), ("bob", "cat"), ("dan", "cat"), ("eve", "fay")]

emailOf :: String -> Maybe String
emailOf name = lookup name [("bob", "bob@example.com"), ("cat", "cat@example.com")]

safeDiv :: Int -> Int -> Maybe Int
safeDiv _ 0 = Nothing
safeDiv a b = Just (a `div` b)

parseIntE :: String -> Either String Int
parseIntE s = maybe (Left ("not a number: " ++ s)) Right (parseInt s)

checkRange :: Int -> Either String Int
checkRange n
  | n < 1 || n > 120 = Left ("out of range: " ++ show n)
  | otherwise = Right n

checkPositive :: Int -> Either String ()
checkPositive amount
  | amount > 0 = Right ()
  | otherwise = Left "amount must be positive"

checkFunds :: Int -> Int -> Either String ()
checkFunds balance amount
  | amount <= balance = Right ()
  | otherwise = Left "insufficient funds"

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- | Read the port from a config: first find the raw text, THEN parse it.
-- The second step needs the result of the first, so <*> is not enough.
--
-- > lookup "port" env :: Maybe String
-- > parseInt          :: String -> Maybe Int       -- the "next step"
-- > (>>=)             :: Maybe String -> (String -> Maybe Int) -> Maybe Int
--
-- If the lookup gives Nothing, `parseInt` is never called.
lookupPort :: Env -> Maybe Int
lookupPort env = lookup "port" env >>= parseInt

-- ---------------------------------------------------------------------
-- Exercises: Maybe
-- ---------------------------------------------------------------------

-- - [ ] **a** Generalise the worked example to any key.
lookupInt :: String -> Env -> Maybe Int
-- SOLUTION-BEGIN
lookupInt key env = lookup key env >>= parseInt
-- SOLUTION-END

-- - [ ] **b** Divide a by b, then divide that result by c, using `safeDiv`.
-- The second division needs the first result, so write a lambda after >>=.
quotientTwice :: Int -> Int -> Int -> Maybe Int
-- SOLUTION-BEGIN
quotientTwice a b c = safeDiv a b >>= \q -> safeDiv q c
-- SOLUTION-END

-- - [ ] **c** The email address of someone's manager: look up the manager
-- with `managerOf`, then the email with `emailOf`.
managerEmail :: String -> Maybe String
-- SOLUTION-BEGIN
managerEmail name = managerOf name >>= emailOf
-- SOLUTION-END

-- - [ ] **d** The email address of the manager's manager. Chain three
-- steps. How does `a >>= f >>= g` group, and does it matter here?
skipLevelEmail :: String -> Maybe String
-- SOLUTION-BEGIN
skipLevelEmail name = managerOf name >>= managerOf >>= emailOf
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: Either, lists, IO
-- ---------------------------------------------------------------------

-- - [ ] **e** Parse an age with `Either`: first `parseIntE`, then
-- `checkRange` (1 to 120). The error should say which step failed.
parseAge :: String -> Either String Int
-- SOLUTION-BEGIN
parseAge s = parseIntE s >>= checkRange
-- SOLUTION-END

-- - [ ] **f** Withdraw from a balance (balance first, amount second): the
-- amount must be positive (`checkPositive`), then the funds must cover it
-- (`checkFunds`), then the result is the new balance. The checks produce
-- `()`: use `>>` to sequence them and `Right` for the final value.
withdraw :: Int -> Int -> Either String Int
-- SOLUTION-BEGIN
withdraw balance amount =
  checkPositive amount >> checkFunds balance amount >> Right (balance - amount)
-- SOLUTION-END

-- - [ ] **g** All pairs (a, b) with 1 <= a <= b <= n and a + b == n, in
-- order. In the list monad `>>=` means "for each element, ...". The range
-- of b depends on a, which is something <*> could not express. Use `>>=`
-- twice and return `[]` when there is no match.
pairsSummingTo :: Int -> [(Int, Int)]
-- SOLUTION-BEGIN
pairsSummingTo n =
  [1 .. n] >>= \a ->
  [a .. n] >>= \b ->
  if a + b == n then [(a, b)] else []
-- SOLUTION-END

-- - [ ] **h** Ask for a name (an IO action passed in), then pass a greeting
-- "Hello, NAME" to the action that says it. Ask exactly once.
greet :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
greet askName say = askName >>= \name -> say ("Hello, " ++ name)
-- SOLUTION-END

-- - [ ] **i** Run an action until its result satisfies the predicate; give
-- back that result. What you do next depends on what the action returned.
retryUntil :: (a -> Bool) -> IO a -> IO a
-- SOLUTION-BEGIN
retryUntil ok act = act >>= \x -> if ok x then pure x else retryUntil ok act
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: write bind yourself
-- ---------------------------------------------------------------------

-- - [ ] **j** Write `>>=` for Maybe by pattern matching. Do not use `>>=`.
bindMaybe :: Maybe a -> (a -> Maybe b) -> Maybe b
-- SOLUTION-BEGIN
bindMaybe Nothing _ = Nothing
bindMaybe (Just a) f = f a
-- SOLUTION-END

-- - [ ] **k** Write `>>=` for Either by pattern matching.
bindEither :: Either e a -> (a -> Either e b) -> Either e b
-- SOLUTION-BEGIN
bindEither (Left e) _ = Left e
bindEither (Right a) f = f a
-- SOLUTION-END

-- - [ ] **l** Write `>>=` for lists. Use `map`, `concat` or `concatMap`,
-- not `>>=`.
bindList :: [a] -> (a -> [b]) -> [b]
-- SOLUTION-BEGIN
bindList xs f = concatMap f xs
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: standard tools
-- ---------------------------------------------------------------------

-- - [ ] **m** Apply a list of withdrawals one after another, stopping at
-- the first failure (use your `withdraw`). Find the standard function with
-- type `(b -> a -> m b) -> b -> [a] -> m b` on Hoogle (it is in
-- Control.Monad, already imported).
withdrawAll :: Int -> [Int] -> Either String Int
-- SOLUTION-BEGIN
withdrawAll = foldM withdraw
-- SOLUTION-END

-- - [ ] **n** Flatten two layers of the same monad into one. Back in
-- Set 8 module A, exercise i left you with `Maybe (Maybe Int)`. Use `>>=`
-- (and `id`) to write this for any monad.
myJoin :: Monad m => m (m a) -> m a
-- SOLUTION-BEGIN
myJoin mma = mma >>= id
-- SOLUTION-END

-- MENTOR: Dependent effects: ask which of exercises a to d could be written with only <$> and <*>, and why not. The learner should point at the type of the second argument of >>= (it takes the previous result) versus the second argument of <*>. Make sure they say it in their own words.
-- MENTOR: Short-circuiting: ask "when the first step gives Nothing (or Left), how do we know the next function is never called?" Let them answer from their own bindMaybe and bindEither (j, k), and from the IO log in exercise h.
-- MENTOR: Exercises j, k, l: ask what the three have in common and what each does with the "no value" case (Nothing, Left, []). Do not name the abstraction for them. Also ask them to write `>>` in terms of `>>=`.
-- MENTOR: `return`: ask the learner what `return x` does in `m >>= \a -> return (f a)`, and whether it behaves like `return` in other languages (does it stop anything?). Ask how `return` and `pure` relate and how to find out.
-- MENTOR: Exercise n: connect it to Set 8 module A exercise i. Ask the learner what a function `m (m a) -> m a` would let us do after an `fmap` that returns a monadic value, and how `>>=` could be defined from `fmap` and it.
-- MENTOR: Exercise m: ask what happens to later withdrawals once one fails and how they know. Ask how the fold relates to writing the recursion on the list by hand.

-- Test harness for the IO exercises.
greetRun :: IO [String]
greetRun = do
  ref <- newIORef []
  let ask = do
        modifyIORef ref (++ ["asked"])
        pure "Ada"
      say msg = modifyIORef ref (++ [msg])
  greet ask say
  readIORef ref

retryRun :: (Int -> Bool) -> IO (Int, Int)
retryRun ok = do
  ref <- newIORef (0 :: Int)
  let next = do
        modifyIORef ref (+ 1)
        readIORef ref
  r <- retryUntil ok next
  calls <- readIORef ref
  pure (r, calls)

main :: IO ()
main =
  runChecks "Set 9 / A_Monad"
    [ check "worked example" (Just 8080) (lookupPort [("port", "8080")])
    , check "a" (Just 8080) (lookupInt "port" [("port", "8080"), ("name", "x")])
    , check "a (not a number)" Nothing (lookupInt "name" [("port", "8080"), ("name", "x")])
    , check "a (missing)" Nothing (lookupInt "timeout" [("port", "8080")])
    , check "b" (Just 10) (quotientTwice 100 5 2)
    , check "b (first zero)" Nothing (quotientTwice 100 0 2)
    , check "b (second zero)" Nothing (quotientTwice 100 5 0)
    , check "b (rounding)" (Just 1) (quotientTwice 10 3 2)
    , check "c" (Just "bob@example.com") (managerEmail "ann")
    , check "c (cat)" (Just "cat@example.com") (managerEmail "dan")
    , check "c (no manager)" Nothing (managerEmail "cat")
    , check "c (manager without email)" Nothing (managerEmail "eve")
    , check "c (unknown)" Nothing (managerEmail "zed")
    , check "d" (Just "cat@example.com") (skipLevelEmail "ann")
    , check "d (top is manager)" Nothing (skipLevelEmail "bob")
    , check "d (no skip level)" Nothing (skipLevelEmail "dan")
    , check "d (unknown)" Nothing (skipLevelEmail "zed")
    , check "e" (Right 30) (parseAge "30")
    , check "e (not a number)" (Left "not a number: abc") (parseAge "abc")
    , check "e (zero)" (Left "out of range: 0") (parseAge "0")
    , check "e (too big)" (Left "out of range: 121") (parseAge "121")
    , check "f" (Right 70) (withdraw 100 30)
    , check "f (not positive)" (Left "amount must be positive") (withdraw 100 0)
    , check "f (insufficient)" (Left "insufficient funds") (withdraw 100 150)
    , check "f (exact)" (Right 0) (withdraw 100 100)
    , check "f (order of checks)" (Left "amount must be positive") (withdraw (-10) 0)
    , check "g" [(1, 5), (2, 4), (3, 3)] (pairsSummingTo 6)
    , check "g (odd)" [(1, 6), (2, 5), (3, 4)] (pairsSummingTo 7)
    , check "g (one)" [] (pairsSummingTo 1)
    , check "g (two)" [(1, 1)] (pairsSummingTo 2)
    , check "g (zero)" [] (pairsSummingTo 0)
    , checkIO "h" ["asked", "Hello, Ada"] greetRun
    , checkIO "i" (3, 3) (retryRun (>= 3))
    , checkIO "i (first try)" (1, 1) (retryRun (>= 1)) -- check "i (first try)"
    , check "j" (Just 25) (bindMaybe (Just 4) (safeDiv 100))
    , check "j (nothing)" Nothing (bindMaybe Nothing (safeDiv 100))
    , check "j (function fails)" Nothing (bindMaybe (Just 0) (safeDiv 100))
    , check "k" (Right 30) (bindEither (Right 30) checkRange)
    , check "k (function fails)" (Left "out of range: 500") (bindEither (Right 500) checkRange)
    , check "k (left)" (Left "boom") (bindEither (Left "boom") checkRange)
    , check "l" [1, 10, 2, 20, 3, 30 :: Int] (bindList [1, 2, 3] (\x -> [x, x * 10]))
    , check "l (empty)" [] (bindList ([] :: [Int]) (\x -> [x, x]))
    , check "l (function gives none)" [2, 4 :: Int] (bindList [1, 2, 3, 4] (\x -> if even x then [x] else []))
    , check "m" (Right 50) (withdrawAll 100 [30, 20])
    , check "m (stops at failure)" (Left "insufficient funds") (withdrawAll 100 [30, 200, 0])
    , check "m (empty)" (Right 100) (withdrawAll 100 [])
    , check "m (first error)" (Left "amount must be positive") (withdrawAll 100 [30, 0, 500])
    , check "n" (Just (3 :: Int)) (myJoin (Just (Just 3)))
    , check "n (inner nothing)" Nothing (myJoin (Just (Nothing :: Maybe Int)))
    , check "n (outer nothing)" Nothing (myJoin (Nothing :: Maybe (Maybe Int)))
    , check "n (list)" [1, 2, 3 :: Int] (myJoin [[1], [2, 3]])
    , check "n (either)" (Left "e") (myJoin (Right (Left "e") :: Either String (Either String Int)))
    ]

-- $> main
