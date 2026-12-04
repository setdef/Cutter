# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandSettingsTest < CommandTestCase
  UNUSABLE = "Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string"

  def test_titles_the_release_as_the_settings_file_says_and_not_as_the_title_input
    hold("title: Ledger\n")
    run_with

    assert_equal ["Ledger 0.4.0"], github.published.map(&:title)
  end

  def test_takes_a_settings_default_for_a_key_the_file_leaves_out_and_not_the_input
    hold("changelog: CHANGELOG.md\n")
    run_with

    assert_equal ["invoice 0.4.0"], github.published.map(&:title)
  end

  def test_reads_the_packages_from_the_settings_file
    hold("packages:\n  - {prefix: invoice/, changelog: CHANGELOG.md}\n")
    run_with

    assert_equal "v0.4.0 starts with no package's tag prefix: invoice/\n", summary
  end

  def test_stops_a_run_for_a_tag_and_files_nothing_when_cutter_cant_use_the_file
    hold("title: 1\n")

    assert_equal [1, "#{UNUSABLE}\n", "published=false\nrecord=false\n", []],
                 [run_with, summary, outputs, tracker.changes]
  end

  def test_stops_a_run_for_a_branch_it_previews_nothing_on_when_cutter_cant_use_the_file
    hold("title: 1\n")

    assert_equal [1, "::error::#{UNUSABLE}\n"],
                 [run_with("GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "feature/csv"), annotations]
  end

  private

  def hold(text)
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => text)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, files:, jobs: PASSED)
  end
end
