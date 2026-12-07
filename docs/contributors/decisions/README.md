# Architecture decisions

Each file here records one architecture decision: a choice that Cutter's structure rests on, and that would take a rewrite of a large part of Cutter to undo. The records follow [MADR](https://adr.github.io/madr/) 4.0.0.

A record is `proposed` until the code does what it says, and `accepted` from then on. When a record stops being true, a new record with the next number replaces it, and the old one is deleted, so every record here is current. Numbers are never reused, which is why some are missing.

The keeper of this log writes and numbers the records. Anyone else who needs a decision recorded describes it in an issue, with its options and evidence, for the keeper to record.
