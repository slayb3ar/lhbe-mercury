-- | Set 4, Module A: Controlling imports and exports
--
-- Code is organised in /modules/. An /import/ makes names from another
-- module visible in this one. There are a few forms:
--
-- > import Data.Char (toUpper)          -- import list: only toUpper
-- > import qualified Data.List as L     -- everything, but used as L.sort
-- > import Data.Maybe hiding (fromJust)  -- everything except fromJust
--
-- An /export list/ is the matching tool on the other side: a module can
-- choose which of its names other modules may use:
--
-- > module Accounts (Account, mkAccount) where
--
-- Here the type @Account@ is exported but not its constructors (that would
-- be @Account(..)@).
--
-- The Prelude is imported into every module automatically, unless you write
-- your own @import Prelude ...@ line.
--
-- Look at the imports at the top of this file; the exercises use them.
-- Some exercises ask you to predict what is in scope. Try your prediction
-- in a scratch file before you trust it.
module Set04.A_ImportsExports where

import Prelude hiding (lookup)
import Data.Char (isDigit, toUpper)
import qualified Data.Char as C
import Data.List (nub, sortOn)
import qualified Data.List as L
import Data.Maybe (fromMaybe)
import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- toUpper is in scope because of the import list on the Data.Char line.
shout :: String -> String
shout name = map toUpper name

-- sort is NOT in scope by itself; it was imported qualified, so it is
-- written L.sort.
loudSorted :: [String] -> [String]
loudSorted names = L.sort (map shout names)

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Keep only the digits of a String. Find the right name among
-- the imports at the top.
digitsOnly :: String -> String
-- SOLUTION-BEGIN
digitsOnly s = filter isDigit s
-- SOLUTION-END

-- - [ ] **b** Sort the numbers and remove duplicates, using the qualified
-- names @L.sort@ and @L.nub@.
uniqueSorted :: [Int] -> [Int]
-- SOLUTION-BEGIN
uniqueSorted xs = L.nub (L.sort xs)
-- SOLUTION-END

-- - [ ] **c** Sort (name, balance) pairs by balance, smallest first. Use
-- the name that is imported without a qualifier.
byBalance :: [(String, Int)] -> [(String, Int)]
-- SOLUTION-BEGIN
byBalance accounts = sortOn snd accounts
-- SOLUTION-END

-- - [ ] **d** Count the upper-case letters in a String. @isUpper@ lives in
-- Data.Char, but is not in the import list. How can you reach it?
countUpper :: String -> Int
-- SOLUTION-BEGIN
countUpper s = length (filter C.isUpper s)
-- SOLUTION-END

-- - [ ] **e** The first line of this file hides the Prelude's @lookup@, so
-- that we may define our own below. Ours gives the account holder's name,
-- or "unknown" if the id is not in the list. Use the Prelude's version
-- through its qualified name in Data.List. (After solving it, delete the
-- @hiding (lookup)@ part, read the error, and put it back.)
lookup :: Int -> [(Int, String)] -> String
-- SOLUTION-BEGIN
lookup accountId holders = fromMaybe "unknown" (L.lookup accountId holders)
-- SOLUTION-END

-- Not a test of your code, a test of your prediction. This block is a
-- hypothetical module with these imports:
--
-- > import Data.Char (toUpper)
-- > import qualified Data.List as L
-- > import Data.Maybe hiding (fromJust)
--
-- ... and it is about to use each of the names below.

-- - [ ] **f** For each name in this order, is it in scope in that module?
-- Answer True or False for:
-- @toUpper@, @isDigit@, @L.sort@, @sort@, @mapMaybe@, @fromJust@,
-- @Data.Maybe.mapMaybe@, @Data.Char.toUpper@.
inScope :: [Bool]
-- SOLUTION-BEGIN
inScope = [True, False, True, False, True, False, True, True]
-- SOLUTION-END

-- - [ ] **g** A module has the unqualified line @import Data.List@ and
-- also uses the Prelude's @map@, which Data.List offers too. Would GHC
-- complain that the name @map@ is ambiguous? (True means: yes, it complains.)
mapIsAmbiguous :: Bool
-- SOLUTION-BEGIN
mapIsAmbiguous = False
-- SOLUTION-END

-- - [ ] **h** Remove spaces from both ends of a String. @dropWhile@ removes
-- from the front; for the back, @dropWhileEnd@ is in Data.List. Use
-- @C.isSpace@ for the test.
trim :: String -> String
-- SOLUTION-BEGIN
trim s = L.dropWhileEnd C.isSpace (dropWhile C.isSpace s)
-- SOLUTION-END

-- Imagine a module @Accounts@ that contains the definition below and the
-- export list @module Accounts (Account, mkAccount) where@.

data Account = Account String Int
  deriving (Eq, Show) -- ignore this line for now; Module C covers it

-- - [ ] **i** In another module that imports @Accounts@, can you do each of
-- these? In order: (1) mention the type @Account@ in a signature,
-- (2) call @mkAccount@, (3) write the expression @Account "ada" 5@,
-- (4) pattern match on @Account name balance@.
canUse :: [Bool]
-- SOLUTION-BEGIN
canUse = [True, True, False, False]
-- SOLUTION-END

-- - [ ] **j** What would @Account(..)@ in the export list export?
-- A: the type name only. B: the type and all its constructors.
-- C: every function in the module. Answer with the letter.
exportsDotDot :: Char
-- SOLUTION-BEGIN
exportsDotDot = 'B'
-- SOLUTION-END

-- - [ ] **k** Write @mkAccount@: it makes an account, but only when the
-- name is not empty and the balance is not negative. Otherwise it gives
-- Nothing. (With the constructor hidden, this is the only way in.)
mkAccount :: String -> Int -> Maybe Account
-- SOLUTION-BEGIN
mkAccount name balance
  | null name = Nothing
  | balance < 0 = Nothing
  | otherwise = Just (Account name balance)
-- SOLUTION-END

-- - [ ] **l** Suppose we add the unqualified line @import Data.List@ to the
-- top of THIS file, keeping everything else. Data.List also has a @lookup@.
-- Would the use of @lookup@ in the tests be ambiguous? (True: yes.)
lookupWouldClash :: Bool
-- SOLUTION-BEGIN
lookupWouldClash = True
-- SOLUTION-END

-- MENTOR: Make sure the learner has tried each answer in f, g, i and l in a scratch file or GHCi rather than guessing. Ask "how would we find that out?" before they answer.
-- MENTOR: Exercise f: the surprising items are the qualified names under `hiding` and under an import list. Ask where `Data.Maybe.fromJust` comes from and what `hiding` does to it.
-- MENTOR: Exercise g: ask "what is the difference between two modules offering the same name and two modules offering different things with the same name?" Have them find where Prelude's map and Data.List's map are defined.
-- MENTOR: Export lists (i, j, k): ask what could go wrong in the rest of the program if `Account` were exported with its constructor, and who is responsible for the "name is not empty" promise.
-- MENTOR: Ask the learner when they would choose an import list, `qualified`, or `hiding`, and what a reader of the file learns from each. Also ask what is at risk with a bare `import Data.List`.
-- MENTOR: Exercise e: confirm they deleted `hiding (lookup)` and read the full ambiguity error, which names both candidates.

main :: IO ()
main =
  runChecks "Set 4 / A_ImportsExports"
    [ check "a" "122" (digitsOnly "a1b22")
    , check "a (edge)" "" (digitsOnly "")
    , check "b" [1, 2, 3] (uniqueSorted [3, 1, 3, 2])
    , check "b (edge)" [] (uniqueSorted [])
    , check "c" [("b", 2), ("a", 5), ("c", 5)] (byBalance [("a", 5), ("b", 2), ("c", 5)])
    , check "d" 4 (countUpper "HeLLo wOrld")
    , check "d (digits)" 1 (countUpper "A1b2")
    , check "e" "Bo" (lookup 2 [(1, "Ada"), (2, "Bo")])
    , check "e (missing)" "unknown" (lookup 9 [(1, "Ada")])
    , check "e (empty)" "unknown" (lookup 1 [])
    , check "f" [True, False, True, False, True, False, True, True] inScope
    , check "g" False mapIsAmbiguous
    , check "h" "hi there" (trim "  hi there  ")
    , check "h (all spaces)" "" (trim "   ")
    , check "h (inner kept)" "a b" (trim "a b ")
    , check "i" [True, True, False, False] canUse
    , check "j" 'B' exportsDotDot
    , check "k" (Just (Account "ada" 10)) (mkAccount "ada" 10)
    , check "k (empty name)" Nothing (mkAccount "" 5)
    , check "k (negative)" Nothing (mkAccount "bo" (-1))
    , check "k (zero ok)" (Just (Account "bo" 0)) (mkAccount "bo" 0)
    , check "l" True lookupWouldClash
    ]

-- $> main
