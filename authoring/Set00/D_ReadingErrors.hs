-- | Set 0, Module D: Reading compiler errors
--
-- Error messages are not a sign that you failed. They are the quickest
-- feedback you will get, and they usually say exactly what is wrong and
-- where. Most beginners read only the first line, or just notice "red". In
-- this module you practice reading the whole message.
--
-- For each question below: type the snippet into GHCi (or paste it into a
-- scratch file), read the full error, then answer by setting the exercise
-- to the letter of the best option. The exact wording of messages differs
-- slightly between GHC versions, so trust the message you actually see.
module Set00.D_ReadingErrors where

import Lhbe.Check

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- Snippet: @1 + True@
-- Question: which is the main problem?
--   a) 1 is not a valid number
--   b) True is not a number, so + cannot add it to 1
--   c) + cannot be used in GHCi
-- The message talks about "No instance for (Num Bool)". 'Num' is the class
-- of types that support +, and Bool is not one of them. Answer: b.
exampleAnswer :: Char
exampleAnswer = 'b'

-- ---------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------

-- - [ ] **a** Snippet: @not 5@
-- Which type does the message complain about?
--   a) Int   b) Bool   c) Char
exA :: Char
-- SOLUTION-BEGIN
exA = 'b'
-- SOLUTION-END

-- - [ ] **b** Snippet: @True && 'x'@
-- The message says it "couldn't match" two types. Which type did GHC find
-- that it did NOT want?
--   a) Bool   b) Char   c) Int
exB :: Char
-- SOLUTION-BEGIN
exB = 'b'
-- SOLUTION-END

-- - [ ] **c** Snippet: @"abc" + 1@
-- Which type does not support +?
--   a) Int   b) Bool   c) String (shown as [Char])
exC :: Char
-- SOLUTION-BEGIN
exC = 'c'
-- SOLUTION-END

-- - [ ] **d** Snippet: @lenght "abc"@ (a typo for `length`)
-- What kind of error is it?
--   a) a type mismatch
--   b) a name GHC does not know
--   c) a missing bracket
exD :: Char
-- SOLUTION-BEGIN
exD = 'b'
-- SOLUTION-END

-- - [ ] **e** In GHCi, run @:t max 3@ and read the whole answer, including
-- the part before the arrow. `max` takes two numbers, but you gave it one.
-- What is @max 3@?
--   a) a number
--   b) a function still waiting for one more number
--   c) an error value
exE :: Char
-- SOLUTION-BEGIN
exE = 'b'
-- SOLUTION-END

-- MENTOR: Don't confirm answers. Ask the learner to read the relevant part of the message aloud and point to the word that told them.
-- MENTOR: Exercises a-e are multiple choice, so guessing can pass. Use the transparent-uncertainty habit: ask "I'm not too sure / pretty sure / no idea?" for each.
-- MENTOR: Verify these against the GHC version the learner has. Messages differ slightly across versions; if the evidence points to a different answer, fix the exercise.

main :: IO ()
main =
  runChecks "Set 0 / D_ReadingErrors"
    [ check "a" 'b' exA
    , check "b" 'b' exB
    , check "c" 'c' exC
    , check "d" 'b' exD
    , check "e" 'b' exE
    ]

-- $> main
