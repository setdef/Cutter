# frozen_string_literal: true

require "test_helper"
require "support/branch_run"

class ReleaseBisectExecutableTest < Minitest::Test
  # A workflow_dispatch on a branch the build cop made for a trial.
  BISECT = { "GITHUB_EVENT_NAME" => "workflow_dispatch", "GITHUB_REF_TYPE" => "branch",
             "GITHUB_REF_NAME" => "bisect/4f2a9c1" }.freeze

  def test_succeeds_for_a_dispatch_on_a_bisect_branch
    assert_equal 0, BranchRun.of(BISECT).status
  end

  def test_says_in_a_notice_that_it_previews_nothing_on_the_branch
    assert_equal "::notice::Cutter previews nothing for the branch bisect/4f2a9c1, since it previews only trunk " \
                 "or a release/X.Y branch.\n",
                 LogLines.annotations(BranchRun.of(BISECT).out)
  end

  def test_asks_github_only_for_the_settings_file_on_a_bisect_branch
    assert_equal ["GET /repos/acme/invoice/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}"],
                 BranchRun.of(BISECT).requests.map(&:line)
  end
end
