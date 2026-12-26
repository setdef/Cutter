# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"
require "cutter/build_cop/unpushed"

class BuildCopCloneRefusalTest < CloneTestCase
  REFUSAL = "GitHub refused the push to trunk: [remote rejected] (pre-receive hook declined)"

  def test_gives_githubs_refusal_as_a_problem_for_a_person
    clone.revert(tip, MESSAGE)
    decline
    pushed = clone.push

    assert_equal [Cutter::BuildCop::Unpushed, REFUSAL], [pushed.class, pushed.to_s]
  end

  private

  def decline
    hook = File.join(trunk.url, "hooks", "pre-receive")
    File.write(hook, "#!/bin/sh\nexit 1\n")
    File.chmod(0o755, hook)
  end
end
