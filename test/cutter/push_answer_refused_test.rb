# frozen_string_literal: true

require "test_helper"
require "cutter/push_answer"

class PushAnswerRefusedTest < Minitest::Test
  def self.answer(reason)
    Cutter::PushAnswer.new("!\tHEAD:refs/heads/trunk\t#{reason}\n", false, "trunk")
  end

  def test_is_refused_when_github_gave_a_reason
    assert_predicate PushAnswerRefusedTest.answer("[remote rejected] (protected branch hook declined)"), :refused?
  end

  def test_isnt_refused_when_another_push_came_first
    answers = ["[rejected] (non-fast-forward)", "[rejected] (fetch first)"].map { PushAnswerRefusedTest.answer(it) }

    refute(answers.any?(&:refused?))
  end

  def test_isnt_refused_when_the_push_landed_or_git_failed_otherwise
    refute([true, false].any? { Cutter::PushAnswer.new("", it, "trunk").refused? })
  end
end
