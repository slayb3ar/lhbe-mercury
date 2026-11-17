-- | Set 2, Module A: Whole programs
--
-- A program is one expression, built from smaller expressions, like
-- everything else so far. Its name is @main@ and its type is @IO ()@.
--
-- A value of type @IO a@ is an /action/: a description of something to do,
-- such as printing. Defining an action does not do it; running it does.
-- The @a@ is the type of the result the action produces. @()@ is the type
-- with only one value, used when there is nothing interesting to produce.
--
-- > putStrLn :: String -> IO ()
--
-- gives an action that prints a String and starts a new line.
--
-- To make the exercises testable, our functions take the printing function
-- as an argument, called @say@. Pass @putStrLn@ to see real output:
-- @greetWith putStrLn "Ada"@. The tests pass a function that records instead.
--
-- To run two actions one after the other, use the provided @andThen@.
-- The next module shows a nicer way to write sequences.
module Set02.A_WholePrograms where

import Data.IORef
import Data.List (intercalate)
import Lhbe.Check

-- Provided: an action that runs the first action, then the second.
andThen :: IO () -> IO () -> IO ()
andThen first second = first >> second

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- A small pure function builds the text...
greeting :: String -> String
greeting name = "Hello, " ++ name ++ "!"

-- ...and a small function turns the text into an action.
-- Every piece has a type: @greeting name@ is a String, and
-- @say (greeting name)@ is an IO ().
greetWith :: (String -> IO ()) -> String -> IO ()
greetWith say name = say (greeting name)

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------
--
-- Replace each `todo` with your implementation of the named function.
-- You may add argument names on the left of `=` as in the worked example.
-- Read arrows from left to right: String -> String takes one String and
-- returns a String; it does not print anything. A result of IO () instead
-- describes an action to run. In these tasks, "say" means call the supplied
-- function `say`, not `putStrLn` directly (except in manual tasks i and j).
-- The checks below show example inputs and expected results; your function
-- must also work for other inputs, not just the names and items shown.

-- - [ ] **a** Implement `farewell`: take a name and return the farewell
-- text as a String. Follow the pure `greeting` example above, but use
-- "Goodbye, " before the name and a full stop after it (not an exclamation
-- mark). Keep the comma and space. Do not print or use IO in this task.
-- @farewell "Ada"@ should return "Goodbye, Ada.";
-- @farewell "Bo"@ should return "Goodbye, Bo.".
farewell :: String -> String
-- SOLUTION-BEGIN
farewell name = "Goodbye, " ++ name ++ "."
-- SOLUTION-END

-- - [ ] **b** Implement `farewellWith`: take a printing function `say`
-- and a name, and return an action that calls `say` once with the text
-- from `farewell`. Mirror `greetWith`; do not rebuild the farewell text.
-- @farewellWith putStrLn "Bo"@ should print Goodbye, Bo. on one line.
farewellWith :: (String -> IO ()) -> String -> IO ()
-- SOLUTION-BEGIN
farewellWith say name = say (farewell name)
-- SOLUTION-END

-- - [ ] **c** Implement `invoiceLine`: take an item name and an Int
-- quantity, and return one String; do not print it.
-- @invoiceLine "Widget" 3@ should return "Widget x3" (one space before x).
-- Convert the quantity to text; zero should appear as 0.
invoiceLine :: String -> Int -> String
-- SOLUTION-BEGIN
invoiceLine name qty = name ++ " x" ++ show qty
-- SOLUTION-END

-- - [ ] **d** Implement `printInvoiceLine`: take `say`, an item name,
-- and a quantity. Reuse `invoiceLine` and return an action that passes its
-- result to `say` once. This is the same pure-text/action split as a/b.
printInvoiceLine :: (String -> IO ()) -> String -> Int -> IO ()
-- SOLUTION-BEGIN
printInvoiceLine say name qty = say (invoiceLine name qty)
-- SOLUTION-END

-- - [ ] **e** Implement `reportTotal`: take `say` and a list of Int
-- prices. Return an action that calls `say` once with "Total: " followed
-- by the sum as text. @reportTotal say [10, 20, 30]@ says "Total: 60".
-- An empty list should say "Total: 0".
reportTotal :: (String -> IO ()) -> [Int] -> IO ()
-- SOLUTION-BEGIN
reportTotal say prices = say ("Total: " ++ show (sum prices))
-- SOLUTION-END

-- - [ ] **f** Implement `welcomeAndFarewell`: take `say` and a name.
-- Reuse `greetWith` and `farewellWith`, joining their actions with `andThen`.
-- When run, the action must say the greeting first, then the farewell,
-- using the same name and the same `say` function for both.
welcomeAndFarewell :: (String -> IO ()) -> String -> IO ()
-- SOLUTION-BEGIN
welcomeAndFarewell say name = andThen (greetWith say name) (farewellWith say name)
-- SOLUTION-END

-- - [ ] **g** Implement `receiptText`: take a list of (item, quantity)
-- pairs and return one String; do not print it. Reuse `invoiceLine` for
-- each pair, preserve the list order, and join the lines with a newline
-- between them, with no newline after the last line.
-- @receiptText [("Widget", 3), ("Gadget", 1)]@ is "Widget x3\nGadget x1".
-- Here \n means a newline character, not a literal backslash and n.
-- An empty list gives ""; one item gives just that invoice line.
-- Find the joining function on Hoogle using String -> [String] -> String
-- (separator, lines, result). Its library type may be more general.
receiptText :: [(String, Int)] -> String
-- SOLUTION-BEGIN
receiptText items = intercalate "\n" (map (\item -> invoiceLine (fst item) (snd item)) items)
-- SOLUTION-END

-- - [ ] **h** Implement `printReceipt`: take `say` and the item pairs.
-- Reuse `receiptText` and pass the whole String to `say` in a single call,
-- rather than calling `say` separately for each item. Even an empty list
-- should call `say` once, with "".
printReceipt :: (String -> IO ()) -> [(String, Int)] -> IO ()
-- SOLUTION-BEGIN
printReceipt say items = say (receiptText items)
-- SOLUTION-END

-- MANUAL i: Define `welcome` as an action that reuses `greetWith` to
-- greet "Ada" using the real `putStrLn`, not a supplied `say` argument.
-- Run it in GHCi (type @welcome@): it should print Hello, Ada! on one line.
-- This is checked by you, not by `main`.
welcome :: IO ()
-- SOLUTION-BEGIN
welcome = greetWith putStrLn "Ada"
-- SOLUTION-END

-- MANUAL j: Define `greetPrinter` by supplying only the printing
-- function to `greetWith`, leaving the name argument for its caller.
-- What is the type of @greetWith putStrLn@? Compare it with the signature
-- below. In GHCi, @greetPrinter "Bo"@ should print Hello, Bo! on one line.
-- This is also checked by you, not by `main`.
greetPrinter :: String -> IO ()
-- SOLUTION-BEGIN
greetPrinter = greetWith putStrLn
-- SOLUTION-END

-- - [ ] **k** Implement `reportStock`: take `say`, an item name, and an
-- Int quantity. Return an action that calls `say` once. For a positive
-- quantity, say "<item>: <n> in stock"; for zero or a negative quantity,
-- say "<item>: out of stock". Replace the placeholders with the actual
-- item and quantity, e.g. "Widget: 5 in stock". Use an `if` whose two
-- branches are actions, as required by the IO () result type.
reportStock :: (String -> IO ()) -> String -> Int -> IO ()
-- SOLUTION-BEGIN
reportStock say item qty =
  if qty > 0
    then say (item ++ ": " ++ show qty ++ " in stock")
    else say (item ++ ": out of stock")
-- SOLUTION-END

-- - [ ] **l** Stretch: implement `twice`. Take an IO () action and use
-- `andThen` to return a new action that runs the supplied action twice,
-- completing the first run before starting the second. It must work for
-- any supplied action, not just printing; you do not need its result.
twice :: IO () -> IO ()
-- SOLUTION-BEGIN
twice action = andThen action action
-- SOLUTION-END

-- MENTOR: Must-cover: `main` is one expression of type IO (). Pick `greetWith putStrLn "Ada"` and ask the learner to write the type of every subexpression, innermost first.
-- MENTOR: Ask "what is the difference between defining an action and running it?" Let the learner find out in GHCi by defining `welcome` and then typing it.
-- MENTOR: Exercise c: expect a type error from `++ qty`. Ask "what is the type of qty?" and "what does ++ want?". Let them find `show` via the error or Hoogle.
-- MENTOR: Exercise k: ask "what is the type of the whole if-expression?" and "what must each branch have in common?" Mirrors Set 0 but now the branches are actions.
-- MENTOR: Manual i/j: run welcome and greetPrinter "Bo". Observe exactly Hello, Ada! and Hello, Bo!, each on its own line. A green main does not assess these tasks.
-- MENTOR: Exercise j: ask the learner to say the type of `greetWith putStrLn` before writing it, then use a typed hole to confirm.
-- MENTOR: Exercise f/l: if the learner tries to write two `say` calls side by side, ask what type that expression would have and where the second result goes.

main :: IO ()
main =
  runChecks "Set 2 / A_WholePrograms"
    [ check "a" "Goodbye, Ada." (farewell "Ada")
    , check "a (other name)" "Goodbye, Bo." (farewell "Bo")
    , checkIO "b" ["Goodbye, Ada."] (captureOutput (\say -> farewellWith say "Ada"))
    , check "c" "Widget x3" (invoiceLine "Widget" 3)
    , check "c (zero)" "Gadget x0" (invoiceLine "Gadget" 0)
    , checkIO "d" ["Widget x3"] (captureOutput (\say -> printInvoiceLine say "Widget" 3))
    , checkIO "e" ["Total: 60"] (captureOutput (\say -> reportTotal say [10, 20, 30]))
    , checkIO "e (edge)" ["Total: 0"] (captureOutput (\say -> reportTotal say [])) -- check "e (edge)"
    , checkIO "f" ["Hello, Ada!", "Goodbye, Ada."] (captureOutput (\say -> welcomeAndFarewell say "Ada"))
    , check "g" "Widget x3\nGadget x1" (receiptText [("Widget", 3), ("Gadget", 1)])
    , check "g (one)" "Widget x3" (receiptText [("Widget", 3)])
    , check "g (edge)" "" (receiptText [])
    , checkIO "h" ["Widget x3\nGadget x1"] (captureOutput (\say -> printReceipt say [("Widget", 3), ("Gadget", 1)]))
    , checkIO "k" ["Widget: 5 in stock"] (captureOutput (\say -> reportStock say "Widget" 5))
    , checkIO "k (zero)" ["Widget: out of stock"] (captureOutput (\say -> reportStock say "Widget" 0)) -- check "k (zero)"
    , checkIO "l" 2 (countRuns twice)
    , checkIO "l (order)" ["x", "y", "x", "y"] (captureOutput (\say -> twice (say "x" `andThen` say "y"))) -- check "l (order)"
    ]

-- Test helpers (not part of the exercises): they run a program with a
-- recording function in place of putStrLn.

captureOutput :: ((String -> IO ()) -> IO ()) -> IO [String]
captureOutput program = do
  ref <- newIORef []
  program (\s -> modifyIORef ref (++ [s]))
  readIORef ref

countRuns :: (IO () -> IO ()) -> IO Int
countRuns wrap = do
  ref <- newIORef (0 :: Int)
  wrap (modifyIORef ref (+ 1))
  readIORef ref

-- $> main
