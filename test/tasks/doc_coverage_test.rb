# frozen_string_literal: true

require "test_helper"
require "tasks/doc_coverage"

class DocCoverageTest < Minitest::Test
  FIXTURES = File.expand_path("../fixtures/doc_coverage", __dir__)

  def test_is_complete_when_every_declaration_has_a_doc_comment
    capture_subprocess_io { assert_predicate coverage("documented.rbs"), :complete? }
  end

  def test_is_incomplete_and_names_a_declaration_without_a_doc_comment
    report, = capture_subprocess_io { refute_predicate coverage("undocumented.rbs"), :complete? }

    assert_match "Widget#height", report
  end

  def test_is_complete_with_no_files
    assert_predicate DocCoverage.new([]), :complete?
  end

  private

  def coverage(name) = DocCoverage.new([File.join(FIXTURES, name)])
end
