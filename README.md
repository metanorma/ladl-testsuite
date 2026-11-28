# ladl-testsuite

Cross-runtime conformance vectors for MN 112 labeling engines.

Implementations: [ladl](https://github.com/metanorma/ladl) (Ruby, reference),
[ladl-rs](https://github.com/metanorma/ladl-rs) (Rust),
[ladl-ts](https://github.com/metanorma/ladl-ts) (TypeScript),
[ladl-py](https://github.com/metanorma/ladl-py) (Python).

## Contract

Every implementation, given the same inputs, must produce the same
outputs:

- **LML is the single source of truth.** Every profile ships as an LML
  realization (`vectors/profiles/*.lml`); the YAML realizations
  (`*.yaml`) exist for the runtimes' loaders and are machine-verified
  equivalent to their LML counterpart — the Ruby reference derives the
  identical instance data from both. Run the guarantee over all pairs
  with the reference gem:
  `bundle exec ruby tools/check_realization.rb <profile.lml> <profile.yaml>`.
- `vectors/documents/golden-tree.json` — the MN 112 worked golden
  document: an element tree with `type`, `id`, optional `context`
  (label-context name) and `children`.
- `vectors/expected/golden-tree-labels.json` — the expected labels keyed
  by element id: `assignment` (the location number as assigned on the
  element, e.g. `1`, `1.1`, `Annex A`) and `reference` (the reference
  form, where the ISO rule puts the term word on first-level references
  only: `Clause 1`, but bare `1.1`; `Clause A.1`, but bare `A.1.1`).

A conforming engine loads the profile, labels the document tree, and
reproduces the expected map exactly.

## Vector sets

All document vectors run against the named profile; the expected maps
are generated from the Ruby reference over the LML SSOT. Expected maps
key by element id with `assignment` and `reference` forms.

- `golden-tree` (`iso_iec_label_style`) — the MN 112 worked golden
  document: clauses with subclauses, figures, tables, formulas, list
  items, notes, examples, annexes with children; ISO reference rule
  (term word on first-level references only).
- `multi-annex-tree` (`iso_iec_label_style`) — per-carrier counter
  restart across annexes (A.1, B.1); conditional plural templates for
  two notes / two examples under one clause (`NOTE 1`, `NOTE 2`); a
  note inside an annex resolves no labeller and stays unlabeled
  (absent from the expected map); annex subfigures resolve `%pn`
  through the element-type fallback.
- `list-levels-tree` (`iso_iec_label_style`) — four ordered list item
  levels (`a)`, `1)`, `i)`, `a)`), restart per parent item and per
  list; em-dash bullets for unordered items.
- `vocab-tree` (`vocab-label-style`) — term words are `{key}` tokens
  resolved through the host labels dictionary with the English default
  vocabulary fallback. Two runs: `vocab-tree-labels.json` (no labels)
  and `vocab-tree-labels-fr.json` (labels from
  `documents/labels-fr.json`: Article/Annexe/Illustration).
- `mn112a-tree` (`mn112a-label-style`, the MN 112-A worked profile —
  ISA-syntax LML fixture) — vocabulary term words throughout; notes
  inside subclauses bind the subclause note labeller and restart per
  subclause; annex subclauses label A.1.1 through the annex subclause
  labeller; notes and examples inside annex clauses bind the annex
  labellers and restart per annex clause; two annexes restart
  independently. Two runs (defaults + `labels-fr.json`).
- `sequences-tree` (`mn112-sequences`) — profile-declared
  NumericSequence instances (`initial_value`/`increment` three-count
  notes, `cycle_length` bijective two-digit tables) and builtin
  registry sequences: arabic-indic clause digits, Japanese numeral
  subclauses over the arabic-indic hierarchical path, Cyrillic upper
  character sequence list items.

## Tools

Run under the reference gem's bundle (`bundle exec ruby`, from a ladl
gem checkout):

- `tools/gen_vectors.rb <profile.lml> <document.json> <out.json>
  [labels.json]` — regenerates an expected map from the reference over
  the LML SSOT.
- `tools/check_realization.rb <profile.lml> <profile.yaml>` — the
  realization-equivalence guarantee (the Ruby reference must derive
  identical instance data from both).
- `tools/coverage.rb <profile.yaml> <documents-dir>` — reports declared
  labellers never exercised by the vector documents.

## Sync

Vectors are generated from the reference implementation's conformance
runs. Runtime repos snapshot this repo (submodule or vendored copy) and
their CI asserts full parity.
