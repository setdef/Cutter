# frozen_string_literal: true

require "test_helper"
require "support/fixtures"
require "tasks/doc_coverage"

class DocCoverageTest < Minitest::Test
  FIXTURES = Fixtures.new("doc_coverage")

  def test_is_complete_when_every_declaration_has_a_doc_comment
    coverage = DocCoverage.new([FIXTURES.path("documented.rbs")])

    capture_subprocess_io { assert_predicate coverage, :complete? }
  end

  def test_is_incomplete_and_names_a_declaration_without_a_doc_comment
    coverage = DocCoverage.new([FIXTURES.path("undocumented.rbs")])
    report, = capture_subprocess_io { refute_predicate coverage, :complete? }

    assert_match "Widget#height", report
  end

  def test_is_complete_with_no_files
    assert_predicate DocCoverage.new([]), :complete?
  end
end
