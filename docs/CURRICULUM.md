# Curriculum

Ten sets, plus a new Set 0 for learners without programming experience. The
order follows Mercury's published LHbE outline (types and tooling first,
then typeclasses and data, then Functor, Applicative, Monad and transformers).
Sets 0 to 10 are all written (45 modules, 540 exercises), except the four
modules that depend on our private codebase (see `DOMAIN_MODULES.md`). Nothing
is established about learner completion time. Compilation and regressions
have been checked on GHC 9.12.4; no set has a completed learner pilot.

Required-path overlay: learner-static/README.md#exercise-order is authoritative for
required versus extension work. The proposed daily budget is in ROLLOUT.md. Set 0 is a
separate prerequisite path. Set04.E and Set07.C plus all labelled Stretch
tasks are mentor-assigned extensions; all other non-stretch tasks are required.
The learner README covers setup and a tooling walkthrough before discovery work. Prerequisite
examples are taught in place: list patterns/recursion in Set02.E and
newtype/type synonyms in Set06.C.
The full existing curriculum below is retained, not expanded with more drills.

**Status key:** Written = authored (historical table labels below).
Technically verified = solution and starter checks pass on the recorded toolchain.
Piloted = learner results recorded, separately; currently none. Never conflate them.

| Set | Theme | Status | Track |
| --- | --- | --- | --- |
| 0 | Programming basics | Written (A to D) | Core |
| 1 | Tooling, types, `map`, operators | Written (A to E) | Core |
| 2 | Whole programs, reasoning with types, `Maybe` | Written (A to E); F needs codebase | Core |
| 3 | Data types, `case`, IO, JSON handler | Written (A to D); E needs codebase | Core |
| 4 | Imports, typeclasses, tests | Written (A to E); F needs codebase | Core |
| 5 | Records, extensions, `$` and `.`, DB model | Written (A to C); D needs codebase | Core |
| 6 | `Either`, ambiguity, `Semigroup`/`Monoid`, parsing | Written (A to E) | Core |
| 7 | `Foldable`, laziness, kinds, `Functor` | Written (A to D) | Engineer |
| 8 | `Applicative`, parse don't validate, modeling | Written (A to C) | Engineer |
| 9 | `Monad`, `Reader`, `Writer`, `State` | Written (A to D) | Engineer |
| 10 | Monad transformers | Written (A to C) | Engineer |

## Written sets

**Set 0** (A_Values, B_Functions, C_Lists, D_ReadingErrors): expressions and
types, defining functions, if/else, lists, strings, tuples, reading compiler
errors. Aim: someone who has never programmed can run GHCi, write small
functions and read an error.

**Set 1** (A_TypeSignatures, B_TypedHoles, C_Hoogle, D_Map,
E_OperatorsAndEta): type signatures, typed holes, Hoogle by type, `map` and
higher-order functions, sections, backticks, eta reduction, defining an operator.

## Sets 2 to 10 (as written)

The tables show each module's planned focus and the must-cover points its
mentor notes carry. Every module follows `AUTHORING_GUIDE.md`. "Domain" means an
exercise grounded in our own codebase or a sandbox app that mirrors it.

### Set 2: Whole programs and `Maybe`

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_WholePrograms | `main :: IO ()` with `putStrLn`; combine small functions into a program | `main` is one expression of type `IO ()`; subexpressions all the way down |
| B_ReasoningWithTypes | Fill in expressions from signatures; type "puzzles" with holes | Type-driven reasoning is the default thinking tool |
| C_InlineAnnotations | `(x :: Int)`, `read`, ambiguous literals | Annotations as a way to ask GHC questions |
| D_DoBasics | `do` blocks in IO, `<-` vs `let` | The type on each side of `<-` differs from `let` |
| E_Maybe | Safe `head`, `lookup`, chaining with `maybe`/`fromMaybe` | Failures as values, not crashes |
| F_FirstRoute | Domain: add a route to the sandbox app | Reading a real codebase for the first time |

### Set 3: Data types, `case`, IO, JSON

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_Enums | Simple sum types, pattern matching | Constructors are values; matching is exhaustive |
| B_ProductsAndSums | Types with fields, `data Shape = Circle .. | Rect ..` | Choosing between sum and product |
| C_CaseAndGuards | `case`, guards, `where` | When to use each; ordering of patterns |
| D_IO | Reading/writing in `IO`, `mapM_`, deciphering `pure ()` | What `IO ()` means and doesn't |
| E_JsonHandler | Domain: a basic JSON handler | Request in, response out, errors as data |

### Set 4: Imports and typeclasses

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_ImportsExports | Qualified imports, import lists, export lists | Controlling what's visible |
| B_Typeclasses | Reading class definitions, operations of `Show`, `Eq`, `Ord` | A class is a set of operations |
| C_InstancesDeriving | Writing `instance`, using `deriving` | Deriving vs hand-written |
| D_NumHierarchy | `Num`, `Integral`, `Fractional`, `fromIntegral` | Why Int and Double didn't mix in Set 0 |
| E_RedundantConstraints | Spot and remove them | Constraints as promises |
| F_Tests | Domain: unit and integration tests in the codebase | Testing as the next feedback layer |

### Set 5: Records and extensions

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_Records | Record syntax, accessors, update | Accessors as functions |
| B_Extensions | `LANGUAGE` pragmas, `RecordWildCards`, `OverloadedRecordDot` | What each extension buys and costs |
| C_DollarAndDot | `($)`, `(.)` and point-free style | Returning to eta reduction from Set 1 |
| D_DbModel | Domain: add a database model | Tying types to storage |

### Set 6: `Either`, ambiguity, `Monoid`

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_Either | Errors with detail; converting `Maybe` to `Either` | Choosing the error type |
| B_AmbiguousTypes | `show (read s)` and friends, `TypeApplications` | Why ambiguity is an error |
| C_SemigroupMonoid | Combining values, `<>`, `mempty`, `mconcat` | Laws as expectations |
| D_OverloadedStrings | String literals as other types | Same literal, different types |
| E_ParsingRoundTrip | Cardinality, totality, parse then print then parse | What a total function guarantees |

### Set 7: `Foldable`, laziness and `Functor`

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_Foldable | `foldr`, `foldl`, `foldl'`, `sum`, `length` on other containers | Differences between the folds |
| B_NonStrict | Thunks, infinite lists, `take` from infinity | Evaluation order is on demand |
| C_Kinds | `Type`, `Constraint`, `Maybe` as a function on types | Kinds as types of types |
| D_Functor | `fmap`, `<$>` on `Maybe`, `Either e`, lists, functions | One idea, many containers |

### Set 8: `Applicative` and modeling

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_Applicative | `pure`, `<*>`, `f <$> a <*> b <*> c` | Independent effects combined |
| B_ParseDontValidate | Return proof, not `Bool` | Make illegal states unrepresentable |
| C_ModelingTheRealWorld | Design types for a domain from a short spec | Types as documentation |

### Set 9: `Monad`

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_Monad | `>>=` and `>>` on `Maybe`, `Either`, lists, `IO` | Dependent effects |
| B_DoDesugaring | Rewrite `do` into `>>=` and back | `do` is syntax only |
| C_Hierarchy | Functor, Applicative, Monad recap | What each can and can't do |
| D_ReaderWriterState | Implement and use `Reader`, `Writer`, `State` | One idea per monad |

### Set 10: Transformers

| Module | Exercises build toward | Must-cover points |
| --- | --- | --- |
| A_MaybeTExceptT | Flatten nested `case` with `MaybeT` and `ExceptT` | Stacks as nesting of effects |
| B_ReaderTStateT | `ReaderT`, `WriterT`, `StateT`, `RWST` | Order of layers matters |
| C_DesignStacks | Design a program as a transformer stack | Choosing the stack from requirements |

## Bonus modules (after Set 10)

Ideas Mercury lists: web framework internals (Yesod, in their case) and
a SQL DSL (Esqueleto). Pick the equivalents that match our own stack.

## Review order

All sets are written, so review in order, compiling and piloting each before
the next (see `ROLLOUT.md`):

1. Sets 0 and 1.
2. Sets 2 and 3, then write the codebase modules (`DOMAIN_MODULES.md`).
3. Sets 4 to 6, which complete the core track.
4. Sets 7 to 10, the engineer track.
