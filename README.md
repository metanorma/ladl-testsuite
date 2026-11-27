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

## Sync

Vectors are generated from the reference implementation's conformance
runs. Runtime repos snapshot this repo (submodule or vendored copy) and
their CI asserts full parity.
