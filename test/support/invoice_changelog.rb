# frozen_string_literal: true

module InvoiceChangelog
  RELEASED = <<~MARKDOWN
    # Changelog

    ## [Unreleased]

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.
  MARKDOWN

  TAGGED = <<~MARKDOWN
    ## [Unreleased]

    ### Added

    - `invoice export` writes a CSV file.

    ### Changed

    - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.
  MARKDOWN

  # Trunk's changelog once the record commit of v0.4.0 is on it.
  RECORDED = <<~MARKDOWN
    ## [Unreleased]

    ## [0.4.0] - 2026-11-28

    ### Added

    - `invoice export` writes a CSV file.

    ### Changed

    - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.
  MARKDOWN
end
