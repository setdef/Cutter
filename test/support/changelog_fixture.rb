# frozen_string_literal: true

class ChangelogFixture
  RECORDED = "## [0.2.0] - 2026-02-02\n\n### Fixed\n\n- A fix.\n\n"

  def initialize(pending: "- A pending fix.", entry: "A start.", dated: "")
    @pending = pending
    @entry = entry
    @dated = dated
  end

  def pending(text) = self.class.new(pending: text, entry: @entry, dated: @dated)

  def entry(text) = self.class.new(pending: @pending, entry: text, dated: @dated)

  def recorded = self.class.new(pending: @pending, entry: @entry, dated: RECORDED)

  def without_dated_section = to_s.split("## [0.1.0]").first

  def to_s
    <<~MARKDOWN
      # Changelog

      ## [Unreleased]

      ### Fixed

      #{@pending}

      #{@dated}## [0.1.0] - 2026-01-01

      ### Added

      - #{@entry}

      [Unreleased]: https://example.test/compare/v0.1.0...HEAD
      [0.1.0]: https://example.test/releases/tag/v0.1.0
    MARKDOWN
  end
end
