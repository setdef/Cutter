# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientWorkflowsTest < ClientTestCase
  RELEASED = "1" * 40
  # The listing of .github, with a workflows folder whose tree's SHA is made
  # of the letter given, or with none for nil.
  LISTING = lambda do |letter|
    folder = letter && { name: "workflows", type: "dir", sha: letter * 40 }
    [{ name: "CODEOWNERS", type: "file", sha: "e" * 40 }, folder].compact
  end

  def test_finds_the_same_workflow_files_when_both_folders_have_one_tree
    listing = LISTING["a"]

    refute differ?(listing, listing)
  end

  def test_finds_workflow_files_that_differ_when_the_folders_trees_do
    assert differ?(LISTING["a"], LISTING["b"])
  end

  def test_finds_workflow_files_that_differ_when_the_default_branch_has_none
    assert differ?(LISTING["a"], LISTING[nil])
  end

  def test_finds_workflow_files_that_differ_when_the_commit_has_no_github_folder
    assert differ?(nil, LISTING["a"])
  end

  def test_finds_the_same_workflow_files_when_neither_has_a_github_folder
    refute differ?(nil, nil)
  end

  def test_takes_a_github_file_for_no_workflow_folder
    assert differ?({ name: ".github", type: "file", sha: "d" * 40 }, LISTING["a"])
  end

  private

  def differ?(at_commit, at_default)
    # The stand-in answers 404 for a listing it holds no answer for, as
    # GitHub answers for a path the commit lacks.
    { "?ref=#{RELEASED}" => at_commit, "" => at_default }.each do |query, listing|
      stand_in.on("GET #{REPO}/contents/.github#{query}", listing) if listing
    end
    client.workflows_differ?(RELEASED)
  end
end
