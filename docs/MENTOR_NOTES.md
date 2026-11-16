# Mentor notes (generated from `-- MENTOR:` comments)

Do not edit by hand. Regenerate only in an isolated author copy with `uv run tools/build.py --force`.


## Set00.A_Values

- Exercise e/f/g: ask "how do we know this is the expression and not just the answer typed in?" Stub answers like `False` pass the test; only reading the code reveals them.
- Exercise j: the type error is the lesson. Ask the learner to read it aloud and say what Int and Double each refer to.
- Exercise n: GHCi prints [Char] because String is only a synonym. Do not explain it; ask "what could that mean?" and "where could we look?".
- Check the learner has ghciwatch (or at least GHCi) visible at all times. If they alt-tab to see test output, fix this first.

## Set00.B_Functions

- Exercise e/f: learners often reach for `abs`/`max`. Fine; ask what the types of those are and how they would find them (Hoogle).
- Exercise j/k: a good moment to ask "what is the type of the whole if-expression?" and "what must both branches have in common?"
- Exercise l: ask "what is the type of `double (double x)`, piece by piece?" Seeds reasoning with types.
- Watch for brackets and commas in calls (e.g. `add(1, 2)`); this is the commonest first-week stumble.

## Set00.C_Lists

- Exercise d: ask what happens for a one-element list and how the learner knows without running it (drop with a negative count).
- Exercise e: `head`/`tail`/`init` crash on []. Do not teach totality yet; just ask "what would happen for an empty list, and how could we find out?"
- Exercise e: the type [a] -> [a] is the learner's first polymorphic signature. Ask "what do we know about the function from the type alone?" and let them reach "it can't invent new elements."
- Exercise f: expect a Double/Int type error. Ask the learner to point to the exact sub-expression and its type.

## Set00.D_ReadingErrors

- Don't confirm answers. Ask the learner to read the relevant part of the message aloud and point to the word that told them.
- Exercises a-e are multiple choice, so guessing can pass. Use the transparent-uncertainty habit: ask "I'm not too sure / pretty sure / no idea?" for each.
- Verify these against the GHC version the learner has. Messages differ slightly across versions; if the evidence points to a different answer, fix the exercise.

## Set01.A_TypeSignatures

- First check the flag works as described: with a signature missing, the module should still load, the test shows [!] with an exception, and the compiler shows an ambiguity warning. If the module refuses to load instead, remove the OPTIONS_GHC pragma; the exercises still work but become all-or-nothing.
- The tests can only force a signature where the code is still polymorphic without one (every exercise here is, on purpose). If you add an exercise whose body is fully monomorphic (e.g. only Bool or String operations), the test passes with no signature and the learner can skip it; check those in PR review.
- Ask the learner to translate each requested use into a signature BEFORE checking with :t, and give a confidence level. Do not imply that the implementation uniquely determines the requested concrete type.
- Exercise e: `Num a => [a] -> a` is a valid, more general signature. Explain that this lesson deliberately requests concrete types to practise signature syntax; the test checks that requirement, not all valid Haskell types. Ask which restriction comes from the task and which relationship comes from the code.
- Exercise g: parentheses in a type are the first real surprise. Ask what `Int -> Int -> Int` vs `(Int -> Int) -> Int` each mean.
- Exercise k: ask the learner to read the signature aloud as English, then say what they could learn about `exK` from the type alone.

## Set01.B_TypedHoles

- Check the flag works: an expression with `_` should compile with a warning showing "Found hole" and the rest of the module should still run. If not, remove the OPTIONS_GHC pragma.
- Ask "what is the type of that hole?" and "how do you know?" every time. The habit matters more than the answer.
- Exercise b: several functions fit (reverse, id, tail...). Ask how the goal narrows it and how we'd search for "the function that reverses".
- Exercise e: both orders typecheck. The tests distinguish them (11 vs 12). Ask the learner to predict which fails before running.
- Exercise g: the first hole is [Int] -> [Int]; filling it with `map _` creates a new hole of type Int -> Int. This is the key moment: holes nest.
- Look for learners filling holes by guessing and re-running. Redirect: read the hole type first, then decide.

## Set01.C_Hoogle

- Ask the learner to show a Hoogle query and explain why a candidate fits. If type search is unhelpful, encourage generalizing the query or using documentation keywords; do not require a particular result ranking.
- Exercises a, e, f, i: compare the requested signature with the library's more general type. Explain specialization without demanding mastery of Foldable or typeclasses yet. A different displayed type is not a failed search.
- Exercise a deliberately excludes empty lists. Ask what the documentation says about maximum [] and why there is no biggest Int in an empty list. Do not invent a default value.
- Exercises b, c, d, i: several candidates have compatible types. Ask how documentation and examples distinguish them; in d, contrast filter with takeWhile.
- Exercise j combines zip with range syntax. Do not claim no single library function can do this. Explain that zip stops at the shorter input, so a finite input works with infinite positions.
- Exercise k: the type shows the Maybe argument's position, but the type alone does not prove how the default Int is used. Confirm the behaviour and order from documentation and examples.
- Exercises g, h, l: read precise library semantics for whitespace, ASCII digits versus other numeric characters, and separators rather than inferring them from function names.

## Set01.D_Map

- Let the learner derive "map applies the function to each element" from examples a-g. Don't state it. Ask "what do all these have in common?"
- Exercise h/j: ask "what in the type tells us there is only one sensible way to write this?" This is the first taste of parametricity.
- Exercise k: ask the learner to say the type of `map double` and of `map (map double)`. Piece by piece, not the whole.
- Exercise l: expect struggle with the lambda syntax. Use typed holes inside the lambda rather than giving the form.
- The learner should be able to explain, without being asked, why `map double` (not `map (double x)`) is passed.

## Set01.E_OperatorsAndEta

- Exercise d: if the learner writes `(-10)` the type error is the lesson. Ask them to read it and say what `(-10)` is.
- Exercise b vs c: the section's side matters. Ask the learner to say each section as a lambda.
- Exercises i-m: tests pass for the unreduced form. Verify the reduced form in the PR. Ask "why can we remove xs?" and "why can't we remove n in k?" (hint: the type of map (+ n) is a function waiting for the list, but `n` is used inside, so it stays).
- Exercise g: watch for the learner reaching for `$` or `.` from elsewhere. Ask what type `|>` has and how it differs from function application.
- Operator fixity: ask what would go wrong in exercise h if `|>` bound tighter than function application.

## Set02.A_WholePrograms

- Must-cover: `main` is one expression of type IO (). Pick `greetWith putStrLn "Ada"` and ask the learner to write the type of every subexpression, innermost first.
- Ask "what is the difference between defining an action and running it?" Let the learner find out in GHCi by defining `welcome` and then typing it.
- Exercise c: expect a type error from `++ qty`. Ask "what is the type of qty?" and "what does ++ want?". Let them find `show` via the error or Hoogle.
- Exercise k: ask "what is the type of the whole if-expression?" and "what must each branch have in common?" Mirrors Set 0 but now the branches are actions.
- Manual i/j: run welcome and greetPrinter "Bo". Observe exactly Hello, Ada! and Hello, Bo!, each on its own line. A green main does not assess these tasks.
- Exercise j: ask the learner to say the type of `greetWith putStrLn` before writing it, then use a typed hole to confirm.
- Exercise f/l: if the learner tries to write two `say` calls side by side, ask what type that expression would have and where the second result goes.

## Set02.B_ReasoningWithTypes

- Must-cover: type-driven reasoning is the default tool. For every exercise ask "what is the result type, and which values in scope can build it?" before the learner types any code.
- Exercise g: the type allows two different functions. Ask "how many functions have this type?" and "so what tells us which one we want?" (the description, and the tests: types narrow, they do not decide).
- Ask the learner to try writing a function of type `a -> b` and to say, in their own words, why nothing sensible fits. Don't explain; ask what values of type `b` they have.
- Exercises e and i: have them use a typed hole and read the reported type before choosing. Ask "what did the hole tell you that you did not already know?"
- Exercises c, d, k: ask whether the type variable letters matter (could we rename a to z?). Ask what the repeated letter in `a -> a -> a` promises.

## Set02.C_InlineAnnotations

- Must-cover: annotations are a way to ask GHC questions. After each answer ask "how could we check the type of that subexpression?" and have them try `:t (read "5" :: Int)` and `:t (read "5")` in GHCi.
- Remove the annotation: numeric defaulting lets show (read s + 1) compile. Then compile f s = show (read s) in a source module: this is ambiguous. Ask which Num constraint enabled the former default, and repair the latter with an annotation.
- Exercise b: ask what "2" gives and why it is not "3". Ask what the annotation changes about the answer, not just whether the code compiles.
- Exercise d: watch for `read s `div` 2 :: Int` without brackets. Ask what the annotation covers there, and have them check it in GHCi.
- Exercises h and i: the annotation changes the answer, not only the type. Ask "what would make you trust an Int here?" and "what is the maximum value of an Int, and how can we find out?"

## Set02.D_DoBasics

- Must-cover: the type on each side of `<-` differs from `let`. In the worked example have the learner swap `<-` for `let` and read the error, then ask "what is the type of name now, and how do you know?"
- Ask for the type of `ask` and of `name` in every exercise before moving on. If they cannot say, use a typed hole in `say _` and read it.
- Exercise c/d: ask "why can't we use <- for `length name`?" Let the learner try it and read the error. Ask what the right-hand side of <- must be.
- Exercise h/j: ask "what is the type of the last line, and what is the type of the whole block?" Watch for `return` borrowed from elsewhere; ask what they know about it and how they could check.
- Exercise i: ask the learner to say the type of `askAge ask` and then the type of `a`. Then ask where the Int went, compared with `ask` returning a String.

## Set02.E_Maybe

- Before the Maybe tasks, check the countItems trace and the selective-count variation. Ask the learner to identify the base case and structural progress; these are manual prerequisite checks, not part of main.
- Must-cover: failures are values, not crashes. Have the learner run `head []` in GHCi and read the output, then ask "what does the type of safeHead promise that the type of head does not?"
- Ask for the type of `priceOf "apple"` and then ask them to try `priceOf "apple" + 1`. Have them read the error and say what the compiler is protecting them from.
- If the learner reaches for `fromJust` or `isJust` followed by something unsafe, ask "what happens when the answer is Nothing?" and have them try it.
- Exercises i and l: after it works, ask "can we make this code any better?" and keep asking. Do not offer a fix; note the answer. The nesting is intentional and returns in later sets.
- Exercise h: ask the learner to name the type of each piece (`safeHead names`, `priceOf`, `maybe Nothing priceOf`) before the whole.
- Ask what changes for the caller of a function when it starts returning Maybe. Who now has to decide what happens on Nothing?

## Set03.A_Enums

- Must-cover: constructors are values. Ask "what is the type of `Shipped`? of `Just Shipped`? of `OrderStatus`?" and have them check with `:t`. Ask whether `OrderStatus` itself can appear in an expression.
- Must-cover: matching is exhaustive (or should be). Have the learner delete one equation from `statusLabel`, load with `:set -Wall`, and read the warning; then call the function on the missing constructor and read the runtime error. Ask "what did GHC know before we ran it?"
- Exercise d: trap. A lowercase name in a pattern (for example `canCancel placed = True`) matches everything. Ask what a pattern with a lowercase name matches, and how we could find out. Also ask what happens if the `_` equation comes first.
- Exercise f: ask the learner to list the four-by-three combinations and say which equation answers each. Ask what changes if the equations are reordered.
- Exercise l: check that the learner can say what each word in the `data` line is (type, constructor) and why the constructors start with capitals. Check that `exL` really uses the constructors.

## Set03.B_ProductsAndSums

- Must-cover: choosing between sum and product. For exercise k, have the learner justify each answer in their own words, then invent a fifth case of each kind from their own work.
- Ask "what is the type of `Rect`? of `Rect 2`? of `Rect 2 3`?" and have them check with `:t`. Constructors with fields are functions.
- Exercise b: ask what the `_` in the Circle equation is hiding, and what would be lost if we wrote a name instead.
- Exercise l: ask "what does `Item` give us that a tuple of three does not?" Ask what mistake a tuple would allow (swapping quantity and price) that the type system could catch with named types.
- Exercise m: ask for the type of each piece (`map (\item -> ...) items`, `lookup name ...`) before the whole. Ask what happens when there are two items with the same name.
- Ask the learner to try an equation with the wrong number of fields, such as `area (Rect w) = w`, and read the error.

## Set03.C_CaseAndGuards

- Must-cover: when to use each. Ask the learner to rewrite exercise d with guards and exercise a with `case`, then say which reads better and why. Guards test Bool conditions; `case` takes values apart by shape.
- Must-cover: ordering matters. Exercise j: ask "which equation does 150 reach first?" before they change anything. Then ask them to explain it as if to a new colleague.
- Ask the learner to delete `otherwise` from the worked example and call it with 5000. Ask what they see and what they could do so GHC warns them earlier (`:set -Wall`).
- Exercise h and i: ask what names are visible inside a `where`, and where. Ask "why can `where` see the arguments?" and what they would have to write without it.
- Exercise f: ask what the type of the scrutinee `(customer, total)` is. Ask what happens if the Regular alternative comes first with a plain name.
- Exercise a: if the learner writes a chain of if/else, praise it as correct and ask "can we make this code any better?" without naming guards.

## Set03.D_IO

- Must-cover: what `IO ()` means and does not mean. Ask "what does the () tell us about what an action does?" and have them compare `nothing` with `say "hi"`: same type, different behaviour. Ask what the type does tell us.
- Must-cover: deciphering `pure ()`. Ask "what is the type of `pure ()` here, and what does it do?" Then ask why the else branch of exercise d needs it: "what is the type of the then branch, and so what must the else branch be?"
- Ask the learner to write `length ask` (with `ask :: IO String`), read the error, and say in their own words why the String cannot just be used. Then ask how they got at it in exercises i and k.
- Exercise f: have them use GHCi or a typed hole rather than guess. Ask "what is the type of `mapM_ say ["a"]`, and what would happen if we defined it but never ran it?"
- Exercise j and k: ask "what is the type of the last line, and what is the type of the whole block?" Check they can say why j returns an Int when `mapM_ say` returns ().
- Exercise l: ask the learner to read the output list the tests expect and say which line of the code produced each entry, in order.

## Set04.A_ImportsExports

- Make sure the learner has tried each answer in f, g, i and l in a scratch file or GHCi rather than guessing. Ask "how would we find that out?" before they answer.
- Exercise f: the surprising items are the qualified names under `hiding` and under an import list. Ask where `Data.Maybe.fromJust` comes from and what `hiding` does to it.
- Exercise g: ask "what is the difference between two modules offering the same name and two modules offering different things with the same name?" Have them find where Prelude's map and Data.List's map are defined.
- Export lists (i, j, k): ask what could go wrong in the rest of the program if `Account` were exported with its constructor, and who is responsible for the "name is not empty" promise.
- Ask the learner when they would choose an import list, `qualified`, or `hiding`, and what a reader of the file learns from each. Also ask what is at risk with a bare `import Data.List`.
- Exercise e: confirm they deleted `hiding (lookup)` and read the full ambiguity error, which names both candidates.

## Set04.B_Typeclasses

- Make sure the learner can say, in their own words, what a class is (a set of operations) and what the constraint in a signature promises. Ask "what would GHC need to know to compile `label x` for an unknown `a`?"
- Exercises c and d: the learner should be reading `:info` output fluently. Ask them to point at the method list and at the instance list, and to say what each line means.
- Exercise e and j: ask "which operation of which class does this use?" before they write the constraint. Ask what happens if they use `==` without an `Eq a`, and have them read the error.
- Ask why Eq has both `==` and `/=`, and why Ord has seven methods. Do not explain; ask what they would need to write for a new type, and revisit in Module C.
- Exercise l: ask why `show "hi"` has quotes in it, and why `Just (-3)` has brackets. Ask what happens with `show (+ 1)` and why.

## Set04.C_InstancesDeriving

- Deriving vs hand-written: ask for each of a, b, c, e, f, i when deriving would give the same result, a different result, or would be wrong. The learner should end up able to say when hand-writing is justified.
- Exercises d and e: derived Ord follows declaration order. Ask what would change if the constructors of Tier were reordered, and what that means for refactoring a data type that derives Ord.
- Exercises i and k: ask whether two invoices can be `==` and still differ, and what `compare` must say about them. Ask what could go wrong in code that assumes Eq and Ord agree. Do not name laws; let them find the expectation.
- Exercises a and g: `show` written for humans versus `show` derived for programmers. Ask which they would print in a customer email and which in a log, and why a hand-written Show could surprise someone reading debug output.
- Exercise l: have the learner read each error fully. Ask what an instance declaration is promising and what a derived one needs from the fields.
- Exercise g: expect a bug on single-digit cents. Ask them to name an input that would expose it and add it to a scratch test before running the checks.

## Set04.D_NumHierarchy

- The point of the module: explain why Int and Double did not mix in Set 0, in the learner's words. Ask them to read the error for `length xs / 2` and say what GHC is asking for and why `Int` cannot provide it.
- Have the learner run `:info Num`, `:info Integral` and `:info Fractional` and tell you which methods each adds and which type belongs to which class. Ask why there is no instance of Fractional for Int.
- Exercises j and k: ask "what does the constraint promise, and what does it forbid?" Ask them to try calling halve on an Int and isMultiple on a Double, and read both errors.
- Exercises b, f and g: rounding. Ask which of round, truncate, floor and ceiling they want for money and why. Ask what `round 2.5` gave them and whether it surprised them. Ask why we keep money in whole cents rather than a Double.
- Exercises h and l: ask the learner to try `quot` and `rem` on the negative input, and to try `product [1 .. 25]` at type Int. Ask what they see and what that says about choosing Int or Integer.

## Set04.E_RedundantConstraints

- Constraints as promises: ask "who is making the promise in `f :: Show a => ...`, and who must keep it?" and "what does a caller lose when the signature asks for more than the body uses?"
- The learner should read the warnings aloud in the compiler output (a, b, c, f, g, j) and say which constraint each one names. Ask how else they could find the minimal set (remove one at a time and read the errors; remove the signature and ask GHC with :t).
- Exercises a, b, c, f, g, j pass the tests either way. Check the code in the PR for exactly the needed constraints and for no leftover warnings.
- Exercises d and e: ask which types could call the function before the change and which can now. Ask whether GHC warned about d and e, and what the difference is between "unused" and "stronger than needed". Ask how replacing a constraint by a concrete type (`Int -> Int`) differs from weakening it.
- Exercise k: ask "what is GHC's suggestion, and is that always the right fix?" Ask whether the learner could change the body instead, and what each choice means for callers.

## Set05.A_Records

- Accessors are functions. Ask the learner to run `:t owner` and `:t balanceCents`, then to say why `map owner accounts` and `comparing balanceCents` need no lambda.
- Updates build new values. After `freeze ada`, ask what `ada` is now and how they can be sure. Ask what would be different in a language where the update changed the original.
- Exercise g: `acc { ... }` is an update, but the right-hand side still sees the OLD account. Ask what `balanceCents acc` means in there. Also check the learner is not confused by the order of `*` and `div`.
- Exercise i versus a-c: ask when a pattern is clearer than an accessor, and the other way around. Ask what the pattern ignores.
- Exercise l: ask why the name clash exists, why we prefix field names, and what that costs us when reading the code. Set 5 B shows ways around it; do not preview them.

## Set05.B_Extensions

- What each extension buys and costs. For RecordWildCards ask "where does `customer` come from in this body, and how would a new reader know?" and "what happens to this function if someone adds a field to Invoice?"
- Ask the learner to delete a pragma and read the error for each of RecordWildCards, LambdaCase and MultiWayIf, and say which part of the message points at the missing extension. They should be able to fix it without help.
- OverloadedRecordDot: ask what `inv.customer` buys over `customer inv`, and what happens to function composition written without spaces once this extension is on. Have them find out rather than be told.
- Exercise k: ask why two same-named fields are a problem for the plain accessor function but not for the dot. Ask about the cost of the extension for readers and tools.
- Exercise l: the learner should be looking things up (the GHC User's Guide, or `:set` in GHCi) rather than guessing. Ask them which of these they would turn on in a team project, and who decides.

## Set05.C_DollarAndDot

- Returning to eta reduction from Set 1: ask the learner to say why `sum (map f xs)` cannot lose `xs` without `.` or `$`, and what `.` adds. Ask them to say each point-free definition back in words, in order of execution (right to left).
- `$` is an ordinary function. Ask for `:t ($)` and `:t (.)`, and ask the learner to explain what `map ($ 3)` does. Ask when `$` is better than brackets and when it is worse.
- Exercises e and f: the learner must read the type error of B in full and say what GHC thinks `map show [1,2,3]` is. Ask them why `f . g x` and `f $ g x` mean different things.
- Exercises a, b, i, j, k pass the tests whatever form is used. Check the PR for the requested form, and that no unused argument name or stray `$` remains.
- Exercise m: the readability limit. Ask a teammate-six-months-from-now question, ask whether they can tell the argument order from the code, and what name or comment would help. Do not rule; let them decide and defend it.

## Set06.A_Either

- Exercise c/d/f: ask the learner when `Either String` is enough and when `Either PaymentError` is better. Who reads the error, a person or code? Make sure they notice that `isInsufficient` (f) is not safely writable against a String message.
- Exercise g/i: ask what `Maybe` could not tell the caller, and what `eitherToMaybe` throws away. Which direction is lossless?
- Exercises j, k, l: the learner writes the same "Left e -> Left e" shape repeatedly. Do not name the abstraction. Ask "what is the same in each of these?" and let them notice. Later sets pick this up.
- Exercise l: confirm they can explain which failure is reported when several elements are bad, and why the result is `Left` of ONE error rather than a list of them. Ask what you would change to collect every error.
- Exercise k: ask what the caller learns if the deposit fails after the withdrawal succeeded, and whether anything was "withdrawn" (values are immutable; nothing happened until the result is used).

## Set06.B_AmbiguousTypes

- First verify that the deferral flag behaves: in the solution copy remove an annotation (e.g. in exercise c) and confirm the module still loads, shows a type-error warning, and the test shows [!] with an exception. If the module refuses to load, drop the OPTIONS_GHC line (the module then becomes all-or-nothing) and update the intro.
- Must-cover: why ambiguity is an error. Ask "if GHC picked a type for `show (read s)`, which one would it pick, and who would be surprised?" Make sure the learner can say what an ambiguous type variable is in their own words.
- Exercise f: the unannotated version compiles because of defaulting, then fails at runtime. Ask what type GHC chose and what in the code allowed it (a number class is involved). Contrast with c, where there is no number class on the ambiguous variable. Ask what GHCi would do with `show (read "1")`; GHCi has relaxed defaulting rules compared with a module.
- Exercise c: a learner may try `read @Int s`. Ask them to read the type error and say what type `read s` must have for `sum` to accept it.
- Exercises d/e: same text, different answers by type. Ask what the type application changed, and what a learner would get from `looksLikeInt "12.5"` if they chose Double by accident.
- Exercise h/j: the order of type variables comes from the signature of the function. Ask where to look it up. In j, ask why nothing is ambiguous: where does each type come from? Over-annotating is not wrong, but ask what each annotation would be telling the reader.

## Set06.C_SemigroupMonoid

- Before the instance tasks, check the identifier mismatch and the CustomerId unwrapper. Ask why Label and String are interchangeable but CustomerId and TicketId are not. Assess this manually, separately from main.
- Must-cover: laws as expectations. GHC accepts the `Diff` instance and `mempty = HighWater 0`. Ask "who checks the laws, and how could we become more sure?" The learner should check identity for a negative HighWater by hand (exercise e) and say why `HighWater 0` would be wrong.
- Ask why `Int` has no Semigroup instance of its own (sum? product? max?) and what the Sum/Product wrappers are for. Let them state it; do not hand them the answer.
- Exercises f/g: ask what the empty list gives for each and why that follows from `mempty` of `Any` and `All`. Which value is the identity of "or", and of "and"?
- Exercise k: ask what is wrong with averaging two averages (give them [1,2,6] split as [1,2] and [6]). The learner should see that the mean is not a Monoid but the (total, count) pair is.
- Exercise d: ask what `EQ` means in the first comparison and how that makes the second one matter. Ask how to flip to "smaller amount first" and what changes.

## Set06.D_OverloadedStrings

- Must-cover: the same literal, different types. Ask the learner to say, for each literal in `sameLiteral`, where its type comes from, and what function actually ran.
- Exercises c/d: the conversion is ordinary code that runs. Ask why `isAdmin "ADMIN"` is True and what would happen if the learner built `Username "ADMIN"` directly with the constructor. Ask what that says about who is allowed to construct values.
- Exercise g: the instance must be total. Ask what would happen with `fromString = error "bad"` for unknown text, when the failure would show up, and why the compiler cannot warn about it. Link forward to the next module (totality).
- Exercise f: verify that the deferral flag works as the intro says: remove the annotation in the solution copy and check that the module still loads and f shows [!]. If the unannotated version happens to compile on the GHC in use, say so in the notes and ask the learner why it did; update the exercise.
- Ask when OverloadedStrings is a good idea in a codebase and when the extra flexibility costs clarity.

## Set06.E_ParsingRoundTrip

- Must-cover: what a total function guarantees. Ask "what does the type `String -> Maybe Percent` promise that `String -> Percent` could not?" and "how do we know our parser never crashes? Which inputs did we try?" Check that the empty string and "%" were tried (exercise n).
- Cardinality: ask the learner to explain, in their own words, why `Bool -> Bool` has 4 values (c, d) and why there cannot be a function from text to Status that is the exact inverse of render (k). Count the Strings versus the Statuses.
- Exercise n: a learner using `last`, `init` or `read` directly on arbitrary text will hit a crash on "" or on non-digits. Ask them to find the input that breaks it, rather than telling them. The use of `read` here relies on both checked digits and the three-digit length cap; without a cap, parse Integer and validate bounds before converting to Int. Ask why.
- Exercises i/j/k: ask which direction of the round trip is guaranteed (render, parse) and which is not (parse, render), and what normalization means. Which would we want to test in a real code base?
- Exercise g: ask what `succ Delivered` does, whether the type system warned us, and what the type of `nextStatus` now tells every caller.

## Set07.A_Foldable

- Must-cover: the differences between the folds. Make sure the learner can explain, with a concrete example from i and j, why `foldr` can stop early when the step function ignores its second argument, why `foldl` still has to walk the whole list, and what `foldl'` changes (the accumulator is evaluated at each step, so no chain of unevaluated additions). Ask them to say which fold they would pick for `sum` over a million numbers and why.
- Exercise j: have the learner write their prediction BEFORE running anything and rate their confidence. Then ask about every surprise. The tests only compare their answers with fixed expectations; it is the prediction that matters. For item 5 (`foldr'`) ask the learner to read its documentation on Hoogle first.
- Exercise a: `length` of a pair is 1. Ask "what is the Foldable instance for a pair, and which component does it fold over?" Ask how the type `(,) a` fits `Foldable t => t b`.
- Exercise c: ask why `maximum` is safe on a list we just checked with `null` but unsafe in general, and link back to totality (Set 6 E).
- Exercise k: the tests pass with plain `foldl` too, so check the code. Ask if the learner knows whether optimisation changes the answer, and how they would find out.
- Exercise l: ask which methods the learner got for free and why defining `foldr` alone is enough. Where would they look to find out the minimal definition?

## Set07.B_NonStrict

- Must-cover: evaluation order is on demand. Ask the learner to explain, for exercises g, h, i, j, what was and was not evaluated, and what would have been evaluated with a strict language.
- Exercise k: the prediction comes first, with a confidence level. Spend the time on the surprises. Make sure the learner can say what WHNF means and why a pair of two undefined values is fine but `length (1 : undefined)` is not. Ask what `seq` does and does not do.
- Exercise j: ask the learner to say why a `where` binding is safe when it would crash if forced. Ask what happens if the guards are removed and `perUnit` is used unconditionally.
- Exercises d and f: both depend on laziness for an infinite helper. Ask what would break in a strict language and what changes if the workers list is empty.
- Never let a learner test an exercise with `[1 ..]` in a way that consumes it whole in GHCi without a `take`. If the terminal hangs, ask what they asked for and how Haskell could have known when to stop.

## Set07.C_Kinds

- Must-cover: kinds are the types of types. Ask the learner to say what `Maybe` is (not a type of values!) and what `Maybe Int` is, and to explain why `Maybe` alone cannot be the type of a function argument. Exercise c is the test of that.
- Exercise a/b/g: the learner should answer from reasoning first, then verify with `:kind`. Ask for a confidence level before they check. Ask what `:kind Either String` shows and what it means that one argument has been supplied.
- Exercises d, e, f: ask what type constructor `f` stands for in each, and why `Either String` works but `Either` does not. For f, make sure they can say which component of a pair the wrapped type is, and why it is the second.
- Exercise g: link forward. `Functor :: (Type -> Type) -> Constraint` means a Functor instance is for a type constructor like `Maybe`, not for a type like `Int`. Ask what instance head they would write for `Result e a` and why it will be `Result e`.
- Exercise h/i: ask what `Constraint` is and where constraints appear in a signature. Ask whether `Printable` could be used with `Maybe`, and why not. Do not explain extensions beyond what they need.
- GHCi may print `*` or `Type` depending on version and settings; if a learner's `:kind` output differs from the expected answers by notation only, that is fine. Check once on the GHC version in use what `:kind` prints for each answer here.

## Set07.D_Functor

- Must-cover: one idea, many containers. Ask the learner to say, in their own words and for each of a-g, what `fmap` changed and what it left alone. They should get to "changes the values inside, keeps the shape" from the examples; do not state it.
- Exercise f: `fmap` on a function is surprising. Ask the learner to work out the type of `fmap` at `f = (->) Int` and to say what the result does to the input. Ask what type `fmap (+ 5) (* 2)` has, and what `f` is.
- Exercises d, e, i: ask why `fmap` changes only the Right, only the second component, only Success. The kind of `Functor`'s argument (Set 7 C) is `Type -> Type`, so there is exactly one type parameter left over to map; ask which one it is for `Either String`, `(,) String` and `Result e`.
- Exercise l: laws as expectations again (Set 6 C). The compiler accepted `Counted`. Ask the learner to say which law it breaks, whether `identityLawHolds` can prove an instance lawful (a single value cannot), and how they would become more sure.
- Do not introduce `<*>`, `pure`, `traverse` or `mapM` here. If the learner asks how to apply a two-argument function inside a `Maybe`, note the question and say it is next set's topic.

## Set08.A_Applicative

- Worked example: ask for the type of `User <$> name` and why `<$>` alone cannot finish the job. The learner should say that out loud before touching exercise a.
- Exercises e and f: ask the learner to predict `[(+ 1), (* 2)] <*> [10, 20]` and the order IO effects run, then find out in GHCi. Make sure they can say "what combining means" for Maybe, Either, [] and IO in their own words.
- Exercises d vs l: ask why Either gives only the first error and what the type of `<*>` would need for it to give both. Ask why the Validation instance needs a Semigroup constraint and Either's does not. Do not mention Monad yet.
- Exercise i: do not explain. Make sure the learner tried to flatten `Maybe (Maybe Int)` with only <$>, <*> and pure and wrote down that it failed. This is the setup for Set 9; ask "what would we need that Applicative doesn't give us?".
- Exercises m and n: ask the learner to say what `traverse` does for an empty list at Maybe, Either and []. Ask how they found `traverse` on Hoogle and what the type told them. Hold off on the Traversable class.
- Exercise g: ask how GHC decided which `pure` was meant (the answer is in the types, not in the name).

## Set08.B_ParseDontValidate

- Worked example: ask "who is responsible for calling isValidPort, and what happens when a new caller forgets?" Then ask what the type of describeEndpointP proves that describeEndpoint's does not. The learner should say it in their own words.
- Constructors: ask what stops a caller from writing `Age (-5)` directly, and what a module could do about it. Let them discover export lists (or look them up); do not hand over the syntax.
- Exercise l: ask what information the Bool threw away and whether parseEmail can be written from validateEmail. This is the heart of the module.
- Exercise j: ask the learner to write the two-Maybe-field record alternative, list every combination of its fields, and mark which are legal. Ask what a later reader of the code gets from the Contact type that they would not get from a comment.
- Exercise f: trap. If the length is checked before trimming, "  ab " passes. Ask the learner to say the order of the steps and why the order matters. Exercise h: ask what a wildcard pattern does to the compiler's help when a new role is added.
- Exercise k: ask which error the caller sees when several fields are bad and why. Ask whether showing all errors at once would be better for the user, and what in module A would let us do that.

## Set08.C_ModelingTheRealWorld

- Worked example and exercises a to c: ask the learner to count the values of BadSub (or BadOrder) versus the legal ones, and to explain in words why each illegal state is illegal without looking at `isLegal`. Ask what every function over the sloppy type has to do about them.
- Exercises e and f: ask why `toBad` needs no Either but `fromBad` does. Ask which direction is "parsing" and how it connects to module B. Ask what a database column of type String can never promise.
- Exercise i: a cancelled order forgets its payment reference. Ask what the business would need if refunds mattered and how the type should change. Do not give the design; let the learner sketch two options and compare them.
- Exercises j to n accept any design that passes the tests. At PR review, ask of each learner's type: "which values of this type are nonsense?" (for example a negative percentage, or a Held seat with no customer) and "what keeps them out?". If they used Maybe fields in Seat, ask them to list all combinations.
- Ask the learner to read `Order` aloud as if it were the spec and compare with reading BadOrder aloud. The point is "types as documentation": what can a new teammate learn from the type alone?
- Wildcards: in exercises d and k ask what happens to the compiler's help if a new Order case or Discount case is added and the function ends with `_ ->`.

## Set09.A_Monad

- Dependent effects: ask which of exercises a to d could be written with only <$> and <*>, and why not. The learner should point at the type of the second argument of >>= (it takes the previous result) versus the second argument of <*>. Make sure they say it in their own words.
- Short-circuiting: ask "when the first step gives Nothing (or Left), how do we know the next function is never called?" Let them answer from their own bindMaybe and bindEither (j, k), and from the IO log in exercise h.
- Exercises j, k, l: ask what the three have in common and what each does with the "no value" case (Nothing, Left, []). Do not name the abstraction for them. Also ask them to write `>>` in terms of `>>=`.
- `return`: ask the learner what `return x` does in `m >>= \a -> return (f a)`, and whether it behaves like `return` in other languages (does it stop anything?). Ask how `return` and `pure` relate and how to find out.
- Exercise n: connect it to Set 8 module A exercise i. Ask the learner what a function `m (m a) -> m a` would let us do after an `fmap` that returns a monadic value, and how `>>=` could be defined from `fmap` and it.
- Exercise m: ask what happens to later withdrawals once one fails and how they know. Ask how the fold relates to writing the recursion on the list by hand.

## Set09.B_DoDesugaring

- The tests cannot tell the forms apart. Read the code: exercises a to g must contain no `do`; h, i, j and k must contain no `>>=` or `>>`; l must contain neither `do` nor `fail`. Do not accept `foo = originalFunction`.
- "do is syntax only": ask the learner for the type of a `do` block and where it comes from. Ask why a single do block cannot mix a Maybe statement and an Either statement (point them at the type of >>=, not at a rule).
- Exercise i: ask which lambda `amount` is the parameter of and why later lines can see it. Exercise d: ask what the difference is between `let x = e` and `x <- e` in terms of the type of x.
- Exercises j and k: ask what happens when the pattern does not match, in Maybe and in lists. Then ask what should happen in IO, and have them try it in GHCi with a failing pattern (they should look up MonadFail on Hoogle). Ask why Either has no MonadFail instance.
- Exercise e: ask what the last statement of a block has to be, and whether it has to be `return`. Common mistake: wrapping an already-monadic value in another `return`. Let the type error teach it.
- Exercise f/g: ask the learner to predict the order of results or log lines from the desugared code before running it.

## Set09.C_Hierarchy

- Exercises h and i: ask the learner to explain, from the test output, why ifA ran all three effects and ifM only two. They should say that with <*> the structure of the computation is fixed before any value is known, and that >>= lets a value choose the next effect.
- Exercises j to l: ask why Accum can keep both errors with <*> but bindAccum cannot. The learner should notice that the function in >>= needs an `a` to run at all, and there is none after a Fail. Ask what that means for a Monad instance whose <*> should agree with `ap` (exercise e).
- Instance order: ask what GHC says if the Monad instance is written without an Applicative instance, and where in the error the superclass shows up. Then ask why `return` needs no definition.
- Exercises d and e: ask "if every Monad gives us fmap and <*>, why do we still write all three instances?" and "how would you find these on Hoogle?" (liftM and ap). Ask for the weakest class in each signature and what they gained by choosing it.
- Laws: ask the learner how they could become more sure their instances are right, and have them write at least one law (identity for fmap, or return x >>= f equals f x) as a test of their own. The tests here check some, but the learner should say why.

## Set09.D_ReaderWriterState

- One idea per monad: ask the learner for one sentence each on what Reader, Writer and State add, and what plumbing they hide. Then ask them to write factorialLog (or labelAll) once with explicit arguments and results by hand, and compare. They should see which parts the monad removed.
- Reader vs State: ask what `local` (exercise b) can do that a plain `put` cannot, and why Reader's environment cannot be changed by a later step. Ask them to say each type as a function (r -> a, (a, w), s -> (a, s)).
- Writer: ask where `mempty` and `<>` were needed and why the type must be a Monoid. Ask what would change if `w1 <> w2` were flipped to `w2 <> w1` in the instance, and which test shows it.
- State threading: ask the learner to explain, from the type of `<*>` alone, why the argument side must get the state the function side produced. Ask what the `(,) <$> next <*> next` test would print in a wrong implementation.
- Exercise m: ask which instance `mapM` uses for MyState, where the state flows through it, and how they would check it. Ask how `mapM` is related to `traverse` from Set 8 (use Hoogle).
- Ask the learner to guess where these three live in the transformers library (Set 10), and how those versions differ from theirs in shape. Only a guess is needed.

## Set10.A_MaybeTExceptT

- Stacks as nesting of effects: ask the learner to expand `MaybeT IO Int` to its underlying type and match each `Nothing` branch in the nested original to what the MaybeT instance does. Ask for the type of `MaybeT (findUser ref name)`, and what `runMaybeT` of the whole block gives back.
- `lift` or constructor: for each line of exercises c, e and h ask "what is the type of the thing in your hand?" and let that choose. Do not give the rule. Ask why `liftMaybe` is just the constructor and not `lift`.
- Read the log in exercise c for a missing user: ask what ran, what did not, and why. The learner should say that effects before the failure stay done (IO cannot be undone) and later ones never start.
- Exercises b and h: the tests check behaviour only. Read the code: no `case`, and no runMaybeT or runExceptT in the middle of a block (only at the edge). If the learner keeps a `case`, ask what the instance already does for them.
- ExceptT versus MaybeT: ask what ExceptT keeps that MaybeT throws away, and how exercise m converts between them. Ask when `withExceptT` (exercise l) is needed, and what happens if two blocks with different error types are combined without it.
- Exercise k: ask what the handler can and cannot change (the error type may differ, the result type may not). Ask where the log shows the failed transfer's earlier steps and why they are still there.

## Set10.B_ReaderTStateT

- Order of layers: after exercises e and f, ask the learner to explain, with the two result shapes written out, why a failure loses the state in one stack and keeps it in the other. They should say it in terms of what each layer's run function returns (`Either String (a, s)` versus `(Either String a, s)`).
- Exercise g: ask which stack gives "all or nothing" for free and what it costs in the other stack. Trap: learners modify first and check second in the ExceptT-over-State stack; the test catches it, so ask them to read the failing result and say why the balance is wrong.
- Counting lifts (exercises h, i, k): ask the learner to write the type of each operation (`get`, `tell`, `asks`) and the stack, and count the layers between them. Ask what the compiler's complaint looks like when a lift is missing or extra, and what part of the message tells you which layer it expected.
- Exercise j versus k: ask which one they would write in production and why, and what RWST gives up (separate layers cannot be reordered or reused independently). Ask where the result tuple order (result, state, log) comes from.
- Exercise l: ask the learner to say the expansion of `App a` and to read off the unwrapping order from the type. Exercise m: ask what `liftIO` does that `lift` does not, and what constraint it needs on the stack.
- Ask for the type of `runReaderT tick cfg` and then of `runState` applied to that, piece by piece, as in Set 1. Wrong guesses are valuable here; do not correct them, ask them to check in GHCi.

## Set10.C_DesignStacks

- Choosing the stack: for each layer in the worked example, ask the learner to point at the requirement that needs it. Then ask what happens to the result type of `runBank` if the Writer were the outermost layer, and where a failed transfer's log would go. Let them write the type down and check it in GHCi.
- What survives a failure: ask for the three result shapes (bank, job, job2) and which of state or log each keeps on failure. Ask whether the bank should really lose all balances when one transfer in a batch fails, and what requirement would change the stack. Do not give a design.
- Helpers: ask why logLine and failWith exist instead of writing lifts at every use. Ask what has to change in them (and only them) if a layer is added to the stack.
- Part 2 (h to m): ask the learner to read the runner's signature and derive the stack layer by layer from it, saying which function unwraps which layer. The `Maybe` placeholder compiling is the point: ask why it is not an answer. Ask how this connects to the parsers in Set 6.
- Exercises h to k: ask which stack gives `a <|> b` its "start again from the same input" behaviour and why (what the failing branch does to the state). Ask which one a real parser library would want, and why.
- Wrap-up: ask when a stack is too big for the problem, and what the learner would do in this program instead of adding a fifth layer. Accept any reasoned answer.
