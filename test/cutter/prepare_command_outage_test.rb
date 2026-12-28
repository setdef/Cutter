# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandOutageTest < PrepareTestCase
  def test_releases_nothing_and_succeeds_when_github_fails
    outage

    assert_equal 0, prepare
    assert_left_alone("a later run for trunk releases what this one left")
  end

  def test_files_no_issue_for_an_outage
    outage
    prepare

    assert_empty tracker.changes
  end

  def test_releases_nothing_and_succeeds_without_a_token
    held(problem: "no token")

    assert_equal 0, prepare
    assert_left_alone(Cutter::PrepareCommand::TOKENLESS)
  end

  private

  def outage
    error = Cutter::GitHub::Error.answered("GET /repos/acme/invoice/commits", 502)
    scene.github.define_singleton_method(:recent_commits) { |_tip| raise error }
  end
end
