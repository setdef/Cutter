# frozen_string_literal: true

require "test_helper"
require "support/proven_test_case"

class ProvenRecordTest < ProvenTestCase
  # A settings file that gives the release workflow's settings.
  RELEASE = "changelog: CHANGELOG.md\n"
  LIMIT = "a commit that records a release changes only CHANGELOG.md and the version files' lines that state a " \
          "version, from lower ones"
  LISTED = "## [Unreleased]\n\n### Added\n\n- Reads CSV.\n"
  SUBJECT = Cutter::CutterCommit.record("v0.4.0").to_s
  RECORDED = "## [Unreleased]\n\n## [0.4.0] - 2026-12-09\n\n### Added\n\n- Reads CSV.\n"

  def test_proves_a_record_commit_that_changes_only_the_changelog_after_a_passing_run
    recorded(RELEASE)

    assert_proven("it records v0.4.0 in CHANGELOG.md and changes nothing else", "record")
  end

  def test_doubts_a_record_commit_of_a_project_with_a_record_command
    recorded("record-command: bin/raise\n")

    assert_doubted("the project has a record-command, whose changes Cutter can't judge")
  end

  def test_doubts_a_record_commit_whose_settings_come_from_the_inputs
    recorded(declared)

    assert_doubted("Cutter reads a project's record-command only from .config/cutter.yml, and the commit has no such " \
                   "file that holds any of the release workflow's settings, so Cutter can't tell whether one made " \
                   "part of it")
  end

  def test_doubts_a_record_commit_that_changes_another_file
    recorded(RELEASE, "README.md" => "Invoice\n")

    assert_doubted("it changes README.md, where #{LIMIT}")
  end

  def test_doubts_a_record_commit_of_a_tag_of_no_package
    recorded("packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n")

    assert_doubted("v0.4.0 starts with no package's tag prefix: invoice/")
  end

  def test_doubts_a_record_commit_that_adds_the_changelog
    hold(SUBJECT, { PARENT => { settings_file => RELEASE },
                    SHA => { settings_file => RELEASE, "CHANGELOG.md" => RECORDED } })

    assert_doubted("it changes CHANGELOG.md, where a commit that records a release changes only CHANGELOG.md")
  end

  private

  def recorded(settings, added = {})
    hold(SUBJECT, { PARENT => { settings_file => settings, "CHANGELOG.md" => LISTED },
                    SHA => { settings_file => settings, "CHANGELOG.md" => RECORDED, **added } })
  end
end
