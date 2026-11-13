# Mandatory mentor mastery probes (mentor-only)

For every required module, independently ask the single probe below after
automated checks and task/code review. Ask for reasoning and one unfamiliar
input, not a memorized answer. Pass: correct prediction, explanation and
unaided repair/variation; otherwise revisit the prerequisite and retry later
with a different input. Record date, evidence, hint level and retry.
Optional deeper probes remain in generated MENTOR_NOTES.md. Extension modules
have probes only when assigned. Set 0 is prerequisite, not ten-day work.

| Module | Mandatory probe |
| --- | --- |
| 00 A | Predict division versus fractional division and explain both types. |
| 00 B | Implement a new conditional function and type each branch. |
| 00 C | Predict map/filter on an unfamiliar list, including empty. |
| 00 D | Locate and repair a fresh type error, explaining expected/actual. |
| 01 A | Add a signature to a new polymorphic function; explain its constraint. |
| 01 B | Read a nested hole type; show why two Int functions can fit either order. |
| 01 C | Find an unfamiliar function by type and test an edge case. |
| 01 D | Map a new transformation without confusing function and result. |
| 01 E | Expand a section and justify an eta reduction. |
| 02 A | Run welcome and greetPrinter "Bo"; explain defining versus executing IO. |
| 02 B | Give two implementations of the same type with different behaviour. |
| 02 C | Compile ambiguity versus numeric defaulting in a source module. |
| 02 D | Replace <- with let, diagnose the resulting type, repair it. |
| 02 E | Safely handle an empty list and an oversized quantity; explain failure. |
| 03 A | Add a constructor and find every nonexhaustive match. |
| 03 B | Model an unfamiliar sum/product and explain its legal cases. |
| 03 C | Diagnose a new overlapping guard and give a distinguishing input. |
| 03 D | Predict which IO actions run and which values are merely returned. |
| 04 A | Hide a constructor and show the caller's compilation failure. |
| 04 B | Explain which operation requires a constraint in unfamiliar code. |
| 04 C | Explain Eq/Ord consistency and show negative/minBound money rendering. |
| 04 D | Choose rounding and conversion for a new case; state domain limits. |
| 04 E (extension) | Remove a redundant constraint and explain the warning. |
| 05 A | Update a record using an old field; explain unchanged fields. |
| 05 B | Remove a pragma, locate the diagnostic, restore only the needed one. |
| 05 C | Expand composition into arguments and contrast . with $. |
| 06 A | Design an error constructor and handle it exhaustively. |
| 06 B | Fix ambiguous read and reject a number outside Int bounds. |
| 06 C | Test a candidate combine/identity against one law and a counterexample. |
| 06 D | Wrap/unwrap distinct identifiers and explain literal overloading. |
| 06 E | Test total division boundaries and explain both round-trip directions. |
| 07 A | Trace a fold on unfamiliar input; explain the base case and progress. |
| 07 B | Predict demanded work for take on an unbounded Integer list versus Int. |
| 07 C (extension) | Derive kinds after partial application of Either. |
| 07 D | Identify what fmap changes and preserves in a new container. |
| 08 A | Combine independent failing inputs; explain which errors survive. |
| 08 B | Explain why a Bool validator loses proof and how exports protect it. |
| 08 C | Reject illegal states in a new model; test oversized textual numbers. |
| 09 A | Use a previous result to choose the next effect; explain why bind. |
| 09 B | Desugar unfamiliar do code; explain let and failure branches. |
| 09 C | Contrast ifA and ifM by predicting logged effects. |
| 09 D | Trace state across two actions and explain Reader/Writer roles. |
| 10 A | Explain which IO effects remain after ExceptT failure. |
| 10 B | Expand stack result shapes; distinguish discarded state from IO rollback. |
| 10 C | Choose a stack after a requirement change and justify error/state/log policy. |

Integration probes cannot be finalized without the backend. Each of the four
modules must require explaining the actual repository convention plus
diagnosing a new failure using the real test runner. Do not certify these
from language-only evidence.
