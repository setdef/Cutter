# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientTest < ClientTestCase
  def test_lists_the_runs_jobs_on_their_latest_attempt_across_pages
    stand_in.paginate(CannedRelease::JOBS, { jobs: [{ id: 1, name: "test", conclusion: "success" }] }, "/page-2")
    stand_in.on("GET /page-2", { jobs: [{ id: 2, name: "release / release", conclusion: nil }] })

    assert_equal([[1, "test", true], [2, "release / release", false]],
                 client.jobs.map { |job| [job.id, job.name, job.passed?] })
  end

  def test_finds_a_release_by_its_tag
    stand_in.on("GET #{REPO}/releases/tags/v0.4.0", { id: 5 })

    assert client.release?("v0.4.0")
  end

  def test_finds_no_release_where_github_finds_none
    refute client.release?("v0.5.0")
  end

  def test_knows_an_annotated_tag
    canned.tag("tag")

    assert client.annotated_tag?("v0.4.0")
  end

  def test_knows_a_lightweight_tag
    canned.tag("commit")

    refute client.annotated_tag?("v0.4.0")
  end
end
