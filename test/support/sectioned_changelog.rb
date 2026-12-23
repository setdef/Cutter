# frozen_string_literal: true

class SectionedChangelog
  # A changelog with the texts `unreleased` under Unreleased and, for each
  # version of `dated`, its texts under a dated heading, each a fix.
  Section = Data.define(:heading, :texts) do
    def to_s = "## #{heading}\n#{"\n### Fixed\n\n#{items}" unless texts.empty?}"

    def items = texts.map { "- #{it}\n" }.join
  end

  def initialize(unreleased, dated)
    @sections = [Section.new("[Unreleased]", unreleased),
                 *dated.map { |version, texts| Section.new("[#{version}] - 2026-11-28", texts) }]
  end

  def to_s = @sections.join("\n")
end
