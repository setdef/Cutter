# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientChangedFilesTest < ClientTestCase
  SHA = "b" * 40
  COMMIT = "GET #{REPO}/commits/#{SHA}?per_page=100".freeze

  def test_lists_each_file_the_commit_changes
    stand_in.on(COMMIT, { sha: SHA, files: [{ filename: "lib/invoice.rb" }, { filename: "README.md" }] })

    assert_equal ["lib/invoice.rb", "README.md"], cop.changed_files(SHA).paths
  end

  def test_lists_where_a_renamed_file_was_too
    stand_in.on(COMMIT, { files: [{ filename: "ci.yml", previous_filename: ".github/workflows/ci.yml" }] })

    assert_equal ["ci.yml", ".github/workflows/ci.yml"], cop.changed_files(SHA).paths
  end

  def test_follows_the_pages_of_files
    stand_in.paginate(COMMIT, { files: [{ filename: "lib/invoice.rb" }] }, "/commit-page-2")
    stand_in.on("GET /commit-page-2", { files: [{ filename: ".github/workflows/ci.yml" }] })

    assert_equal ["lib/invoice.rb", ".github/workflows/ci.yml"], cop.changed_files(SHA).paths
  end

  def test_is_at_the_limit_when_github_lists_3000_files
    assert_predicate listing(3000) { { filename: "lib/part#{it}.rb" } }, :at_limit?
  end

  def test_is_not_at_the_limit_one_file_short_of_it
    refute_predicate listing(2999) { { filename: "lib/part#{it}.rb" } }, :at_limit?
  end

  def test_counts_a_renamed_file_once_toward_the_limit
    refute_predicate listing(2999) { { filename: "new#{it}.rb", previous_filename: "old#{it}.rb" } }, :at_limit?
  end

  private

  def listing(count, &)
    stand_in.on(COMMIT, { files: Array.new(count, &) })
    cop.changed_files(SHA)
  end
end
