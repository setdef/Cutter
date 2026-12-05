# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitFoundTest < VersionCommitTestCase
  # acme/invoice declares no version files, and its settings file holds the
  # release workflow's settings alone.
  UNDECLARED = "release-without-tag: true\n"

  def test_writes_the_version_into_the_files_it_finds_and_releases_nothing
    declare(version("0.3.2"), settings: UNDECLARED)
    run_untagged

    assert_equal [[["chore: write v0.4.0 into the version files", version("0.4.0")]], []],
                 [written, github.published]
  end

  def test_releases_a_commit_whose_files_state_no_release_before_it
    declare(version("0.4.0"), settings: UNDECLARED)
    run_untagged

    assert_equal [[], ["v0.4.0"]], [written, github.published.map(&:tag)]
  end

  def test_finds_nothing_in_a_project_that_declares_an_empty_list
    declare(version("0.3.2"), settings: "version-files: []\n")
    run_untagged

    assert_equal [[], ["v0.4.0"]], [written, github.published.map(&:tag)]
  end
end
