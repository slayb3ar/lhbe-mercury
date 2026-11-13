-- | Set 2, Module D: Basics of do notation
--
-- A @do@ block writes several steps in order, one per line, lined up in a
-- column. The block is itself an action, and the type of its last line is
-- its type.
--
-- Three kinds of line:
--
-- > do
-- >   say "Hello"            -- a step: run this action
-- >   name <- ask            -- run ask, call its RESULT name
-- >   let n = length name    -- name a value; nothing is run
-- >   pure n                 -- the last line: the result
--
-- If @ask :: IO String@ then after @name <- ask@ the name @name@ has type
-- @String@. With @let name = ask@ the name has the type @IO String@: it is
-- the action itself, not run. The two sides of @<-@ have different types.
-- This is one way to use an IO result, not the only way: fmap transforms
-- results inside IO, and >>= passes them to the next action (later sets).
-- There is no general pure extraction from IO String to String.
--
-- @pure x@ is an action that does nothing and gives @x@ as its result.
--
-- Instead of the real @getLine :: IO String@, our functions take an @ask@
-- argument, so the tests can supply answers.
module Set02.D_DoBasics where

import Data.Char (toUpper)
import Data.IORef
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Run @ask@ and call the String it gives @name@; then say a greeting.
-- @say@ stands in for putStrLn, as in module A.
greetUser :: IO String -> (String -> IO ()) -> IO ()
greetUser ask say = do
  name <- ask
  say ("Hello, " ++ name ++ "!")

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Ask for a name, then say "Goodbye, <name>.".
farewellUser :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
farewellUser ask say = do
  name <- ask
  say ("Goodbye, " ++ name ++ ".")
-- SOLUTION-END

-- - [ ] **b** No asking here: say the company name, then say
-- "Invoice #" followed by the number. Two steps, one after the other.
invoiceHeader :: (String -> IO ()) -> String -> Int -> IO ()
-- SOLUTION-BEGIN
invoiceHeader say company n = do
  say company
  say ("Invoice #" ++ show n)
-- SOLUTION-END

-- - [ ] **c** Ask for a name, turn it into capitals with `let` and
-- `toUpper`, then say "Hello, <NAME>!". Why `let` and not `<-` for the
-- capitals?
shoutGreeting :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
shoutGreeting ask say = do
  name <- ask
  let loud = map toUpper name
  say ("Hello, " ++ loud ++ "!")
-- SOLUTION-END

-- - [ ] **d** Ask for a name and say "<name> has <n> letters", where n is
-- the length of the name.
nameLength :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
nameLength ask say = do
  name <- ask
  let n = length name
  say (name ++ " has " ++ show n ++ " letters")
-- SOLUTION-END

-- - [ ] **e** Ask twice: first the given name, then the family name. Say
-- them with a space between, given name first.
fullName :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
fullName ask say = do
  given <- ask
  family <- ask
  say (given ++ " " ++ family)
-- SOLUTION-END

-- - [ ] **f** Look at `greetUser`. Write the type of each of these as a
-- String, as GHCi prints it (use a typed hole or GHCi to find out):
-- 1. `ask`  2. `name`  3. `"Hello, " ++ name ++ "!"`
-- 4. `say ("Hello, " ++ name ++ "!")`
exF :: [String]
-- SOLUTION-BEGIN
exF = ["IO String", "String", "String", "IO ()"]
-- SOLUTION-END

-- - [ ] **g** Ask for an age and say "adult" if it is 18 or more,
-- otherwise "minor". The age arrives as a String.
describeAge :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
describeAge ask say = do
  text <- ask
  let age = read text :: Int
  if age >= 18
    then say "adult"
    else say "minor"
-- SOLUTION-END

-- - [ ] **h** An action that asks for an age and gives it back as an Int.
-- The last line of the block is the result. Use `pure`.
askAge :: IO String -> IO Int
-- SOLUTION-BEGIN
askAge ask = do
  text <- ask
  pure (read text)
-- SOLUTION-END

-- - [ ] **i** Ask for two ages, using your `askAge`, and say their total
-- as text. Which side of `<-` is the Int on?
totalAges :: IO String -> (String -> IO ()) -> IO ()
-- SOLUTION-BEGIN
totalAges ask say = do
  a <- askAge ask
  b <- askAge ask
  say (show (a + b))
-- SOLUTION-END

-- - [ ] **j** Stretch: ask for an item, then for a quantity (an Int).
-- Say "Ordered <qty> x <item>" and also give the quantity back as the
-- result of the whole action.
orderLine :: IO String -> (String -> IO ()) -> IO Int
-- SOLUTION-BEGIN
orderLine ask say = do
  item <- ask
  qtyText <- ask
  let qty = read qtyText :: Int
  say ("Ordered " ++ show qty ++ " x " ++ item)
  pure qty
-- SOLUTION-END

-- MENTOR: Must-cover: the type on each side of `<-` differs from `let`. In the worked example have the learner swap `<-` for `let` and read the error, then ask "what is the type of name now, and how do you know?"
-- MENTOR: Ask for the type of `ask` and of `name` in every exercise before moving on. If they cannot say, use a typed hole in `say _` and read it.
-- MENTOR: Exercise c/d: ask "why can't we use <- for `length name`?" Let the learner try it and read the error. Ask what the right-hand side of <- must be.
-- MENTOR: Exercise h/j: ask "what is the type of the last line, and what is the type of the whole block?" Watch for `return` borrowed from elsewhere; ask what they know about it and how they could check.
-- MENTOR: Exercise i: ask the learner to say the type of `askAge ask` and then the type of `a`. Then ask where the Int went, compared with `ask` returning a String.

main :: IO ()
main =
  runChecks "Set 2 / D_DoBasics"
    [ checkIO "a" ["Goodbye, Ada."] (runWith ["Ada"] farewellUser)
    , checkIO "b" ["ACME", "Invoice #7"] (captureOutput (\say -> invoiceHeader say "ACME" 7))
    , checkIO "c" ["Hello, ADA!"] (runWith ["Ada"] shoutGreeting)
    , checkIO "d" ["Ada has 3 letters"] (runWith ["Ada"] nameLength)
    , checkIO "e" ["Ada Lovelace"] (runWith ["Ada", "Lovelace"] fullName)
    , check "f" ["IO String", "String", "String", "IO ()"] exF
    , checkIO "g" ["adult"] (runWith ["20"] describeAge)
    , checkIO "g (boundary)" ["adult"] (runWith ["18"] describeAge) -- check "g (boundary)"
    , checkIO "g (minor)" ["minor"] (runWith ["17"] describeAge) -- check "g (minor)"
    , checkIO "h" (30, []) (runWithResult ["30"] (\ask _ -> askAge ask))
    , checkIO "i" ["42"] (runWith ["20", "22"] totalAges)
    , checkIO "j" (3, ["Ordered 3 x Widget"]) (runWithResult ["Widget", "3"] orderLine)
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
