# frozen_string_literal: true

require "test_helper"
require "support/version_test_case"

class VersionCommandPullRequestTest < VersionTestCase
  def initialize(name)
    super
    @message = "Cutter does nothing in a run for a pull request."
  end

  def test_passes_asking_github_nothing_and_recording_nothing
    run_pull_request

    assert_equal [0, [], nil], [status, github.requests, record]
  end

  def test_names_no_version_and_says_that_it_does_nothing
    run_pull_request

    assert_equal ["commit=\nversion=\ntag=\nversions={}\n", "::notice::#{@message}\n", "#{@message}\n"],
                 [outputs, annotations, summary]
  end

  private

  def run_pull_request = run_with("GITHUB_EVENT_NAME" => "pull_request", "GITHUB_REF_NAME" => "7/merge")
end
