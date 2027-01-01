# The golden instance

One small, finished example of every artifact, with totals worked out by hand in
`expected.json`. `just template-selftest` checks this template's readers against
it, and anything else that reads these files (a warehouse, an exporter) can be
checked against the same numbers. When a field changes, change it here too: a
consumer that has not caught up then fails its own test.

`just init` removes this folder from a new repo.
