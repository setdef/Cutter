# frozen_string_literal: true

require "test_helper"
require "support/version_test_case"
require "cutter/github/error"

class VersionCommandSettingsTest < VersionTestCase
  PACKAGES = "packages:\n  - {prefix: invoice/, changelog: CHANGELOG.md}\n"

  class Failing < FakeGitHub
    def file(_path, _commit) = raise Cutter::GitHub::Error, "GitHub answered 500 to GET /repos/acme/invoice/contents"
  end

  def test_records_the_changelog_and_packages_of_the_settings_file
    hold(PACKAGES)
    run_with(TRUNK)

    assert_equal ["CHANGELOG.md", "invoice/ CHANGELOG.md"], record.values_at("changelog", "packages")
  end

  def test_leaves_the_inputs_standing_for_a_file_that_holds_only_the_build_cops_settings
    hold("build-cop:\n  days: 5\n")
    run_with(TRUNK.merge("CUTTER_CHANGELOG" => "docs/CHANGELOG.md"))

    assert_equal "docs/CHANGELOG.md", record.fetch("changelog")
  end

  def test_names_a_tag_by_the_packages_of_the_settings_file
    hold(PACKAGES)
    run_with("GITHUB_REF_NAME" => "invoice/v0.4.0")

    assert_equal ["invoice/v0.4.0"], tags
  end

  def test_stops_and_records_nothing_when_cutter_cant_use_the_file
    hold("title: 1\n")
    run_with(TRUNK)

    assert_equal [1, "::error::Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string\n", nil],
                 [status, annotations, record]
  end

  def test_warns_and_records_no_settings_when_github_fails_to_give_the_file
    @github = Failing.new(**InvoiceRepository::HELD)
    run_with(TRUNK)

    assert_equal [0, [], false], [status, tags, record.key?("changelog")]
  end

  private

  def hold(text)
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => text)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, files:)
  end
end
