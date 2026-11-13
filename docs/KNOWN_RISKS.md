# Known risks after technical verification

See VERIFICATION.md for dated evidence. All 45 solution modules and untouched
starters have been checked on GHC 9.12.4; the earlier compilation doubts are
not current evidence of failure. Green tests are not exhaustive correctness.

- ghciwatch is unavailable in the verified environment; installation, actual
  save-to-test behaviour, file switching and hang recovery remain unverified.
- Clean-machine installation and alternate toolchain/dependency versions are
  unverified. Starter diagnostics are compiler-specific.
- Backend access and CI provider are not established. Language checks cannot
  certify repository navigation, real migrations or external-effect behaviour.
- The ten-day budget is unmeasured; Day 9 is particularly dense.
- Manual requested techniques and data designs need code review. Tests do not
  establish eta reduction, signature presence, fold strictness, selected syntax
  or that a learner's domain model excludes every invalid state.
- Set02.A welcome/greetPrinter are now explicitly manual; seq passes were
  removed. Observe output before signing off.
- Digit parsers validate Integer before Int conversion. Bounded numeric examples
  elsewhere (raw read, monetary arithmetic, Double rounding) remain pedagogical
  simplifications, not production financial APIs. Do not reuse without explicit
  domain, overflow, rounding and transaction policies.
- Totality descriptions assume defined, finite inputs and sufficient resources;
  Haskell types also admit bottoms. Exceptions/nontermination still need thought.
- Pure state discarded by an error is not rollback of performed IO or database
  effects; actual transaction guarantees depend on the backend.
- No learner pilot, measured mentor load, independent final-task results or
  retention observations have been collected.
