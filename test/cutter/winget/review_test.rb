# frozen_string_literal: true

require "test_helper"
require "cutter/winget/review"

class WinGetReviewTest < Minitest::Test
  READ = ->(*labels) { Cutter::WinGet::Review.new(labels).then { [it.passing, it.asks.keys] } }

  def test_waits_for_microsoft_when_nothing_failed
    assert_equal [[], []],
                 READ.call("New-Package", "Azure-Pipeline-Passed", "Needs-Attention", "Validation-Executable-Error")
  end

  def test_leaves_a_failure_that_may_pass_to_cutter
    assert_equal [%w[Error-Hash-Mismatch], []], READ.call("Error-Hash-Mismatch", "Needs-Author-Feedback")
  end

  def test_leaves_to_a_person_what_no_change_settles
    assert_equal [[], %w[Needs-CLA Policy-Test-1.2 Validation-Defender-Error]],
                 READ.call("Needs-CLA", "Internal-Error", "Policy-Test-1.2", "Validation-Defender-Error")
  end

  def test_passes_a_reviewers_question_on
    assert_equal [[], %w[Needs-Author-Feedback]], READ.call("Azure-Pipeline-Passed", "Needs-Author-Feedback")
  end

  def test_says_what_a_person_does_about_a_label
    { "Needs-CLA" => "a person has to agree", "Policy-Test-2.7" => "Microsoft's policies", "Binary-Validation-Error" =>
      "a virus scan", "Changes-Requested" => "read what the reviewer" }.each do |label, hint|
      assert_operator Cutter::WinGet::Review.hint(label), :start_with?, hint
    end
  end
end
