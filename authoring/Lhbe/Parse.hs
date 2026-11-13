-- | Given helpers, not exercise answers. Decimal input with checked bounds.
module Lhbe.Parse (decimalInt) where

import Data.Char (isDigit)

-- Parse into Integer first: readMaybe at Int does NOT check overflow.
decimalInt :: String -> Maybe Int
decimalInt s
  | null s || not (all isDigit s) = Nothing
  | n > toInteger (maxBound :: Int) = Nothing
  | otherwise = Just (fromInteger n)
  where
    n = read s :: Integer
