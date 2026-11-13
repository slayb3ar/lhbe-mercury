-- | Set 3, Module D: IO, repetition and @pure ()@
--
-- As in Set 2, our functions take @say :: String -> IO ()@ (standing in for
-- putStrLn) and @ask :: IO String@ (standing in for getLine), so the tests
-- can supply answers and record output.
--
-- To run an action for each element of a list, use @mapM_@. For lists and
-- IO its type is:
--
-- > mapM_ :: (a -> IO b) -> [a] -> IO ()
--
-- The type @IO ()@ says what an action GIVES BACK: nothing interesting. It
-- does not say what the action does: it may print, change something, or do
-- nothing at all.
--
-- @pure ()@ is the action that does nothing and gives back @()@. It is what
-- you write when a branch has nothing to do:
--
-- > if stock < 5 then say "low" else pure ()
--
-- @when :: Bool -> IO () -> IO ()@ (from Control.Monad) is a shorter way to
-- write that. A String inside an @IO String@ can only be reached with
-- @<-@ in a @do@ block, as in Set 2.
module Set03.D_IO where

import Control.Monad (replicateM, when)
import Data.IORef
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Say every message in the list, in order.
sayAll :: (String -> IO ()) -> [String] -> IO ()
sayAll say messages = mapM_ say messages

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Say every number in the list as text, in order.
sayNumbers :: (String -> IO ()) -> [Int] -> IO ()
-- SOLUTION-BEGIN
sayNumbers say numbers = mapM_ (\n -> say (show n)) numbers
-- SOLUTION-END

-- - [ ] **b** Say one line per (name, price) pair, such as "apple: 3". The
-- function you give to `mapM_` takes a pair.
sayPrices :: (String -> IO ()) -> [(String, Int)] -> IO ()
-- SOLUTION-BEGIN
sayPrices say items = mapM_ (\item -> say (fst item ++ ": " ++ show (snd item))) items
-- SOLUTION-END

-- - [ ] **c** An action that does nothing at all. It has the same type as
-- an action that prints. What is the difference?
nothing :: IO ()
-- SOLUTION-BEGIN
nothing = pure ()
-- SOLUTION-END

-- - [ ] **d** Say "low stock" if the stock is below 5, otherwise do
-- nothing. Write it with if/then/else.
warnIfLow :: (String -> IO ()) -> Int -> IO ()
-- SOLUTION-BEGIN
warnIfLow say stock = if stock < 5 then say "low stock" else pure ()
-- SOLUTION-END

-- - [ ] **e** Say "out of stock" if the stock is exactly 0, otherwise do
-- nothing. Use `when` instead of if/else.
warnIfEmpty :: (String -> IO ()) -> Int -> IO ()
-- SOLUTION-BEGIN
warnIfEmpty say stock = when (stock == 0) (say "out of stock")
-- SOLUTION-END

-- - [ ] **f** Write the type of each expression as GHCi would show it when
-- it is used as an IO action, for example "IO Int". Assume
-- @say :: String -> IO ()@.
-- 1. `pure ()`  2. `pure True`  3. `say "hi"`  4. `mapM_ say ["a"]`
exF :: [String]
-- SOLUTION-BEGIN
exF = ["IO ()", "IO Bool", "IO ()", "IO ()"]
-- SOLUTION-END

-- - [ ] **g** Say each item in the list, or say "nothing to do" if the
-- list is empty. Both branches must be actions.
sayOrNothing :: (String -> IO ()) -> [String] -> IO ()
-- SOLUTION-BEGIN
sayOrNothing say items =
  if null items
    then say "nothing to do"
    else mapM_ say items
-- SOLUTION-END

-- - [ ] **h** Ask the given number of times and give back all the answers,
-- in order. Hoogle: @Int -> IO a -> IO [a]@. The result is not ().
askAll :: IO String -> Int -> IO [String]
-- SOLUTION-BEGIN
askAll ask n = replicateM n ask
-- SOLUTION-END

-- - [ ] **i** Ask the given number of times and give back the answers as
-- Ints. Use your `askAll`, then convert.
readAges :: IO String -> Int -> IO [Int]
-- SOLUTION-BEGIN
readAges ask n = do
  answers <- askAll ask n
  pure (map read answers)
-- SOLUTION-END

-- - [ ] **j** Say every message, and give back how many there were.
sayAndCount :: (String -> IO ()) -> [String] -> IO Int
-- SOLUTION-BEGIN
sayAndCount say messages = do
  mapM_ say messages
  pure (length messages)
-- SOLUTION-END

-- - [ ] **k** Say "Proceed? (yes/no)", ask for an answer, and give back
-- True if the answer is exactly "yes", otherwise False.
confirm :: IO String -> (String -> IO ()) -> IO Bool
-- SOLUTION-BEGIN
confirm ask say = do
  say "Proceed? (yes/no)"
  answer <- ask
  pure (answer == "yes")
-- SOLUTION-END

-- - [ ] **l** Stretch: a checkout. Say one line per (name, price) item,
-- such as "apple: 3"; then say "Total: " and the sum of the prices; then
-- use `confirm`; then say "Order placed" if the answer was yes, otherwise
-- "Cancelled".
checkout :: IO String -> (String -> IO ()) -> [(String, Int)] -> IO ()
-- SOLUTION-BEGIN
checkout ask say items = do
  mapM_ (\item -> say (fst item ++ ": " ++ show (snd item))) items
  say ("Total: " ++ show (sum (map snd items)))
  ok <- confirm ask say
  if ok
    then say "Order placed"
    else say "Cancelled"
-- SOLUTION-END

-- MENTOR: Must-cover: what `IO ()` means and does not mean. Ask "what does the () tell us about what an action does?" and have them compare `nothing` with `say "hi"`: same type, different behaviour. Ask what the type does tell us.
-- MENTOR: Must-cover: deciphering `pure ()`. Ask "what is the type of `pure ()` here, and what does it do?" Then ask why the else branch of exercise d needs it: "what is the type of the then branch, and so what must the else branch be?"
-- MENTOR: Ask the learner to write `length ask` (with `ask :: IO String`), read the error, and say in their own words why the String cannot just be used. Then ask how they got at it in exercises i and k.
-- MENTOR: Exercise f: have them use GHCi or a typed hole rather than guess. Ask "what is the type of `mapM_ say ["a"]`, and what would happen if we defined it but never ran it?"
-- MENTOR: Exercise j and k: ask "what is the type of the last line, and what is the type of the whole block?" Check they can say why j returns an Int when `mapM_ say` returns ().
-- MENTOR: Exercise l: ask the learner to read the output list the tests expect and say which line of the code produced each entry, in order.

main :: IO ()
main =
  runChecks "Set 3 / D_IO"
    [ checkIO "a" ["1", "2", "3"] (captureOutput (\say -> sayNumbers say [1, 2, 3]))
    , checkIO "a (edge)" [] (captureOutput (\say -> sayNumbers say [])) -- check "a (edge)"
    , checkIO "b" ["apple: 3", "pear: 5"] (captureOutput (\say -> sayPrices say [("apple", 3), ("pear", 5)]))
    , checkIO "c" () nothing
    , checkIO "c (silent)" [] (captureOutput (\_ -> nothing)) -- check "c (silent)"
    , checkIO "d" ["low stock"] (captureOutput (\say -> warnIfLow say 3))
    , checkIO "d (enough)" [] (captureOutput (\say -> warnIfLow say 7)) -- check "d (enough)"
    , checkIO "d (boundary)" [] (captureOutput (\say -> warnIfLow say 5)) -- check "d (boundary)"
    , checkIO "e" ["out of stock"] (captureOutput (\say -> warnIfEmpty say 0))
    , checkIO "e (some)" [] (captureOutput (\say -> warnIfEmpty say 1)) -- check "e (some)"
    , check "f" ["IO ()", "IO Bool", "IO ()", "IO ()"] exF
    , checkIO "g" ["a", "b"] (captureOutput (\say -> sayOrNothing say ["a", "b"]))
    , checkIO "g (empty)" ["nothing to do"] (captureOutput (\say -> sayOrNothing say [])) -- check "g (empty)"
    , checkIO "h" (["a", "b"], []) (runWithResult ["a", "b", "c"] (\ask _ -> askAll ask 2))
    , checkIO "h (zero)" ([], []) (runWithResult ["a"] (\ask _ -> askAll ask 0)) -- check "h (zero)"
    , checkIO "i" ([30, 25], []) (runWithResult ["30", "25"] (\ask _ -> readAges ask 2))
    , checkIO "j" (2, ["a", "b"]) (runWithResult [] (\_ say -> sayAndCount say ["a", "b"]))
    , checkIO "j (edge)" (0, []) (runWithResult [] (\_ say -> sayAndCount say [])) -- check "j (edge)"
    , checkIO "k" (True, ["Proceed? (yes/no)"]) (runWithResult ["yes"] confirm)
    , checkIO "k (no)" (False, ["Proceed? (yes/no)"]) (runWithResult ["no"] confirm) -- check "k (no)"
    , checkIO "k (other)" (False, ["Proceed? (yes/no)"]) (runWithResult ["Yes"] confirm) -- check "k (other)"
    , checkIO "l" ["apple: 3", "pear: 5", "Total: 8", "Proceed? (yes/no)", "Order placed"] (runWith ["yes"] (\ask say -> checkout ask say [("apple", 3), ("pear", 5)]))
    , checkIO "l (cancelled)" ["apple: 3", "Total: 3", "Proceed? (yes/no)", "Cancelled"] (runWith ["no"] (\ask say -> checkout ask say [("apple", 3)])) -- check "l (cancelled)"
    , checkIO "l (empty)" ["Total: 0", "Proceed? (yes/no)", "Order placed"] (runWith ["yes"] (\ask say -> checkout ask say [])) -- check "l (empty)"
    ]

-- Test helpers (not part of the exercises). They supply a list of answers
-- to ask, and record what is said.

scripted :: [String] -> IO (IO String)
scripted inputs = do
  ref <- newIORef inputs
  let next = do
        remaining <- readIORef ref
        writeIORef ref (drop 1 remaining)
        pure (head remaining)
  pure next

captureOutput :: ((String -> IO ()) -> IO ()) -> IO [String]
captureOutput program = do
  ref <- newIORef []
  program (\s -> modifyIORef ref (++ [s]))
  readIORef ref

runWithResult :: [String] -> (IO String -> (String -> IO ()) -> IO a) -> IO (a, [String])
runWithResult inputs program = do
  ask <- scripted inputs
  ref <- newIORef []
  result <- program ask (\s -> modifyIORef ref (++ [s]))
  out <- readIORef ref
  pure (result, out)

runWith :: [String] -> (IO String -> (String -> IO ()) -> IO ()) -> IO [String]
runWith inputs program = do
  (_, out) <- runWithResult inputs program
  pure out

-- $> main
