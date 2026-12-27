# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientVersionCommitTest < ClientTestCase
  # Cutter released WRITTEN, a version commit on PASSED that no branch holds,
  # and trunk went on from PASSED to LATER.
  PASSED = "1" * 40
  WRITTEN = "2" * 40
  LATER = "3" * 40
  SUBJECT = "chore: write v0.4.0 into the version files"

  def initialize(name)
    super
    # What GitHub says of WRITTEN, and of the commit where the histories part.
    @base = { sha: WRITTEN, commit: { message: SUBJECT }, parents: [{ sha: PASSED }] }
    @fork = PASSED
  end

  def test_finds_a_version_commit_before_the_commits_after_its_parent
    compare(LATER, "diverged")

    assert client.ancestor?(WRITTEN, LATER)
  end

  def test_finds_a_version_commit_in_the_history_of_none_of_them
    compare(LATER, "diverged")

    refute client.in_history?(WRITTEN, LATER)
  end

  def test_finds_a_version_commit_is_not_before_its_parent
    compare(PASSED, "behind")

    refute client.ancestor?(WRITTEN, PASSED)
  end

  def test_places_a_version_commit_over_its_parent
    compare(PASSED, "behind")

    assert_equal :over, client.place(WRITTEN, PASSED)
  end

  def test_places_a_commit_after_the_version_commits_parent_nowhere_when_cutter_did_not_write_it
    @base[:commit] = { message: "feat: read TSV" }
    compare(PASSED, "behind")

    assert_nil client.place(WRITTEN, PASSED)
  end

  def test_finds_a_version_commit_is_not_before_a_commit_of_a_history_without_its_parent
    @fork = "0" * 40
    compare(LATER, "diverged")

    refute client.ancestor?(WRITTEN, LATER)
  end

  def test_finds_a_version_commit_on_the_branch_that_went_on_from_its_parent
    compare("trunk", "diverged")

    assert client.on_branch?(WRITTEN, "trunk")
  end

  def test_finds_a_version_commit_on_the_branch_whose_tip_is_its_parent
    compare("trunk", "behind")

    assert client.on_branch?(WRITTEN, "trunk")
  end

  def test_finds_a_commit_that_cutter_did_not_write_off_the_branch
    @base[:commit] = { message: "feat: read TSV" }
    compare("trunk", "diverged")

    refute client.on_branch?(WRITTEN, "trunk")
  end

  def test_finds_a_merge_with_a_version_commits_subject_off_the_branch
    @base[:parents] << { sha: LATER }
    compare("trunk", "diverged")

    refute client.on_branch?(WRITTEN, "trunk")
  end

  private

  def compare(head, status)
    stand_in.on("GET #{REPO}/compare/#{WRITTEN}...#{head}?per_page=1",
                { status:, base_commit: @base, merge_base_commit: { sha: @fork } })
  end
end
