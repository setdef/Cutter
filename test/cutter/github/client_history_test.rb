# frozen_string_literal: true

require "test_helper"
require "cutter/github/client"
require "support/client_test_case"

class GitHubClientHistoryTest < ClientTestCase
  RELEASED = "a" * 40
  TIP = "b" * 40

  def test_lists_the_commits_after_a_release_with_their_parents
    listed = [{ sha: TIP, commit: { message: "docs: reword" }, parents: [{ sha: RELEASED }] }]
    stand_in.on("GET #{REPO}/compare/#{RELEASED}...#{TIP}?per_page=100", { commits: listed })

    assert_equal([[TIP, RELEASED]], releaser.commits(RELEASED, TIP).map { [it.sha, it.parent] })
  end

  def test_lists_the_files_a_commit_changes
    stand_in.on("GET #{REPO}/commits/#{TIP}?per_page=100", { files: [{ filename: "CHANGELOG.md" }] })

    assert_equal ["CHANGELOG.md"], releaser.changed_files(TIP).paths
  end

  private

  def releaser = Cutter::GitHub::Client.new(connection, "acme/invoice", "7")
end
