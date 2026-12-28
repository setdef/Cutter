# frozen_string_literal: true

require "test_helper"
require "cutter/project"
require "cutter/settings"
require "cutter/tagged_lines"
require "cutter/version"
require "support/fake_lines"

class SettingsBackportsTest < Minitest::Test
  RUN = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
          "GITHUB_SHA" => "4f2a9c1#{'0' * 33}" }.freeze
  TAGS = { "v1.0.0" => "1" * 40, "v1.1.0" => "2" * 40, "v1.2.0" => "3" * 40 }.freeze
  POLICY = "backports:\n  fixed: []\n  security:\n    - newest-minors: 1\n"

  def initialize(name)
    super
    @project = Cutter::Project.new("CHANGELOG.md")
    @github = nil
  end

  def test_follows_the_default_policy_without_a_file
    assert_equal [["release/1.1", %i[fixed security]]], read(nil)
  end

  def test_takes_the_policy_from_the_file
    assert_equal [["release/1.1", [:security]]], read("trunk: trunk\n#{POLICY}")
  end

  def test_follows_the_default_policy_for_a_file_with_no_policy
    assert_equal [["release/1.1", %i[fixed security]]], read("trunk: trunk\n")
  end

  private

  def read(text)
    @github = FakeLines.new(settings: text, tags: TAGS)
    settings = Cutter::Settings.read(RUN, @github)
    named(settings.backports)
  end

  def named(policy)
    lines = Cutter::TaggedLines.new(@github, @project, Cutter::Version.parse("1.2.0"))
    policy.living(lines, Time.now).map { |line, kinds| [line.branch, kinds] }
  end
end
