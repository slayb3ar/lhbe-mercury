-- | Set 7, Module C: Kinds
--
-- Values have types: @3 :: Int@. Types have /kinds/, which say how a type
-- is used. Ask GHCi with @:kind@ (or @:k@).
--
-- > Int          :: Type              -- a type that values can have
-- > Maybe        :: Type -> Type      -- needs one type to become a Type
-- > Maybe Int    :: Type
-- > Either       :: Type -> Type -> Type
-- > Either Int   :: Type -> Type
--
-- @Type@ (written @*@ in older material) is the kind of types that have
-- values. A type such as @Maybe@ is a /type constructor/: applying it to a
-- type gives a new type, so it works like a function on types. Only kind
-- @Type@ can be the type of a value; @Maybe@ alone cannot.
--
-- Classes have kinds too. @Show :: Type -> Constraint@: give it a type and
-- you get a constraint, the thing that goes left of @=>@.
--
-- GHCi may print @*@ for @Type@. The tests accept either.
module Set07.C_Kinds where

import Data.Kind (Constraint, Type)
import Lhbe.Check

-- | Remove spaces and write @*@ as @Type@, so that answers compare fairly.
normKind :: String -> String
normKind = concatMap (\c -> if c == '*' then "Type" else [c]) . filter (/= ' ')

-- | A tree with one type parameter.
data Tree a = Leaf | Node (Tree a) a (Tree a)

-- | A result with a failure type and a success type.
data Result e a = Failure e | Success a

-- | Holds a value inside any type constructor @f@. The kinds are written
-- out, so GHC does not have to guess them.
newtype Wrapper (f :: Type -> Type) (a :: Type) = Wrapper (f a)

unwrap :: Wrapper f a -> f a
unwrap (Wrapper x) = x

-- ---------------------------------------------------------------------
-- Worked example (done for you)
-- ---------------------------------------------------------------------

-- The kind of @Maybe@ and of @Maybe Int@.
kindOfMaybe :: String
kindOfMaybe = "Type -> Type"

kindOfMaybeInt :: String
kindOfMaybeInt = "Type"

-- ---------------------------------------------------------------------
-- Exercises: kinds of types
-- ---------------------------------------------------------------------

-- - [ ] **a** The kind of each of these, in order: @Bool@, @Maybe@,
-- @Maybe Bool@, @Either String@, @Either@, @Either String Bool@. Check each
-- with `:kind` in GHCi.
kindsA :: [String]
kindsA = todo

-- - [ ] **b** The kind of each of these types defined above, in order:
-- @Tree@, @Result@, @Result String@, @Wrapper@, @Wrapper Maybe@,
-- @Wrapper Maybe Int@.
kindsB :: [String]
kindsB = todo

-- - [ ] **c** For each of these types, can a VALUE have exactly that type
-- (so a function could take one as an argument)? In order: @Maybe@,
-- @Maybe Int@, @Either Int@, @Either Int Bool@, @[]@, @[Int]@,
-- @Tree@, @Tree Bool@. Answer by reasoning from the kinds, then check with
-- `:kind`.
valuesHaveType :: [Bool]
valuesHaveType = todo

-- ---------------------------------------------------------------------
-- Exercises: using kinds in code
-- ---------------------------------------------------------------------

-- - [ ] **d** Wrap the number 3 in a `Wrapper` around `Maybe`.
wrappedMaybe :: Wrapper Maybe Int
wrappedMaybe = todo

-- - [ ] **e** Wrap the number 5 in a `Wrapper` around @Either String@. It
-- should be a success. Notice that @Either String@ has the kind
-- @Type -> Type@ that `Wrapper` requires.
wrappedEither :: Wrapper (Either String) Int
wrappedEither = todo

-- - [ ] **f** Wrap the number 5 in a `Wrapper` around the pair type
-- @(,) String@, with the label @"tag"@. The type is a pair with a String and
-- the wrapped type. Which component of the pair does the type variable
-- stand for?
wrappedPair :: Wrapper ((,) String) Int
wrappedPair = todo

-- ---------------------------------------------------------------------
-- Exercises: kinds of classes and constraints
-- ---------------------------------------------------------------------

-- - [ ] **g** The kind of each of these classes, in order: @Show@, @Eq@,
-- @Num@, @Functor@, @Foldable@. Check each with `:kind`. @Functor@ and
-- @Foldable@ are not like the first three; say what that means for the
-- types you can use them with.
kindsOfClasses :: [String]
kindsOfClasses = todo

-- | A constraint synonym: a name for a pair of constraints.
type Printable a = (Show a, Ord a)

-- - [ ] **h** Say what the largest amount is, as @"max: "@ followed by the
-- number, using `Printable` in the signature. Assume the list is not empty.
-- Is the signature below accepted by GHC? What did it expand to?
describeMax :: Printable a => [a] -> String
describeMax = todo

-- - [ ] **i** The kind of `Printable`. Check with `:kind`.
kindOfPrintable :: String
kindOfPrintable = todo

-- - [ ] **j** The number of items inside a `Wrapper`, for any type
-- constructor @f@ that is Foldable. Use `unwrap` and `length`. Notice that
-- the constraint is on @f@, not on the item type.
countWrapped :: Foldable f => Wrapper f a -> Int
countWrapped = todo


main :: IO ()
main =
  runChecks "Set 7 / C_Kinds"
    [ check "a" (map normKind ["Type", "Type -> Type", "Type", "Type -> Type", "Type -> Type -> Type", "Type"]) (map normKind kindsA)
    , check "b" (map normKind ["Type -> Type", "Type -> Type -> Type", "Type -> Type", "(Type -> Type) -> Type -> Type", "Type -> Type", "Type"]) (map normKind kindsB)
    , check "c" [False, True, False, True, False, True, False, True] valuesHaveType
    , check "d" (Just 3) (unwrap wrappedMaybe)
    , check "e" (Right 5) (unwrap wrappedEither)
    , check "f" ("tag", 5) (unwrap wrappedPair)
    , check "g" (map normKind ["Type -> Constraint", "Type -> Constraint", "Type -> Constraint", "(Type -> Type) -> Constraint", "(Type -> Type) -> Constraint"]) (map normKind kindsOfClasses)
    , check "h" "max: 9" (describeMax [3, 9, 4 :: Int])
    , check "h (strings)" "max: \"b\"" (describeMax ["a", "b"])
    , check "i" (normKind "Type -> Constraint") (normKind kindOfPrintable)
    , check "j" 3 (countWrapped (Wrapper [1, 2, 3 :: Int]))
    , check "j (maybe)" 1 (countWrapped (Wrapper (Just 'x')))
    , check "j (empty)" 0 (countWrapped (Wrapper (Nothing :: Maybe Int)))
    ]

-- $> main
