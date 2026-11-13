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

-- - [ ] **a** The text "Goodbye, Ada." for the name "Ada".
farewell :: String -> String
farewell = todo

-- - [ ] **b** The action that says the farewell. Mirror `greetWith`, and
-- reuse `farewell`.
farewellWith :: (String -> IO ()) -> String -> IO ()
farewellWith = todo

-- - [ ] **c** One invoice line: @invoiceLine "Widget" 3@ is "Widget x3".
-- The quantity is an Int, so it needs converting.
invoiceLine :: String -> Int -> String
invoiceLine = todo

-- - [ ] **d** The action that says one invoice line.
printInvoiceLine :: (String -> IO ()) -> String -> Int -> IO ()
printInvoiceLine = todo

-- - [ ] **e** Say "Total: " followed by the sum of the prices.
-- @reportTotal say [10, 20, 30]@ says "Total: 60".
reportTotal :: (String -> IO ()) -> [Int] -> IO ()
reportTotal = todo

-- - [ ] **f** Say the greeting, then the farewell. Use `andThen`.
welcomeAndFarewell :: (String -> IO ()) -> String -> IO ()
welcomeAndFarewell = todo

-- - [ ] **g** A whole receipt as one String: one invoice line per item,
-- separated by a newline, with no newline after the last line.
-- @receiptText [("Widget", 3), ("Gadget", 1)]@ is "Widget x3\nGadget x1".
-- An empty list gives "". Find the joining function on Hoogle by its type.
receiptText :: [(String, Int)] -> String
receiptText = todo

-- - [ ] **h** Say the whole receipt in a single call to `say`.
printReceipt :: (String -> IO ()) -> [(String, Int)] -> IO ()
printReceipt = todo

-- - [ ] **i** A real program: greet "Ada" using the real `putStrLn`.
-- Run it in GHCi (just type @welcome@) and watch it print.
welcome :: IO ()
welcome = todo

-- - [ ] **j** The same with the name left open. The type of the whole
-- expression is the clue: what is the type of @greetWith putStrLn@?
greetPrinter :: String -> IO ()
greetPrinter = todo

-- - [ ] **k** Say "<item>: <n> in stock" when the quantity is above zero,
-- otherwise "<item>: out of stock". Both branches of the `if` must be
-- actions.
reportStock :: (String -> IO ()) -> String -> Int -> IO ()
reportStock = todo

-- - [ ] **l** Stretch: take any action and make a new action that runs it
-- twice.
twice :: IO () -> IO ()
twice = todo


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
    , check "i" True (welcome `seq` True)
    , check "j" True (greetPrinter `seq` True)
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
