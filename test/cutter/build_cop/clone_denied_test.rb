# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/clone"
require "cutter/push_answer"

class BuildCopCloneDeniedTest < Minitest::Test
  Checkout = Struct.new(:answer) do
    def branch = "trunk"

    def push = answer
  end

  PUSH = ->(answer) { Cutter::BuildCop::Clone.new(Checkout.new(answer), nil).push }

  def test_gives_a_push_that_githubs_answer_denied_as_a_problem_for_a_person
    err = "remote: Permission to acme/invoice.git denied to github-actions[bot].\n" \
          "fatal: unable to access 'https://github.com/acme/invoice.git/': The requested URL returned error: 403\n"
    pushed = PUSH.call(Cutter::PushAnswer.new("", false, "trunk", err)).then { [it.class, it.to_s] }

    assert_equal [Cutter::BuildCop::Unpushed, "GitHub answered 403 to the push to trunk"], pushed
  end

  def test_leaves_a_push_that_failed_on_githubs_side_for_a_later_run
    err = "fatal: unable to access 'https://github.com/acme/invoice.git/': The requested URL returned error: 502\n"
    pushed = PUSH.call(Cutter::PushAnswer.new("", false, "trunk", err))

    assert_instance_of Cutter::BuildCop::Later, pushed
  end
end
