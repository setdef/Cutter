# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepRewordedTest < RecordStepTestCase
  TIP = "c0ffee0".ljust(40, "0")
  # v0.4.0's fix, reworded after its tagged commit.
  REWORDED = InvoiceChangelog::TAGGED.sub("with no lines", "without lines")
  # The files trunk has once one commit after the tagged one reworded it.
  FILES = InvoiceRepository::HELD.fetch(:files).merge(["CHANGELOG.md", TIP] => REWORDED).freeze
  DOUBT = "Cutter took \"`invoice void` no longer fails on an invoice without lines.\" in CHANGELOG.md at c0ffee0 on " \
          "trunk out of ## [Unreleased] with v0.4.0's entries, since only commits that change documentation alone " \
          "reworded it; add it again if it states a change that v0.4.0 doesn't have"

  def initialize(name)
    super
    @checkout = FakeCheckout.new(TRUNK.merge("CHANGELOG.md" => REWORDED))
  end

  def test_takes_an_entry_that_a_commit_of_documentation_reworded_out_of_unreleased
    record_after("CHANGELOG.md")

    assert_match(/\A## \[Unreleased\]\n\n## \[0\.4\.0\]/, pushed_file("CHANGELOG.md"))
  end

  def test_warns_of_the_reworded_entry_it_takes_out
    record_after("CHANGELOG.md")

    assert_equal(["#{DOUBT}.", "::warning::#{DOUBT}"], [summary, out.string].map { it.lines(chomp: true).first })
  end

  def test_leaves_an_entry_that_a_commit_of_code_changed_under_unreleased
    record_after("CHANGELOG.md", "lib/invoice.rb")

    fixed = "### Fixed\n\n- `invoice void` no longer fails on an invoice without lines.\n"

    assert pushed_file("CHANGELOG.md").start_with?("## [Unreleased]\n\n#{fixed}\n## [0.4.0]")
  end

  private

  def record_after(*paths)
    # Trunk has one commit after the tagged one, which changes these files.
    held = InvoiceRepository::HELD
    @github = FakeGitHub.new(**held, trunk: [*held.fetch(:trunk), TIP], files: FILES, changed: { TIP => paths })
    record
  end
end
