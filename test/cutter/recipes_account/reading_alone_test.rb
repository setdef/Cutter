# frozen_string_literal: true

require "test_helper"
require "support/reading_test_case"

class RecipesReadingAloneTest < ReadingTestCase
  def test_reads_without_a_login_when_gh_has_none_and_says_so
    fake.log_out

    assert_reads_alone fake.program
  end

  def test_reads_without_a_login_when_there_is_no_gh
    assert_reads_alone "/nowhere/gh"
  end

  def test_stops_when_the_login_of_gh_fails
    fake.fail(FakeGh::STATUS, "The token in GH_TOKEN is invalid.")

    assert_equal "gh auth status failed; run this again after you fix this: The token in GH_TOKEN is invalid.",
                 assert_raises(Cutter::CommandLine::Refusal) { reading }.message
  end

  private

  def assert_reads_alone(program)
    github.on("GET /repos/acme/invoice")
    reading(program).request("GET", "repos/acme/invoice").check

    assert_equal [nil], GitHubStandIn::Request.credentials(github.requests, "/repos/")
    assert_includes log.string, "gh has no login for github.com, so cutter reads GitHub without one"
  end
end
