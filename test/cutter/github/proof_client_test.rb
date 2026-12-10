# frozen_string_literal: true

require "test_helper"
require "cutter/github/proof_client"
require "support/client_test_case"

class GitHubProofClientTest < ClientTestCase
  SHA = "4f2a9c1#{'0' * 33}".freeze
  PARENT = "3e1d2c4#{'0' * 33}".freeze
  BLOB = "a" * 40

  def test_reads_a_commits_subject_and_parent_from_its_commit_object
    stand_in.on("GET #{REPO}/git/commits/#{SHA}", { message: "chore: record v0.4.0 in the changelog\n",
                                                    parents: [{ sha: PARENT }] })
    shown = proof.commit(SHA)

    assert_equal ["v0.4.0", PARENT], [shown.cutter.recorded_tag, shown.parent]
  end

  def test_gives_the_entries_of_a_commits_tree
    stand_in.on("GET #{REPO}/git/trees/#{SHA}?recursive=1",
                { tree: [{ path: "CHANGELOG.md", mode: "100644", type: "blob", sha: BLOB }], truncated: false })

    assert_equal({ "CHANGELOG.md" => ["100644", "blob", BLOB] }, proof.entries(SHA).to_h.transform_values(&:key))
  end

  def test_gives_the_jobs_of_another_run
    stand_in.on("GET #{REPO}/actions/runs/5/jobs?filter=latest&per_page=30",
                { total_count: 1, jobs: [{ id: 1, name: "test", conclusion: "success", steps: [] }] })

    assert_equal([["test", true]], proof.run_jobs(5).map { [it.name, it.passed?] })
  end

  private

  def proof = Cutter::GitHub::ProofClient.new(connection, "acme/invoice", "7")
end
