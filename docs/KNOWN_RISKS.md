# Known risks

Every module was written without a compiler and checked by reading. These are
the constructs the authors were least sure of. Work through them on the first
`tools/verify.sh` run, then delete the entries you confirm. The most likely
failures are at the top.

## Cross-cutting assumptions

| Assumption | Where it matters | If wrong |
| --- | --- | --- |
| `-fdefer-type-errors` turns ambiguity and missing-instance errors into catchable runtime exceptions | Set01 A, Set04 E, Set06 B, Set06 D | Remove the pragma: the module still works but becomes all-or-nothing |
| `-fdefer-typed-holes` makes holes warnings, not errors | Set01 B | Same |
| `ghciwatch --enable-eval` runs `-- $> main` on each reload | All | Use `./run-fallback.sh` and type `main` |
| `show (typeOf x)` prints `[Char]` for String and `(Int,Bool)` for pairs | Set01 A | Adjust expected strings in `hasType` tests |
| `Check.hs` compiles as written | All | Everything fails: fix this first |

## Per set

**Set 0 and 1.** Set00 D: error-message questions assume the wording of recent
GHC versions. Set01 A: see the cross-cutting table.

**Set 2.**
- C g, E k: `read "010" :: Int` is 10.
- C i, j: `2 ^ 64 :: Integer` with a defaulted exponent; `sum (map read xs :: [Double]) / fromIntegral (length xs)`.
- A i, j: checks use `seq` on an IO value; they only prove the exercise is no longer `todo`.
- D (and Set 3 D): the `scripted` helper uses `head`, which may warn on newer GHC.

**Set 3.**
- C g: guards inside a `case` alternative (layout).
- A l: the stub declares `data Priority = ReplaceMe`; the test never touches the constructors.

**Set 4.**
- E (all): uses `-fdefer-type-errors` and `-Wredundant-constraints`. Only
  exercises d, e and k fail their tests when wrong. Exercises a, b, c, f, g
  and j pass either way, so the mentor must read the code. Whether GHC defers
  the missing-instance and missing-constraint errors this way is about 85% sure.
- E c: uses only `>=`, so `Eq` is unused rather than implied by `Ord`.
- A f: assumes `hiding` also removes the qualified name, and an unqualified
  import also provides the module-qualified name.
- D b: the `0.29 * 100` rounding test relies on floating-point behaviour.

**Set 5.**
- A m: expected `show` text for a record with a negative field is from memory.
- B c, d: `Invoice{..}` as an expression with where-bound variables, and
  `Invoice{amountCents = ..., ..}`.
- B k: `DuplicateRecordFields` with `c.name` from `OverloadedRecordDot`.
- B l: `NamedFieldPuns` is in GHC2021, so it is not a "new" extension.

**Set 6.**
- B h: `fromIntegral @Int @Double` assumes type variables are ordered `a` then `b`.
- B a, b, k: `read "007"` parsing as 7; a huge `read @Int` string wrapping.
- D (all): pattern literals and test literals rely on `OverloadedStrings` resolving as expected. D f: `length ("hello" :: String)`.

**Set 7.**
- A j item 5: `foldr' (\x _ -> x) 0 [1, undefined]` raising an exception.
- A k: the test cannot tell `foldl'` from `foldl`; the mentor reads the code.
- C: exact `:kind` output for classes like `Foldable` can vary by GHC version
  (answers are normalised for `*` vs `Type`). C c: `Wrapper ((,) String) Int` syntax.

**Set 8.**
- C j, l, m, n: stubs put placeholder `data` declarations next to `todo`
  functions. Design exercises are tested only through behaviour.

**Set 9.**
- D: the `MyState` Applicative is a one-line nested `case` inside a lambda
  (implicit layout block closing at `)`); `localScopeDemo` uses a `where`-bound `do`.
- B g, l: mixes `>>=` and `>>` without parentheses (checked by fixity only).
- B j, k: rely on `MonadFail` for lists and `Maybe`.

**Set 10.**
- A: `except`, `catchE`, `withExceptT` in transformers' `Control.Monad.Trans.Except`;
  `liftMaybe` is hand-written. A f depends on `Alternative (MaybeT IO)`. A k, l rely on layout and handler typing.
- B: imports `Control.Monad.Trans.RWS.Strict` qualified and checks `runRWS`
  returning `(a, s, w)`. B k depends on counting `lift (lift get)`.
- C: stubs `type Parser = Maybe` and `type Job = Maybe` must typecheck against
  tests; the `<|>` backtracking test relies on `Alternative (StateT s Maybe)`;
  assumes `StateT (..)` and `WriterT (..)` export `runStateT` and `runWriterT`.
