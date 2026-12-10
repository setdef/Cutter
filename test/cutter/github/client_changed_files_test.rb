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
end
