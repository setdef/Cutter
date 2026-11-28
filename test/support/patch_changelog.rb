# frozen_string_literal: true

module PatchChangelog
  VOID = "- `invoice void` no longer fails on an invoice with no lines."

  # The changelog at v1.0.0's commit, before its record on trunk.
  RELEASED = "## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n"

  # The changelog at v1.0.1's commit, and at the tip of release/1.0.
  TAGGED = "#{RELEASED}\n### Fixed\n\n#{VOID}\n".freeze

  # Trunk's changelog: 1.0.0 recorded, and the fix and a later feature
  # under Unreleased.
  TRUNK = <<~MARKDOWN.freeze
    ## [Unreleased]

    ### Added

    - `invoice import` reads a CSV file.

    ### Fixed

    #{VOID}

    ## [1.0.0] - 2026-11-01

    ### Added

    - `invoice export` writes a CSV file.

    [Unreleased]: https://github.com/acme/invoice/compare/v1.0.0...HEAD
    [1.0.0]: https://github.com/acme/invoice/releases/tag/v1.0.0
  MARKDOWN
end
