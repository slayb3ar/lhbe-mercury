-- | Set 9, Module B: Desugaring do notation
--
-- @do@ is syntax, not a feature of the type system. Before type checking,
-- GHC rewrites it using @>>=@ and @>>@:
--
-- > do { e }                    =  e
-- > do { x <- e; rest }         =  e >>= \x -> do { rest }
-- > do { e; rest }              =  e >> do { rest }
-- > do { let x = v; rest }      =  let x = v in do { rest }
--
-- So @x@ is in scope for all the later lines because the lambda's body
-- extends to the end of the block.
--
-- If the pattern left of @<-@ can fail to match (such as @Just x@ or
-- @(a : b : _)@), the failing case calls @fail@ from the class
-- @MonadFail@. For @Maybe@ that is @Nothing@; for lists it is @[]@.
--
-- In this module each exercise gives you one form and asks for the other.
-- The tests only check that the two behave the same, so they cannot see
-- whether you used @do@. Your mentor will read the code.
module Set09.B_DoDesugaring where

import Data.Char (isDigit)
import Data.IORef
import Lhbe.Check

-- Helpers (all given).

type Env = [(String, String)]

parseInt :: String -> Maybe Int
parseInt s
  | not (null s) && all isDigit s = Just (read s)
  | otherwise = Nothing

lookupInt :: String -> Env -> Maybe Int
lookupInt key env = lookup key env >>= parseInt

parseIntE :: String -> Either String Int
parseIntE s = maybe (Left ("not a number: " ++ s)) Right (parseInt s)

checkPositive :: Int -> Either String ()
checkPositive amount
  | amount > 0 = Right ()
  | otherwise = Left "amount must be positive"

checkFunds :: Int -> Int -> Either String ()
checkFunds balance amount
  | amount <= balance = Right ()
  | otherwise = Left "insufficient funds"

managerOf :: String -> Maybe String
managerOf name = lookup name [("ann", "bob"), ("bob", "cat"), ("dan", "cat"), ("eve", "fay")]

emailOf :: String -> Maybe String
emailOf name = lookup name [("bob", "bob@example.com"), ("cat", "cat@example.com")]

record :: IORef [String] -> String -> IO ()
record ref msg = modifyIORef ref (++ [msg])

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- The original, in do notation.
hostAndPort :: Env -> Maybe (String, Int)
hostAndPort env = do
  host <- lookup "host" env
  port <- lookupInt "port" env
  return (host, port)

-- The same function without do. Apply the rule "x <- e; rest" twice:
-- each `<-` line becomes `e >>= \x ->` and the rest of the block goes in
-- the lambda body. The last line is just an expression.
hostAndPortBind :: Env -> Maybe (String, Int)
hostAndPortBind env =
  lookup "host" env >>= \host ->
  lookupInt "port" env >>= \port ->
  return (host, port)

-- ---------------------------------------------------------------------
-- Exercises: from do to >>=
-- ---------------------------------------------------------------------

timeoutAndRetries :: Env -> Maybe (Int, Int)
timeoutAndRetries env = do
  timeout <- lookupInt "timeout" env
  retries <- lookupInt "retries" env
  return (timeout, retries)

-- - [ ] **a** Rewrite `timeoutAndRetries` without `do`.
timeoutAndRetriesBind :: Env -> Maybe (Int, Int)
-- SOLUTION-BEGIN
timeoutAndRetriesBind env =
  lookupInt "timeout" env >>= \timeout ->
  lookupInt "retries" env >>= \retries ->
  return (timeout, retries)
-- SOLUTION-END

endpoint :: Env -> Maybe String
endpoint env = do
  host <- lookup "host" env
  port <- lookupInt "port" env
  scheme <- lookup "scheme" env
  return (scheme ++ "://" ++ host ++ ":" ++ show port)

-- - [ ] **b** Rewrite `endpoint` without `do`. Three binds now.
endpointBind :: Env -> Maybe String
-- SOLUTION-BEGIN
endpointBind env =
  lookup "host" env >>= \host ->
  lookupInt "port" env >>= \port ->
  lookup "scheme" env >>= \scheme ->
  return (scheme ++ "://" ++ host ++ ":" ++ show port)
-- SOLUTION-END

withdrawDo :: Int -> Int -> Either String Int
withdrawDo balance amount = do
  checkPositive amount
  checkFunds balance amount
  return (balance - amount)

-- - [ ] **c** Rewrite `withdrawDo` without `do`. The first two lines have no
-- `<-`, so the rule for them is different: which operator?
withdrawBind :: Int -> Int -> Either String Int
-- SOLUTION-BEGIN
withdrawBind balance amount =
  checkPositive amount >>
  checkFunds balance amount >>
  return (balance - amount)
-- SOLUTION-END

orderTotal :: Env -> Maybe Int
orderTotal env = do
  price <- lookupInt "price" env
  qty <- lookupInt "qty" env
  let subtotal = price * qty
  return (subtotal + subtotal `div` 10)

-- - [ ] **d** Rewrite `orderTotal` without `do`. What replaces the `let`
-- line?
orderTotalBind :: Env -> Maybe Int
-- SOLUTION-BEGIN
orderTotalBind env =
  lookupInt "price" env >>= \price ->
  lookupInt "qty" env >>= \qty ->
  let subtotal = price * qty
   in return (subtotal + subtotal `div` 10)
-- SOLUTION-END

parseRange :: String -> String -> Either String (Int, Int)
parseRange a b = do
  lo <- parseIntE a
  hi <- parseIntE b
  if lo > hi then Left "empty range" else return (lo, hi)

-- - [ ] **e** Rewrite `parseRange` without `do`. The last line is not a
-- `return`: what does the last statement of a block turn into?
parseRangeBind :: String -> String -> Either String (Int, Int)
-- SOLUTION-BEGIN
parseRangeBind a b =
  parseIntE a >>= \lo ->
  parseIntE b >>= \hi ->
  if lo > hi then Left "empty range" else return (lo, hi)
-- SOLUTION-END

pairsDo :: [Int] -> String -> [(Int, Char)]
pairsDo xs ys = do
  x <- xs
  y <- ys
  return (x, y)

-- - [ ] **f** Rewrite `pairsDo` without `do`. It is the list monad: in what
-- order do the results come out, and why?
pairsBind :: [Int] -> String -> [(Int, Char)]
-- SOLUTION-BEGIN
pairsBind xs ys =
  xs >>= \x ->
  ys >>= \y ->
  return (x, y)
-- SOLUTION-END

steps :: IORef [String] -> IO Int
steps ref = do
  record ref "open"
  n <- fmap length (readIORef ref)
  record ref ("count " ++ show n)
  return n

-- - [ ] **g** Rewrite `steps` without `do`. It mixes a statement without
-- `<-` and one with, in IO. The log must come out in the same order.
stepsBind :: IORef [String] -> IO Int
-- SOLUTION-BEGIN
stepsBind ref =
  record ref "open" >>
  fmap length (readIORef ref) >>= \n ->
  record ref ("count " ++ show n) >>
  return n
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: from >>= to do
-- ---------------------------------------------------------------------

reportLine :: String -> Maybe String
reportLine name =
  managerOf name >>= \m ->
  emailOf m >>= \e ->
  return (name ++ " reports to " ++ m ++ " <" ++ e ++ ">")

-- - [ ] **h** Rewrite `reportLine` using `do`, without `>>=`.
reportLineDo :: String -> Maybe String
-- SOLUTION-BEGIN
reportLineDo name = do
  m <- managerOf name
  e <- emailOf m
  return (name ++ " reports to " ++ m ++ " <" ++ e ++ ">")
-- SOLUTION-END

parseTransfer :: String -> Int -> Either String Int
parseTransfer s balance =
  parseIntE s >>= \amount ->
  checkPositive amount >>
  checkFunds balance amount >>
  return (balance - amount)

-- - [ ] **i** Rewrite `parseTransfer` using `do`, without `>>=` or `>>`.
-- `amount` is used by the lines after it. Why can it be, and which lambda
-- is it the argument of in the original?
parseTransferDo :: String -> Int -> Either String Int
-- SOLUTION-BEGIN
parseTransferDo s balance = do
  amount <- parseIntE s
  checkPositive amount
  checkFunds balance amount
  return (balance - amount)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: patterns that can fail
-- ---------------------------------------------------------------------

-- - [ ] **j** Keep the values inside the Justs, in order, using `do` in the
-- list monad with the pattern `Just x <- ...`. There must be no explicit
-- case for Nothing. Where does the Nothing case go?
justValues :: [Maybe Int] -> [Int]
-- SOLUTION-BEGIN
justValues ms = do
  Just x <- ms
  return x
-- SOLUTION-END

-- - [ ] **k** The first two elements of a list, or Nothing if there are
-- fewer than two. Use `do` in Maybe with a pattern that can fail:
-- start from `Just xs`.
firstTwoDo :: [a] -> Maybe (a, a)
-- SOLUTION-BEGIN
firstTwoDo xs = do
  (x : y : _) <- Just xs
  return (x, y)
-- SOLUTION-END

-- - [ ] **l** Now desugar exercise k by hand: `>>=`, a lambda and a `case`
-- with an explicit failure branch for Maybe. No `do`.
firstTwoBind :: [a] -> Maybe (a, a)
-- SOLUTION-BEGIN
firstTwoBind xs =
  Just xs >>= \v -> case v of
    (x : y : _) -> return (x, y)
    _ -> Nothing
-- SOLUTION-END

-- MENTOR: The tests cannot tell the forms apart. Read the code: exercises a to g must contain no `do`; h, i, j and k must contain no `>>=` or `>>`; l must contain neither `do` nor `fail`. Do not accept `foo = originalFunction`.
-- MENTOR: "do is syntax only": ask the learner for the type of a `do` block and where it comes from. Ask why a single do block cannot mix a Maybe statement and an Either statement (point them at the type of >>=, not at a rule).
-- MENTOR: Exercise i: ask which lambda `amount` is the parameter of and why later lines can see it. Exercise d: ask what the difference is between `let x = e` and `x <- e` in terms of the type of x.
-- MENTOR: Exercises j and k: ask what happens when the pattern does not match, in Maybe and in lists. Then ask what should happen in IO, and have them try it in GHCi with a failing pattern (they should look up MonadFail on Hoogle). Ask why Either has no MonadFail instance.
-- MENTOR: Exercise e: ask what the last statement of a block has to be, and whether it has to be `return`. Common mistake: wrapping an already-monadic value in another `return`. Let the type error teach it.
-- MENTOR: Exercise f/g: ask the learner to predict the order of results or log lines from the desugared code before running it.

-- Test harness for the IO exercise.
runSteps :: (IORef [String] -> IO Int) -> IO ([String], Int)
runSteps f = do
  ref <- newIORef []
  n <- f ref
  logged <- readIORef ref
  pure (logged, n)

fullEnv :: Env
fullEnv =
  [ ("host", "example.com")
  , ("port", "8080")
  , ("scheme", "https")
  , ("timeout", "30")
  , ("retries", "3")
  , ("price", "20")
  , ("qty", "3")
  ]

main :: IO ()
main =
  runChecks "Set 9 / B_DoDesugaring"
    [ check "worked example" (hostAndPort fullEnv) (hostAndPortBind fullEnv)
    , check "worked example (result)" (Just ("example.com", 8080)) (hostAndPortBind fullEnv)
    , check "worked example (missing)" Nothing (hostAndPortBind [("host", "x")])
    , check "a" (Just (30, 3)) (timeoutAndRetriesBind fullEnv)
    , check "a (missing second)" Nothing (timeoutAndRetriesBind [("timeout", "30")])
    , check "a (missing first)" Nothing (timeoutAndRetriesBind [("retries", "3")])
    , check "a (not a number)" Nothing (timeoutAndRetriesBind [("timeout", "soon"), ("retries", "3")])
    , check "b" (Just "https://example.com:8080") (endpointBind fullEnv)
    , check "b (no scheme)" Nothing (endpointBind (filter ((/= "scheme") . fst) fullEnv))
    , check "b (bad port)" Nothing (endpointBind (("port", "x") : filter ((/= "port") . fst) fullEnv))
    , check "c" (Right 70) (withdrawBind 100 30)
    , check "c (not positive)" (Left "amount must be positive") (withdrawBind 100 0)
    , check "c (insufficient)" (Left "insufficient funds") (withdrawBind 100 150)
    , check "c (order of checks)" (Left "amount must be positive") (withdrawBind (-10) 0)
    , check "d" (Just 66) (orderTotalBind fullEnv)
    , check "d (missing)" Nothing (orderTotalBind [("price", "20")])
    , check "d (matches original)" (orderTotal fullEnv) (orderTotalBind fullEnv)
    , check "e" (Right (1, 5)) (parseRangeBind "1" "5")
    , check "e (empty range)" (Left "empty range") (parseRangeBind "5" "1")
    , check "e (equal)" (Right (3, 3)) (parseRangeBind "3" "3")
    , check "e (first bad)" (Left "not a number: x") (parseRangeBind "x" "y")
    , check "e (second bad)" (Left "not a number: y") (parseRangeBind "1" "y")
    , check "f" [(1, 'a'), (1, 'b'), (2, 'a'), (2, 'b')] (pairsBind [1, 2] "ab")
    , check "f (empty)" [] (pairsBind [] "ab")
    , checkIO "g" (["open", "count 1"], 1) (runSteps stepsBind)
    , checkIO "g (original)" (["open", "count 1"], 1) (runSteps steps) -- check "g (original)"
    , check "h" (Just "ann reports to bob <bob@example.com>") (reportLineDo "ann")
    , check "h (no manager)" Nothing (reportLineDo "cat")
    , check "h (no email)" Nothing (reportLineDo "eve")
    , check "i" (Right 70) (parseTransferDo "30" 100)
    , check "i (not a number)" (Left "not a number: x") (parseTransferDo "x" 100)
    , check "i (not positive)" (Left "amount must be positive") (parseTransferDo "0" 100)
    , check "i (insufficient)" (Left "insufficient funds") (parseTransferDo "500" 100)
    , check "j" [1, 3] (justValues [Just 1, Nothing, Just 3])
    , check "j (all nothing)" [] (justValues [Nothing, Nothing])
    , check "j (empty)" [] (justValues [])
    , check "k" (Just (1 :: Int, 2)) (firstTwoDo [1, 2, 3])
    , check "k (exactly two)" (Just ('a', 'b')) (firstTwoDo "ab")
    , check "k (one)" Nothing (firstTwoDo "a")
    , check "k (empty)" Nothing (firstTwoDo ([] :: [Int]))
    , check "l" (Just (1 :: Int, 2)) (firstTwoBind [1, 2, 3])
    , check "l (one)" Nothing (firstTwoBind "a")
    , check "l (empty)" Nothing (firstTwoBind ([] :: [Int]))
    ]

-- $> main
