# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"

class IssuesMarkerTest < Minitest::Test
  def test_names_the_problem_in_a_comment_on_the_first_line
    assert_equal "<!-- cutter-issue release+v0.4.0 -->", Cutter::Issues::Marker.new("release v0.4.0").line
  end

  def test_keeps_a_name_from_ending_the_comment
    assert_equal "<!-- cutter-issue build-cop+a--%3Eb -->", Cutter::Issues::Marker.new("build-cop a-->b").line
  end

  def test_reads_the_key_from_a_body_that_starts_with_its_line
    assert_equal "build-cop+trunk", Cutter::Issues::Marker.read("<!-- cutter-issue build-cop+trunk -->\n\nText")
  end

  def test_reads_no_key_from_a_body_that_starts_with_other_text
    assert_nil Cutter::Issues::Marker.read("Text\n<!-- cutter-issue build-cop+trunk -->")
  end

  def test_reads_no_key_from_an_issue_with_no_body
    assert_nil Cutter::Issues::Marker.read(nil)
  end
end
