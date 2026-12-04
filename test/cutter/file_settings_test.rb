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
    assert_equal [["CHANGELOG.md"], "", "", true], given
  end

  def test_gives_what_the_file_sets
    read("changelog" => "docs/CHANGELOG.md", "title" => "Invoice", "record-command" => "rake version",
         "release-without-tag" => false)

    assert_equal [["docs/CHANGELOG.md"], "Invoice", "rake version", false], given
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

  def test_holds_the_release_settings_when_the_file_gives_any_of_the_five_keys
    keys = { "changelog" => "CHANGELOG.md", "packages" => [], "record-command" => "", "title" => "",
             "release-without-tag" => true }

    answers = keys.map { Cutter::FileSettings.new([it].to_h).release? }

    assert_equal [true] * 5, answers
  end

  def test_holds_none_of_the_release_settings_when_the_file_gives_only_the_build_cops
    answers = [{}, { "build-cop" => {} }].map { Cutter::FileSettings.new(it).release? }

    assert_equal [false, false], answers
  end

  private

  def read(values) = @settings = Cutter::FileSettings.new(values)

  def given
    [@settings.packages.to_a.map(&:changelog), @settings.title, @settings.record_command,
     @settings.release_without_tag?]
  end
end
