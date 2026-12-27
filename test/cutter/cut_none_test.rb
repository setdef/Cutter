# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class CutNoneTest < VersionCommitTestCase
  # Runs whose record from the cut workflow has no commit with the version.
  UNCUT = "the cut workflow cut no v0.4.0 in this run, as the summary of its job says, so Cutter releases " \
          "nothing: a later commit's run releases 4f2a9c1's changes"

  def test_releases_nothing_and_writes_nothing_on_the_branch
    cut_none(version("0.3.2"))

    assert_released_nothing_and_warns(UNCUT)
    assert_empty checkout.pushed
  end

  def test_says_what_keeps_a_version_file_from_being_written
    cut_none("module Invoice\nend\n")

    assert_includes annotations, "#{GEM} has no line its declaration describes"
  end

  def test_files_the_releases_issue_for_a_version_file_that_cant_be_written
    cut_none("module Invoice\nend\n")

    assert_equal ["Cutter can't finish the release of `v0.4.0`"], tracker.changes.map(&:title)
  end

  def test_leaves_a_version_that_a_person_raised_past_the_preview
    cut_none(version("1.0.0"))

    assert_includes annotations, "::notice::#{GEM} states 1.0.0, higher than 0.4.0"
  end

  def test_releases_the_runs_commit_when_its_files_state_the_version
    declare(version("0.4.0"))
    run_untagged({}, record: { cut: SHA })

    assert_equal([["v0.4.0", SHA]], github.created.map { [it.tag, it.commit] })
  end

  def test_takes_a_record_whose_commit_is_no_sha_for_one_of_the_runs_commit
    behind
    run_untagged({}, record: { cut: "../7c6b5a4" })

    assert_includes annotations, "the version files at 4f2a9c1 don't all state 0.4.0: #{GEM} states 0.3.2"
  end

  def test_says_which_workflow_pins_another_commit_of_cutter
    run_untagged({}, record: { cut: SHA, cutter: "1a2b3c4#{'0' * 33}" })

    assert_released_nothing_and_warns("the cut workflow ran Cutter at 1a2b3c4, and the release workflow at " \
                                      "c0ffee0, so Cutter releases nothing: pin both at one commit")
  end

  def test_sends_a_changelog_input_to_the_settings_file
    run_untagged({}, record: { cut: SHA, changelog: "docs/CHANGELOG.md" })

    assert_released_nothing_and_warns("the release workflow has a changelog input, which the cut workflow doesn't " \
                                      "read, so Cutter releases nothing: move changelog into .config/cutter.yml, " \
                                      "which both read")
  end

  private

  def cut_none(text)
    declare(text)
    run_untagged({ "CUTTER_ISSUES" => "true" }, record: { cut: nil, tags: [] })
  end
end
