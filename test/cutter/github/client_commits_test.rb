# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientCommitsTest < ClientTestCase
  BASE = "a" * 40
  READS = "b" * 40
  WRITES = "c" * 40
  COMPARE = "GET #{REPO}/compare/#{BASE}...trunk?per_page=100".freeze

  def self.commit(sha, message, parents: [BASE]) = { sha:, commit: { message: }, parents: parents.map { { sha: it } } }

  LISTED = [commit(READS, "feat: reads CSV"), commit(WRITES, "feat: writes CSV")].freeze

  def test_lists_the_commits_after_the_base_oldest_first
    stand_in.on(COMPARE, { status: "ahead", commits: LISTED })

    assert_equal([[READS, "feat: reads CSV"], [WRITES, "feat: writes CSV"]], listed.map { [it.sha, it.subject] })
  end

  def test_reads_each_commits_parents
    stand_in.on(COMPARE, { commits: [self.class.commit(READS, "Merge branch 'csv'", parents: [BASE, WRITES])] })

    assert_equal "it is a merge commit", listed.first.refusal
  end

  def test_follows_the_pages_of_commits
    stand_in.paginate(COMPARE, { commits: LISTED.take(1) }, "/compare-page-2")
    stand_in.on("GET /compare-page-2", { commits: LISTED.drop(1) })

    assert_equal [READS, WRITES], listed.map(&:sha)
  end

  def test_puts_each_part_of_a_branch_name_in_the_path_on_its_own
    line = "GET #{REPO}/compare/#{BASE}...release/1.0%23fix?per_page=100"
    stand_in.on(line, { commits: [] })
    cop.commits(BASE, "release/1.0#fix")

    assert_equal line, request(0).line
  end

  private

  def listed = cop.commits(BASE, "trunk")
end
