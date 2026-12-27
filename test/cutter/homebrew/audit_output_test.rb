# frozen_string_literal: true

require "test_helper"
require "cutter/homebrew/audit_output"

class HomebrewAuditOutputTest < Minitest::Test
  # What `brew audit` of Homebrew 7.0.22 wrote.
  FAULTY = <<~TEXT
    Error: 2 problems in 1 formula detected.
    example/tools/alibi
      * line 19, col 14: `sha256` should be 64 characters
      * line 2, col 9: Description shouldn't start with an article.
  TEXT
  BROKEN = "Error: example/tools/alibi: /home/x/Formula/alibi.rb:19: syntax errors found\n  17 |     on_arm do\n"
  LACKING = "Error: example/tools/alibi: formula requires at least a URL\nWarning: Removed Sorbet lines\n"
  READ = { FAULTY => ["`sha256` should be 64 characters", "Description shouldn't start with an article."],
           BROKEN => ["syntax errors found"], LACKING => ["formula requires at least a URL"] }.freeze

  def test_reads_each_fault_without_its_place_and_what_kept_homebrew_from_looking
    assert_equal(READ, READ.to_h { |text, _| [text, Cutter::Homebrew::AuditOutput.new(text).faults] })
  end

  def test_passes_no_formula_when_homebrew_fails_and_says_nothing_it_can_read
    error = assert_raises(Cutter::Unpublishable) { Cutter::Homebrew::AuditOutput.new("Killed\n").faults }

    assert_equal Cutter::Homebrew::AuditOutput::NOTHING, error.message
  end
end
