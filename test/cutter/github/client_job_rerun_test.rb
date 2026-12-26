# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientJobRerunTest < ClientTestCase
  # Each status with what GitHub's answer leaves: nothing for a job it runs
  # again, a refusal that every run gets, and one that a later run may not.
  ANSWERS = { 201 => nil, 403 => Cutter::GitHub::Denied, 404 => Cutter::GitHub::Error }.freeze

  def test_asks_github_to_run_the_job_again
    ANSWERS.each do |status, error|
      stand_in.on("POST #{REPO}/actions/jobs/34/rerun", {}, status)

      assert_equal [status, error], [status, raised]
    end
  end

  private

  def raised
    cop.rerun_job(34)
    nil
  rescue Cutter::GitHub::Error
    Cutter::GitHub::Error.caught.class
  end
end
