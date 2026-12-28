# frozen_string_literal: true

require "test_helper"
require "support/canned_build_cop"
require "support/client_test_case"

class GitHubClientMadeRunTest < ClientTestCase
  SECOND = CannedBuildCop.ci_run(2, "2" * 40)

  def test_gives_one_run_by_its_id
    stand_in.on("GET #{REPO}/actions/runs/2", SECOND)

    assert_equal "2" * 40, cop.run(2).commit
  end

  def test_gives_nil_for_a_run_that_the_repository_doesnt_have
    assert_nil cop.run(9)
  end

  def test_asks_for_the_tags_once
    stand_in.on("GET #{REPO}/tags?per_page=100", [{ name: "v0.4.0", commit: { sha: "4f2a9c1" } }])
    build_cop = cop

    assert_equal [{ "v0.4.0" => "4f2a9c1" }] * 2, Array.new(2) { build_cop.tags }
    assert_equal 1, stand_in.requests.size
  end
end
