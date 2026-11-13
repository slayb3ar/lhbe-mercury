-- | Set 8, Module B: Parse, don't validate
--
-- A /validation/ function inspects a value and answers @Bool@. The answer is
-- then forgotten: nothing in the types stops later code from using the
-- unchecked value.
--
-- A /parsing/ function returns a /more precise type/ that can only hold good
-- values, wrapped in @Maybe@ or @Either@ for failure:
--
-- > validatePort :: Int -> Bool
-- > parsePort    :: Int -> Maybe Port
--
-- Code that takes a @Port@ needs no further checking: the type is the
-- proof. This is "make illegal states unrepresentable".
--
-- Tools used here:
--
-- * a @newtype@ with a /smart constructor/ (a parsing function) that is the
--   only intended way to build it;
-- * a type that is structurally incapable of the bad state, such as a
--   non-empty list;
-- * a sum type instead of several optional fields.
--
-- In a real project the raw constructors would be hidden by a module
-- export list. Here everything lives in one file, so the discipline is
-- yours: build these types only through your parsers.
module Set08.B_ParseDontValidate where

import Data.Char (isAlphaNum, isDigit, isSpace, toLower)
import Data.Either (isRight)
import Data.List (dropWhileEnd)
import Lhbe.Check

-- Types (all given).

newtype Port = Port Int deriving (Show, Eq)

newtype Age = Age Int deriving (Show, Eq)

newtype Username = Username String deriving (Show, Eq)

newtype Email = Email String deriving (Show, Eq)

newtype Phone = Phone String deriving (Show, Eq)

data NonEmptyList a = NonEmptyList a [a] deriving (Show, Eq)

data Role = Admin | Member | Guest deriving (Show, Eq)

data Contact
  = ByEmail Email
  | ByPhone Phone
  | ByBoth Email Phone
  deriving (Show, Eq)

data RawForm = RawForm
  { rawUsername :: String
  , rawEmail :: String
  , rawAge :: String
  } deriving (Show, Eq)

data Registration = Registration
  { regUsername :: Username
  , regEmail :: Email
  , regAge :: Age
  } deriving (Show, Eq)

-- Helpers (all given).

trim :: String -> String
trim = dropWhileEnd isSpace . dropWhile isSpace

neToList :: NonEmptyList a -> [a]
neToList (NonEmptyList x xs) = x : xs

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Validation: answers Bool, then the knowledge is gone. Any caller can still
-- pass 0 or -5 to describeEndpoint, and nothing forces the check to happen.
isValidPort :: Int -> Bool
isValidPort n = n >= 1 && n <= 65535

describeEndpoint :: String -> Int -> String
describeEndpoint host port = host ++ ":" ++ show port

-- Parsing: the result type carries the proof.
parsePort :: Int -> Maybe Port
parsePort n
  | n >= 1 && n <= 65535 = Just (Port n)
  | otherwise = Nothing

-- This function needs no check and cannot be given a bad port (as long as
-- Ports are only built with parsePort).
describeEndpointP :: String -> Port -> String
describeEndpointP host (Port n) = host ++ ":" ++ show n

-- ---------------------------------------------------------------------
-- Exercises: smart constructors
-- ---------------------------------------------------------------------

-- - [ ] **a** Parse an age: whole years from 0 to 150, both ends included.
parseAge :: Int -> Maybe Age
-- SOLUTION-BEGIN
parseAge n
  | n >= 0 && n <= 150 = Just (Age n)
  | otherwise = Nothing
-- SOLUTION-END

-- - [ ] **b** Parse a list into a NonEmptyList. The empty list is not one.
parseNonEmpty :: [a] -> Maybe (NonEmptyList a)
-- SOLUTION-BEGIN
parseNonEmpty [] = Nothing
parseNonEmpty (x : xs) = Just (NonEmptyList x xs)
-- SOLUTION-END

-- - [ ] **c** The first element of a NonEmptyList. Notice what is missing
-- from the type compared to `head`.
neHead :: NonEmptyList a -> a
-- SOLUTION-BEGIN
neHead (NonEmptyList x _) = x
-- SOLUTION-END

-- - [ ] **d** The largest element of a NonEmptyList. The result is a plain
-- `a`, not a `Maybe a`. Use `neToList` and `maximum`. Why is that safe now?
neMaximum :: Ord a => NonEmptyList a -> a
-- SOLUTION-BEGIN
neMaximum ne = maximum (neToList ne)
-- SOLUTION-END

-- - [ ] **e** Parse an email: it must have exactly one '@', with something
-- before it and something after it. Anything else is `Left "invalid email"`.
parseEmail :: String -> Either String Email
-- SOLUTION-BEGIN
parseEmail s = case break (== '@') s of
  (local, '@' : domain)
    | not (null local), not (null domain), '@' `notElem` domain -> Right (Email s)
  _ -> Left "invalid email"
-- SOLUTION-END

-- - [ ] **f** Parse a username. Parsing may also /normalise/: trim spaces
-- from both ends (use `trim`), lower-case it, and only then check that the
-- result has 3 to 16 characters, all letters or digits (`isAlphaNum`).
-- Otherwise `Left "username must be 3 to 16 letters or digits"`.
parseUsername :: String -> Either String Username
-- SOLUTION-BEGIN
parseUsername raw
  | length name >= 3 && length name <= 16 && all isAlphaNum name = Right (Username name)
  | otherwise = Left "username must be 3 to 16 letters or digits"
  where
    name = map toLower (trim raw)
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: types that cannot hold bad states
-- ---------------------------------------------------------------------

-- - [ ] **g** Parse a role from "admin", "member" or "guest" (lower case
-- only). Anything else is Nothing.
parseRole :: String -> Maybe Role
-- SOLUTION-BEGIN
parseRole "admin" = Just Admin
parseRole "member" = Just Member
parseRole "guest" = Just Guest
parseRole _ = Nothing
-- SOLUTION-END

-- - [ ] **h** The permissions of each role: Admin gets read, write and
-- delete; Member gets read and write; Guest gets read (in that order). Do
-- NOT use a wildcard `_` pattern. What would GHC tell you if we added a
-- fourth role? (Try it, with -Wincomplete-patterns.)
permissions :: Role -> [String]
-- SOLUTION-BEGIN
permissions Admin = ["read", "write", "delete"]
permissions Member = ["read", "write"]
permissions Guest = ["read"]
-- SOLUTION-END

-- - [ ] **i** Parse a phone number: 7 to 15 digits and nothing else. Any
-- other input is `Left "invalid phone"`.
parsePhone :: String -> Either String Phone
-- SOLUTION-BEGIN
parsePhone s
  | all isDigit s && length s >= 7 && length s <= 15 = Right (Phone s)
  | otherwise = Left "invalid phone"
-- SOLUTION-END

-- - [ ] **j** A form has an email field and a phone field; either may be
-- left empty (""), but not both. A filled-in field must parse (use
-- `parseEmail` and `parsePhone`). If both are bad, report the email error.
-- With neither, `Left "need an email or a phone number"`. Compare the
-- `Contact` type with a record of two `Maybe` fields: how many states does
-- each have, and how many are legal?
parseContact :: String -> String -> Either String Contact
-- SOLUTION-BEGIN
parseContact email phone = case (null email, null phone) of
  (True, True) -> Left "need an email or a phone number"
  (False, True) -> ByEmail <$> parseEmail email
  (True, False) -> ByPhone <$> parsePhone phone
  (False, False) -> ByBoth <$> parseEmail email <*> parsePhone phone
-- SOLUTION-END

-- ---------------------------------------------------------------------
-- Exercises: putting parsers together
-- ---------------------------------------------------------------------

-- Given: parse an age typed as text, using your parseAge.
ageFromString :: String -> Either String Age
ageFromString s
  | not (null s) && all isDigit s =
      let n = read s :: Integer
      in if n <= 150
           then maybe (Left "age out of range") Right (parseAge (fromInteger n))
           else Left "age out of range"
  | otherwise = Left "age must be a whole number"

-- - [ ] **k** Parse a whole registration form with your `parseUsername` and
-- `parseEmail` and the given `ageFromString`. Use the <$> / <*> pattern from
-- module A. When several fields are bad, which error does the caller see?
parseRegistration :: RawForm -> Either String Registration
-- SOLUTION-BEGIN
parseRegistration form =
  Registration
    <$> parseUsername (rawUsername form)
    <*> parseEmail (rawEmail form)
    <*> ageFromString (rawAge form)
-- SOLUTION-END

-- - [ ] **l** Recover a Bool-style validator from your parser: is this
-- string a valid email? Use `isRight`. Then ask yourself whether you could
-- go the other way and write `parseEmail` from `validateEmail` alone.
validateEmail :: String -> Bool
-- SOLUTION-BEGIN
validateEmail s = isRight (parseEmail s)
-- SOLUTION-END

-- MENTOR: Worked example: ask "who is responsible for calling isValidPort, and what happens when a new caller forgets?" Then ask what the type of describeEndpointP proves that describeEndpoint's does not. The learner should say it in their own words.
-- MENTOR: Constructors: ask what stops a caller from writing `Age (-5)` directly, and what a module could do about it. Let them discover export lists (or look them up); do not hand over the syntax.
-- MENTOR: Exercise l: ask what information the Bool threw away and whether parseEmail can be written from validateEmail. This is the heart of the module.
-- MENTOR: Exercise j: ask the learner to write the two-Maybe-field record alternative, list every combination of its fields, and mark which are legal. Ask what a later reader of the code gets from the Contact type that they would not get from a comment.
-- MENTOR: Exercise f: trap. If the length is checked before trimming, "  ab " passes. Ask the learner to say the order of the steps and why the order matters. Exercise h: ask what a wildcard pattern does to the compiler's help when a new role is added.
-- MENTOR: Exercise k: ask which error the caller sees when several fields are bad and why. Ask whether showing all errors at once would be better for the user, and what in module A would let us do that.

main :: IO ()
main =
  runChecks "Set 8 / B_ParseDontValidate"
    [ check "worked example" (Just (Port 8080)) (parsePort 8080)
    , check "worked example (zero)" Nothing (parsePort 0)
    , check "a" (Just (Age 36)) (parseAge 36)
    , check "a (zero)" (Just (Age 0)) (parseAge 0)
    , check "a (150)" (Just (Age 150)) (parseAge 150)
    , check "a (negative)" Nothing (parseAge (-1))
    , check "a (too old)" Nothing (parseAge 151)
    , check "b" (Just (NonEmptyList (1 :: Int) [2, 3])) (parseNonEmpty [1, 2, 3])
    , check "b (single)" (Just (NonEmptyList 'x' "")) (parseNonEmpty "x")
    , check "b (empty)" Nothing (parseNonEmpty ([] :: [Int]))
    , check "c" 'x' (neHead (NonEmptyList 'x' "yz"))
    , check "c (single)" (7 :: Int) (neHead (NonEmptyList 7 []))
    , check "d" (9 :: Int) (neMaximum (NonEmptyList 3 [9, 2]))
    , check "d (single)" 'a' (neMaximum (NonEmptyList 'a' ""))
    , check "d (first largest)" (5 :: Int) (neMaximum (NonEmptyList 5 [1, 2]))
    , check "e" (Right (Email "ada@example.com")) (parseEmail "ada@example.com")
    , check "e (no at)" (Left "invalid email") (parseEmail "ada.example.com")
    , check "e (no local)" (Left "invalid email") (parseEmail "@example.com")
    , check "e (no domain)" (Left "invalid email") (parseEmail "ada@")
    , check "e (two ats)" (Left "invalid email") (parseEmail "a@b@c")
    , check "e (empty)" (Left "invalid email") (parseEmail "")
    , check "f" (Right (Username "ada99")) (parseUsername "ada99")
    , check "f (normalised)" (Right (Username "ada99")) (parseUsername "  Ada99 ")
    , check "f (trim before length)" (Left "username must be 3 to 16 letters or digits") (parseUsername "  ab  ")
    , check "f (too long)" (Left "username must be 3 to 16 letters or digits") (parseUsername "abcdefghijklmnopq")
    , check "f (longest)" (Right (Username "abcdefghijklmnop")) (parseUsername "abcdefghijklmnop")
    , check "f (inner space)" (Left "username must be 3 to 16 letters or digits") (parseUsername "a b c")
    , check "f (symbol)" (Left "username must be 3 to 16 letters or digits") (parseUsername "ada_99")
    , check "g" (Just Admin) (parseRole "admin")
    , check "g (member)" (Just Member) (parseRole "member")
    , check "g (guest)" (Just Guest) (parseRole "guest")
    , check "g (unknown)" Nothing (parseRole "root")
    , check "g (case)" Nothing (parseRole "Admin")
    , check "h" ["read", "write", "delete"] (permissions Admin)
    , check "h (member)" ["read", "write"] (permissions Member)
    , check "h (guest)" ["read"] (permissions Guest)
    , check "i" (Right (Phone "5551234")) (parsePhone "5551234")
    , check "i (dash)" (Left "invalid phone") (parsePhone "555-1234")
    , check "i (short)" (Left "invalid phone") (parsePhone "123456")
    , check "i (long)" (Left "invalid phone") (parsePhone "1234567890123456")
    , check "i (longest)" (Right (Phone "123456789012345")) (parsePhone "123456789012345")
    , check "i (empty)" (Left "invalid phone") (parsePhone "")
    , check "j" (Right (ByEmail (Email "ada@example.com"))) (parseContact "ada@example.com" "")
    , check "j (phone only)" (Right (ByPhone (Phone "5551234"))) (parseContact "" "5551234")
    , check "j (both)" (Right (ByBoth (Email "ada@example.com") (Phone "5551234"))) (parseContact "ada@example.com" "5551234")
    , check "j (neither)" (Left "need an email or a phone number") (parseContact "" "")
    , check "j (bad email)" (Left "invalid email") (parseContact "nope" "5551234")
    , check "j (bad phone)" (Left "invalid phone") (parseContact "ada@example.com" "abc")
    , check "j (phone only, bad)" (Left "invalid phone") (parseContact "" "abc")
    , check "j (both bad)" (Left "invalid email") (parseContact "nope" "abc")
    , check "k" (Right (Registration (Username "ada99") (Email "ada@example.com") (Age 36))) (parseRegistration (RawForm "Ada99" "ada@example.com" "36"))
    , check "k (bad username)" (Left "username must be 3 to 16 letters or digits") (parseRegistration (RawForm "a" "ada@example.com" "36"))
    , check "k (bad email)" (Left "invalid email") (parseRegistration (RawForm "ada99" "nope" "36"))
    , check "k (bad age)" (Left "age must be a whole number") (parseRegistration (RawForm "ada99" "ada@example.com" "x"))
    , check "k (oversized age)" (Left "age out of range") (ageFromString (show (2 * (toInteger (maxBound :: Int) + 1) + 36)))
    , check "k (huge age)" (Left "age out of range") (ageFromString (replicate 100 '9'))
    , check "k (age range)" (Left "age out of range") (parseRegistration (RawForm "ada99" "ada@example.com" "200"))
    , check "k (first error wins)" (Left "username must be 3 to 16 letters or digits") (parseRegistration (RawForm "a" "nope" "x"))
    , check "l" True (validateEmail "ada@example.com")
    , check "l (bad)" False (validateEmail "ada@")
    ]

-- $> main
