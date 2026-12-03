# frozen_string_literal: true

class ReleaseLineChangelog
  SECTIONS = {
    "0.9.0" => "## [0.9.0] - 2026-01-01\n\n### Added\n\n- A start.\n\n",
    "1.0.0" => "## [1.0.0] - 2026-02-01\n\n### Added\n\n- A feature.\n\n",
    "1.0.1" => "## [1.0.1] - 2026-03-01\n\n### Fixed\n\n- A first fix.\n\n",
    "1.0.2" => "## [1.0.2] - 2026-03-15\n\n### Fixed\n\n- A second fix.\n- A third fix.\n\n",
    "1.1.0" => "## [1.1.0] - 2026-04-01\n\n### Added\n\n- Another feature.\n\n"
  }.freeze
  FIXES = { first: "- A first fix.", second: "- A second fix.", third: "- A third fix." }.freeze

  def initialize(pending, *versions)
    @pending = pending
    @versions = versions
  end

  def to_s
    <<~MARKDOWN
      # Changelog

      ## [Unreleased]

      #{added}#{fixed}#{@versions.map { SECTIONS.fetch(it) }.join}[Unreleased]: https://example.test/compare/v1.0.0...HEAD
    MARKDOWN
  end

  private

  def added = (@pending.include?(:feature) ? "### Added\n\n- A feature.\n\n" : "")

  def fixed = (@pending.intersect?(FIXES.keys) ? "### Fixed\n\n#{fixes}\n\n" : "")

  def fixes = FIXES.values_at(*@pending.intersection(FIXES.keys)).join("\n")
end
