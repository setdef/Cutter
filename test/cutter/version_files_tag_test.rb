# frozen_string_literal: true

require "test_helper"
require "cutter/toggles"
require "support/command_test_case"

class VersionFilesTagTest < CommandTestCase
  SETTINGS = "version-files:\n  - {path: lib/invoice/version.rb, kind: version.rb}\n"

  def test_releases_a_tag_whose_tree_states_its_version
    declare("0.4.0")

    assert_equal [0, ["v0.4.0"]], [run_with, github.published.map(&:tag)]
  end

  def test_stops_a_tag_whose_tree_states_another_version_and_says_what_it_states
    declare("0.3.2")

    assert_equal [1, [], "the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.2; " \
                         "tag the next version on a commit whose version files state it\n"],
                 [run_with, github.published, summary]
  end

  def test_stops_a_tag_whose_tree_states_the_release_before_in_a_file_it_finds
    declare("0.3.2", settings: "title: Invoice\n")

    assert_equal [1, "the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.2; " \
                     "tag the next version on a commit whose version files state it\n"],
                 [run_finding, summary]
  end

  def test_releases_a_tag_whose_tree_states_the_release_before_in_a_file_the_project_doesnt_list
    declare("0.3.2", settings: "title: Invoice\n")

    assert_equal [0, ["v0.4.0"]], [run_with, github.published.map(&:tag)]
  end

  def test_stops_a_tag_whose_tree_states_another_version_in_a_file_that_stated_the_release_before
    declare("0.3.3", settings: "title: Invoice\n", released: "0.3.2")

    assert_equal [1, "the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.3; " \
                     "tag the next version on a commit whose version files state it\n"],
                 [run_finding, summary]
  end

  private

  def run_finding = Cutter::Toggles.with(:found_version_files) { run_with }

  def declare(version, settings: SETTINGS, released: nil)
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => settings,
                                                        ["lib/invoice/version.rb", SHA] => %(VERSION = "#{version}"\n))
    files[["lib/invoice/version.rb", InvoiceRepository::RELEASED]] = %(VERSION = "#{released}"\n) if released
    @github = FakeGitHub.new(**InvoiceRepository::HELD, files:, jobs: PASSED)
  end
end
