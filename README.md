# ladl-testsuite

Cross-runtime conformance vectors for MN 112 labeling engines.

Implementations: [ladl](https://github.com/metanorma/ladl) (Ruby, reference),
[ladl-rs](https://github.com/metanorma/ladl-rs) (Rust),
[ladl-ts](https://github.com/metanorma/ladl-ts) (TypeScript),
[ladl-py](https://github.com/metanorma/ladl-py) (Python).

## Contract

Every implementation, given the same inputs, must produce the same
outputs:

- `vectors/profiles/iso_iec_label_style.yaml` — the ISO/IEC label style
  profile (YAML realization). `vectors/profiles/iso_iec_label_style.lml`
  — the same profile in the LML realization. Loading either must yield
  equivalent profile data.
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

All document vectors run against `iso_iec_label_style.yaml` unless
stated otherwise. Expected maps key by element id with `assignment`
and `reference` forms.

- `golden-tree` — the MN 112 worked golden document: clauses with
  subclauses, figures, tables, formulas, list items, notes, examples,
  annexes with children; ISO reference rule (term word on first-level
  references only).
- `multi-annex-tree` — per-carrier counter restart across annexes
  (A.1, B.1); conditional plural templates for two notes / two examples
  under one clause (`NOTE 1`, `NOTE 2`); a note inside an annex resolves
  no labeller and stays unlabeled (absent from the expected map);
  annex subfigures resolve `%pn` through the element-type fallback.
- `list-levels-tree` — four ordered list item levels (`a)`, `1)`,
  `i)`, `a)`), restart per parent item and per list; em-dash bullets
  for unordered items.
- `vocab-tree` — profile `vocab-label-style.yaml`: term words are
  `{key}` tokens resolved through the host labels dictionary with the
  English default vocabulary fallback. Two runs: `vocab-tree-labels.json`
  (no labels) and `vocab-tree-labels-fr.json` (labels from
  `documents/labels-fr.json`: Article/Annexe/Illustration).

## Sync

Vectors are generated from the reference implementation's conformance
runs. Runtime repos snapshot this repo (submodule or vendored copy) and
their CI asserts full parity.
