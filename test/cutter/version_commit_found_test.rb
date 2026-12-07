# frozen_string_literal: true

require "test_helper"
require "cutter/toggles"
require "support/version_commit_test_case"

class VersionCommitFoundTest < VersionCommitTestCase
  # acme/invoice's settings file says nothing of its version files.
  UNDECLARED = "release-without-tag: true\n"
  RAISED = "lib/invoice/version.rb states 1.0.0, higher than 0.4.0, which this run previews as v0.4.0, so Cutter " \
           "writes nothing into the version files at 4f2a9c1 and releases nothing from 4f2a9c1 as v0.4.0: it never " \
           "lowers a version"

  def test_writes_the_version_into_the_files_it_finds_and_releases_nothing
    declare(version("0.3.2"), settings: UNDECLARED)
    run_finding

    assert_equal [[["chore: write v0.4.0 into the version files", version("0.4.0")]], []],
                 [written, github.published]
  end

  def test_releases_a_commit_whose_files_state_its_version
    assert_writes_nothing_and_releases(version("0.4.0"), UNDECLARED) { run_finding }
  end

  def test_writes_nothing_and_releases_nothing_where_a_person_raised_a_file_it_finds
    raise_by_hand
    run_finding

    assert_released_nothing_and_notes(RAISED)
    assert_empty written
  end

  def test_finds_nothing_for_a_project_that_declares_an_empty_list
    assert_writes_nothing_and_releases(version("0.3.2"), "version-files: []\n") { run_finding }
  end

  def test_finds_nothing_while_finding_is_off
    assert_writes_nothing_and_releases(version("0.3.2"), UNDECLARED) { run_untagged }
  end

  private

  def run_finding = Cutter::Toggles.with(:found_version_files) { run_untagged }

  def assert_writes_nothing_and_releases(text, settings)
    declare(text, settings:)
    yield

    assert_equal [[], ["v0.4.0"]], [written, github.published.map(&:tag)]
  end

  def raise_by_hand
    # The file stated 0.3.2 in v0.3.2's tree, and a person raised it to 1.0.0 since.
    raised = version("1.0.0")
    held(files: HELD.fetch(:files).merge([".config/cutter.yml", SHA] => UNDECLARED, [GEM, SHA] => raised,
                                         [GEM, InvoiceRepository::RELEASED] => version("0.3.2")))
    tip({ GEM => raised })
  end
end
