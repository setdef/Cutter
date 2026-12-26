# frozen_string_literal: true

require "test_helper"
require "cutter/settings"
require "cutter/version"

class SettingsTagsWithoutVTest < Minitest::Test
  # A run whose inputs are left at their defaults.
  RUN = Cutter::InputSettings::DEFAULTS.merge("GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
                                              "GITHUB_SHA" => "4f2a9c1#{'0' * 33}").freeze
  # The settings file at the run's commit, which a test gives.
  Contents = Data.define(:text) do
    def file(_path, _commit) = text
  end
  PACKAGES = "packages:\n  - {prefix: invoice/, changelog: gems/invoice/CHANGELOG.md}\n"

  def initialize(name)
    super
    # The version each test makes a tag of.
    @version = Cutter::Version.parse("0.4.0")
  end

  def test_makes_a_projects_tags_without_the_v
    assert_equal "0.4.0", made("tags-without-v: true\ntitle: Invoice\n")
  end

  def test_takes_the_setting_from_a_file_that_leaves_the_release_settings_to_the_inputs
    assert_equal "0.4.0", made("tags-without-v: true\n")
  end

  def test_makes_each_packages_tags_without_the_v
    assert_equal "invoice/0.4.0", made("tags-without-v: true\n#{PACKAGES}")
  end

  def test_makes_the_packages_of_the_inputs_tags_without_the_v
    assert_equal "invoice/0.4.0", made("tags-without-v: true\n", "invoice/ gems/invoice/CHANGELOG.md")
  end

  def test_reads_a_tag_without_the_v_and_none_with_it
    project = Cutter::Settings.read(RUN, Contents.new("tags-without-v: true\n")).packages.to_a.fetch(0)

    assert_equal(["0.4.0", nil], %w[0.4.0 v0.4.0].map { project.tag(it).version&.to_s })
  end

  def test_makes_tags_with_the_v_when_the_setting_is_false_or_left_out
    assert_equal(%w[v0.4.0 v0.4.0], ["tags-without-v: false\n", "title: Invoice\n"].map { made(it) })
  end

  private

  def made(text, packages = "")
    settings = Cutter::Settings.read(RUN.merge("CUTTER_PACKAGES" => packages), Contents.new(text))
    settings.packages.to_a.fetch(0).tag_of(@version).to_s
  end
end
