# frozen_string_literal: true

require "test_helper"
require "support/canned_untagged"
require "support/github_stand_in"
require "support/version_run"

class CutExecutableTest < Minitest::Test
  # One run serves every test, since it gives the same result each time. The
  # project has no version file.
  RUN = GitHubStandIn.open do |stand_in|
    CannedUntagged.new(stand_in).answer("a")
    VersionRun.of("cut", stand_in)
  end

  def test_gives_the_build_the_runs_commit
    assert_equal [0, true], [RUN.status, RUN.outputs.include?("commit=#{StepEnvironment::SHA}\n")]
  end

  def test_records_the_commit_and_the_tag_for_the_release_job
    assert_equal [StepEnvironment::SHA, ["v0.4.0"]], RUN.record.values_at("cut", "tags")
  end

  def test_reads_the_token_from_standard_input_alone
    assert_equal ["Bearer secret-token"], RUN.tokens
  end
end
