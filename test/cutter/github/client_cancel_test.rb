# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientCancelTest < ClientTestCase
  def test_cancels_the_run_by_its_id
    stand_in.on("POST #{REPO}/actions/runs/12/cancel", {}, 202)
    cop.cancel_run(12)

    assert_equal ["POST #{REPO}/actions/runs/12/cancel"], stand_in.requests.map(&:line)
  end

  def test_raises_when_the_run_ended_first
    stand_in.on("POST #{REPO}/actions/runs/12/cancel", {}, 409)

    assert_raises(Cutter::GitHub::Error) { cop.cancel_run(12) }
  end
end
