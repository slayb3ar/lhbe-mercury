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
farewellUser = todo

-- - [ ] **b** No asking here: say the company name, then say
-- "Invoice #" followed by the number. Two steps, one after the other.
invoiceHeader :: (String -> IO ()) -> String -> Int -> IO ()
invoiceHeader = todo

-- - [ ] **c** Ask for a name, turn it into capitals with `let` and
-- `toUpper`, then say "Hello, <NAME>!". Why `let` and not `<-` for the
-- capitals?
shoutGreeting :: IO String -> (String -> IO ()) -> IO ()
shoutGreeting = todo

-- - [ ] **d** Ask for a name and say "<name> has <n> letters", where n is
-- the length of the name.
nameLength :: IO String -> (String -> IO ()) -> IO ()
nameLength = todo

-- - [ ] **e** Ask twice: first the given name, then the family name. Say
-- them with a space between, given name first.
fullName :: IO String -> (String -> IO ()) -> IO ()
fullName = todo

-- - [ ] **f** Look at `greetUser`. Write the type of each of these as a
-- String, as GHCi prints it (use a typed hole or GHCi to find out):
-- 1. `ask`  2. `name`  3. `"Hello, " ++ name ++ "!"`
-- 4. `say ("Hello, " ++ name ++ "!")`
exF :: [String]
exF = todo

-- - [ ] **g** Ask for an age and say "adult" if it is 18 or more,
-- otherwise "minor". The age arrives as a String.
describeAge :: IO String -> (String -> IO ()) -> IO ()
describeAge = todo

-- - [ ] **h** An action that asks for an age and gives it back as an Int.
-- The last line of the block is the result. Use `pure`.
askAge :: IO String -> IO Int
askAge = todo

-- - [ ] **i** Ask for two ages, using your `askAge`, and say their total
-- as text. Which side of `<-` is the Int on?
totalAges :: IO String -> (String -> IO ()) -> IO ()
totalAges = todo

-- - [ ] **j** Stretch: ask for an item, then for a quantity (an Int).
-- Say "Ordered <qty> x <item>" and also give the quantity back as the
-- result of the whole action.
orderLine :: IO String -> (String -> IO ()) -> IO Int
orderLine = todo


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
