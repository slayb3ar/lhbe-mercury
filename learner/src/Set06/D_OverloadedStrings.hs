{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -fdefer-type-errors #-}
-- | Set 6, Module D: OverloadedStrings
--
-- Normally a string literal like @"abc"@ always has type @String@. With the
-- extension @OverloadedStrings@ (switched on at the top of this file) a
-- literal means @fromString "abc"@, which can have ANY type that has an
-- instance of the class @IsString@:
--
-- > class IsString a where
-- >   fromString :: String -> a
--
-- So the same literal can be a @String@ in one place and a type of your own
-- in another. The type is chosen by the context. If the context does not
-- decide, the type is ambiguous (see the last module) and you must annotate.
-- The conversion runs when the value is used, and it is ordinary code: it
-- can compute anything.
--
-- String literals in patterns work too, and use @==@ after conversion.
--
-- This module defers type errors, so an ambiguous exercise fails its test
-- instead of stopping the module.
module Set06.D_OverloadedStrings where

import Data.Char (toLower)
import Data.String (IsString (..))
import Lhbe.Check

newtype Email = Email String deriving (Show, Eq)

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- The instance says how to turn a literal into an @Email@.
instance IsString Email where
  fromString s = Email s

-- Here the literal is an @Email@, because the signature says so.
supportEmail :: Email
supportEmail = "support@example.com"

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Write the literal @"help@example.com"@ as an `Email`.
helpDeskEmail :: Email
helpDeskEmail = todo

newtype Currency = Currency String deriving (Show, Eq)

-- - [ ] **b** Write the `IsString` instance for `Currency`, so that the
-- literal @"USD"@ is @Currency "USD"@.
instance IsString Currency where fromString = todo

newtype Username = Username String deriving (Show, Eq)

-- - [ ] **c** Write the `IsString` instance for `Username`. Usernames are
-- case-insensitive, so the instance stores them in lower case. The literal
-- @"Ada"@ must be @Username "ada"@. Find the function in Data.Char.
instance IsString Username where fromString = todo

-- - [ ] **d** Is this the admin user? Match on the literal @"admin"@ in a
-- pattern. What does the pattern do to the literal @"ADMIN"@ written at the
-- call site?
isAdmin :: Username -> Bool
isAdmin = todo

-- - [ ] **e** A value that works at ANY type that has an `IsString`
-- instance: the literal @"beta"@.
tag :: IsString a => a
tag = todo

-- - [ ] **f** The number of characters in @"hello"@, using `length` on the
-- literal directly. A bare literal here has no single obvious type. Try it
-- without an annotation and read the error, then fix it.
literalLength :: Int
literalLength = todo

data Environment = Production | Staging | Unknown String deriving (Show, Eq)

-- - [ ] **g** Write the `IsString` instance for `Environment`: @"prod"@ is
-- `Production`, @"staging"@ is `Staging`, and any other text @t@ is
-- @Unknown t@. Use `case` on the String. It must not crash for any input.
instance IsString Environment where fromString = todo

-- - [ ] **h** One literal, three types: a `String`, a `Username` and an
-- `Email`, all written as @"Ada"@. The signature decides each one.
sameLiteral :: (String, Username, Email)
sameLiteral = todo

-- - [ ] **i** Look up a user's score. The names in the table and the name
-- searched for are all converted by the instance before they are compared.
-- Use `lookup`.
lookupScore :: [(Username, Int)] -> Username -> Maybe Int
lookupScore = todo

-- - [ ] **j** The three environments as a list of literals: @"prod"@,
-- @"dev"@, @"staging"@, in that order. Write only literals in the list.
allEnvs :: [Environment]
allEnvs = todo


main :: IO ()
main =
  runChecks "Set 6 / D_OverloadedStrings"
    [ check "a" (Email "help@example.com") helpDeskEmail
    , check "b" (Currency "USD") "USD"
    , check "b (other)" (Currency "EUR") "EUR"
    , check "c" (Username "ada") "Ada"
    , check "c (already lower)" (Username "bo") "bo"
    , check "c (mixed)" (Username "ada lovelace") "ADA Lovelace"
    , check "d" True (isAdmin (Username "admin"))
    , check "d (literal at call site)" True (isAdmin "ADMIN")
    , check "d (other)" False (isAdmin "bob")
    , check "e" (Email "beta") tag
    , check "e (currency)" (Currency "beta") tag
    , check "e (string)" "beta" (tag :: String)
    , check "f" 5 literalLength
    , check "g" Production "prod"
    , check "g (staging)" Staging "staging"
    , check "g (other)" (Unknown "dev") "dev"
    , check "g (empty)" (Unknown "") ""
    , check "h" ("Ada", Username "ada", Email "Ada") sameLiteral
    , check "i" (Just 5) (lookupScore [("Ada", 5), ("bob", 7)] "ADA")
    , check "i (missing)" Nothing (lookupScore [("Ada", 5)] "cy")
    , check "i (empty)" Nothing (lookupScore [] "ada")
    , check "j" [Production, Unknown "dev", Staging] allEnvs
    ]

-- $> main
