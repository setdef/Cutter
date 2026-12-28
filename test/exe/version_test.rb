# frozen_string_literal: true

require "test_helper"
require "support/canned_release"
require "support/github_stand_in"
require "support/version_run"

class VersionExecutableTest < Minitest::Test
  # One run serves every test, since it gives the same result each time.
  RUN = GitHubStandIn.open do |stand_in|
    CannedRelease.new(stand_in).history
    VersionRun.of("version", stand_in)
  end

  def test_names_the_version_a_push_to_trunk_would_release_as
    assert_equal [0, "commit=#{StepEnvironment::SHA}\nversion=0.4.0\ntag=v0.4.0\nversions={\"\":\"0.4.0\"}\n"],
                 [RUN.status, RUN.outputs]
  end

  def test_records_the_tag_for_the_release_job
    assert_equal ["v0.4.0"], RUN.record.fetch("tags")
  end

  def test_reads_the_token_from_standard_input_alone
    assert_equal ["Bearer secret-token"], RUN.tokens
  end
end
