# frozen_string_literal: true

require "test_helper"
require "cutter/settings"

class SettingsTest < Minitest::Test
  Contents = Struct.new(:text) do
    def file(_path, _commit) = text
  end
  RUN = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "GITHUB_SHA" => "4f2a9c1#{'0' * 33}" }.freeze

  def self.read(text) = Cutter::Settings.read(RUN, Contents.new(text))

  def self.given(text)
    settings = read(text)
    [settings.packages.to_a.map(&:changelog), settings.record_command, settings.per_push_workflow,
     settings.branches.trunk]
  end

  def test_gives_the_defaults_when_the_commit_has_no_file
    assert_equal [["CHANGELOG.md"], "", "", "trunk"], SettingsTest.given(nil)
  end

  def test_gives_what_the_file_sets
    assert_equal [["docs/CHANGELOG.md"], "rake pages", "fast.yml", "main"],
                 SettingsTest.given("changelog: docs/CHANGELOG.md\nrecord-command: rake pages\n" \
                                    "per-push-workflow: fast.yml\ntrunk: main\n")
  end

  def test_gives_each_package_with_its_prefix_and_changelog
    listed = "packages:\n  - {prefix: invoice/, changelog: a.md}\n  - {prefix: receipt/, changelog: b.md}\n"

    assert_equal([["invoice/", "a.md"], ["receipt/", "b.md"]],
                 SettingsTest.read(listed).packages.to_a.map { [it.prefix, it.changelog] })
  end

  def test_says_why_it_cant_use_a_file
    assert_equal "Cutter can't use .config/cutter.yml at 4f2a9c1: changelog is not a string",
                 SettingsTest.read("changelog: 1\n").problem
  end
end
