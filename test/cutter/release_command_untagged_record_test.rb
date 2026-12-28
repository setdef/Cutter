# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedRecordTest < UntaggedTestCase
  UNNAMED = "the version workflow named no v0.4.0 for this run's build, so its files may carry another version, " \
            "and Cutter releases nothing: a later commit's run releases 4f2a9c1's changes"
  NO_OBJECT = "the version workflow's record in this run is no JSON object, so Cutter releases nothing"

  def test_says_how_to_add_the_version_workflow_when_the_run_has_no_record
    status = run_untagged(record: nil)

    assert_equal 0, status
    assert_released_nothing_and_notes("4f2a9c1 would release as v0.4.0, but this run has no record of what its " \
                                      "build was given, so its files may carry another version, and Cutter " \
                                      "releases nothing: add a job that calls " \
                                      "setdef/Cutter/.github/workflows/cut.yml, have your build jobs check out its " \
                                      "commit output, and put the job in the needs of your build jobs and your " \
                                      "release job")
  end

  def test_releases_nothing_when_the_version_workflow_ran_another_commit_of_cutter
    run_untagged(record: { cutter: "1234567#{'0' * 33}" })

    assert_released_nothing_and_warns("the version workflow ran Cutter at 1234567, and the release workflow at " \
                                      "c0ffee0, so Cutter releases nothing: pin both at one commit")
  end

  def test_releases_nothing_when_the_version_workflow_read_another_changelog
    run_untagged(record: { changelog: "docs/CHANGELOG.md" })

    assert_released_nothing_and_warns("the version workflow's changelog input differs from the release " \
                                      "workflow's, so Cutter releases nothing: give both the same changelog input")
  end

  def test_releases_nothing_when_the_version_workflow_read_other_packages
    run_untagged(record: { packages: "invoice/ gems/invoice/CHANGELOG.md" })

    assert_released_nothing_and_warns("the version workflow's packages input differs from the release " \
                                      "workflow's, so Cutter releases nothing: give both the same packages input")
  end

  def test_releases_nothing_when_the_build_carries_another_version
    run_untagged(record: { tags: ["v0.3.3"] })

    assert_released_nothing_and_warns(UNNAMED)
  end

  def test_releases_nothing_when_the_build_was_told_no_version
    run_untagged(record: { tags: [] })

    assert_released_nothing_and_warns(UNNAMED)
  end

  def test_says_the_build_was_told_no_version_when_the_version_workflow_could_not_read_the_settings
    run_untagged(record: JSON.generate(RECORD.except(:changelog, :packages).merge(tags: [])))

    assert_released_nothing_and_warns(UNNAMED)
  end

  def test_releases_nothing_when_the_record_is_no_json
    run_untagged(record: "{")

    assert_released_nothing_and_warns(NO_OBJECT)
  end

  def test_releases_nothing_when_the_record_is_a_json_array
    run_untagged(record: "[]")

    assert_released_nothing_and_warns(NO_OBJECT)
  end

  def test_releases_nothing_when_the_record_is_json_null
    run_untagged(record: "null")

    assert_released_nothing_and_warns(NO_OBJECT)
  end

  def test_releases_nothing_when_the_record_is_a_json_number
    run_untagged(record: "3")

    assert_released_nothing_and_warns(NO_OBJECT)
  end

  def test_releases_nothing_when_the_record_is_a_json_string
    run_untagged(record: '"cutter"')

    assert_released_nothing_and_warns(NO_OBJECT)
  end
end
