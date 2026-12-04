# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"

class FileSettingsTest < Minitest::Test
  PACKAGES = [{ "prefix" => "invoice/", "changelog" => "gems/invoice/CHANGELOG.md" },
              { "prefix" => "receipt/", "changelog" => "gems/receipt/CHANGELOG.md" }].freeze

  def initialize(name)
    super
    @settings = Cutter::FileSettings.new({})
  end

  def test_gives_each_settings_documented_default_for_a_key_the_file_leaves_out
    assert_equal [nil, ["CHANGELOG.md"], "", "", true], given
  end

  def test_gives_what_the_file_sets
    read("changelog" => "docs/CHANGELOG.md", "title" => "Invoice", "record-command" => "rake version",
         "release-without-tag" => false)

    assert_equal [nil, ["docs/CHANGELOG.md"], "Invoice", "rake version", false], given
  end

  def test_gives_each_package_with_its_prefix_and_changelog
    read("packages" => PACKAGES)
    parts = %i[prefix changelog].map { |part| @settings.packages.to_a.map(&part) }

    assert_equal [%w[invoice/ receipt/], %w[gems/invoice/CHANGELOG.md gems/receipt/CHANGELOG.md]], parts
  end

  def test_records_the_changelog_and_the_packages_as_the_packages_input_would_give_them
    read("packages" => PACKAGES)

    assert_equal({ changelog: "CHANGELOG.md",
                   packages: "invoice/ gems/invoice/CHANGELOG.md\nreceipt/ gems/receipt/CHANGELOG.md" },
                 @settings.recorded)
  end

  private

  def read(values) = @settings = Cutter::FileSettings.new(values)

  def given
    [@settings.problem, @settings.packages.to_a.map(&:changelog), @settings.title, @settings.record_command,
     @settings.release_without_tag?]
  end
end
