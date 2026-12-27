# frozen_string_literal: true

require "test_helper"
require "support/cut_test_case"

class CutCommitJudgedTest < CutTestCase
  LIMIT = "a commit that writes versions changes only the version files' lines that state them, from lower ones"
  UNRELATED = "it is no version commit of Cutter's on 4f2a9c1"

  def test_releases_nothing_from_a_commit_that_changes_another_file
    writes(GEM => version("0.4.0"), "README.md" => "# Mine\n")

    assert_parted("it changes README.md, where #{LIMIT}")
  end

  def test_releases_nothing_from_a_commit_that_leaves_a_version_file_out
    writes({})

    assert_parted("it leaves #{GEM} at a lower version")
  end

  def test_releases_nothing_from_a_commit_on_another_one
    made_as(SUBJECT, InvoiceRepository::RELEASED)

    assert_parted(UNRELATED)
  end

  def test_releases_nothing_from_a_commit_whose_subject_is_not_cutters
    made_as("feat: mine", SHA)

    assert_parted(UNRELATED)
  end

  def test_releases_nothing_from_a_commit_whose_subject_has_a_tag_of_no_version
    made_as("chore: write 0.4.0 into the version files", SHA)

    assert_parted("0.4.0 is not v plus a version such as v0.4.0")
  end

  def test_releases_nothing_from_a_commit_whose_tree_github_lists_in_part
    cut(entries: { CUT => nil })

    assert_parted("GitHub cut short its listing of a tree")
  end
end
