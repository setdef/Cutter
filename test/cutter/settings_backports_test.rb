# frozen_string_literal: true

require "test_helper"
require "cutter/project"
require "cutter/settings"
require "cutter/tagged_lines"
require "cutter/version"
require "support/fake_lines"

class SettingsBackportsTest < Minitest::Test
  RUN = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
          "GITHUB_SHA" => "4f2a9c1#{'0' * 33}", "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "",
          "CUTTER_TITLE" => "Invoice", "CUTTER_RECORD_COMMAND" => "", "CUTTER_RELEASE_WITHOUT_TAG" => "true" }.freeze
  TAGS = { "v1.0.0" => "1" * 40, "v1.1.0" => "2" * 40, "v1.2.0" => "3" * 40 }.freeze
  POLICY = "backports:\n  fixed: []\n  security:\n    - newest-minors: 1\n"

  def initialize(name)
    super
    @project = Cutter::Project.new("CHANGELOG.md")
    @github = nil
  end

  def test_follows_the_default_policy_without_a_file
    assert_equal [Cutter::InputSettings, [["release/1.1", %i[fixed security]]]], read(nil)
  end

  def test_takes_the_policy_from_the_file_beside_the_release_settings
    assert_equal [Cutter::FileSettings, [["release/1.1", [:security]]]], read("title: Invoice\n#{POLICY}")
  end

  def test_takes_the_policy_from_a_file_that_leaves_the_release_settings_to_the_inputs
    assert_equal [Cutter::InputSettings, [["release/1.1", [:security]]]], read(POLICY)
  end

  def test_follows_the_default_policy_for_a_file_with_no_policy
    assert_equal [Cutter::FileSettings, [["release/1.1", %i[fixed security]]]], read("title: Invoice\n")
  end

  private

  def read(text)
    @github = FakeLines.new(settings: text, tags: TAGS)
    settings = Cutter::Settings.read(RUN, @github)
    [settings.class, named(settings.backports)]
  end

  def named(policy)
    lines = Cutter::TaggedLines.new(@github, @project, Cutter::Version.parse("1.2.0"))
    policy.living(lines, Time.now).map { |line, kinds| [line.branch, kinds] }
  end
end
