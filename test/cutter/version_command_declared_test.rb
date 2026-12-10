# frozen_string_literal: true

require "test_helper"
require "support/declared_test_case"
require "support/version_test_case"

class VersionCommandDeclaredTest < VersionTestCase
  def initialize(name)
    super
    files = { ["CHANGELOG.md", InvoiceRepository::RELEASED] => DeclaredTestCase::CHANGELOG,
              ["CHANGELOG.md", SHA] => DeclaredTestCase::LATER,
              [".config/cutter.yml", SHA] => DeclaredTestCase::SETTINGS,
              ["runtime/sources.yml", SHA] => "ruby:\n  version: 4.1.0\n" }
    @github = FakeGitHub.new(**InvoiceRepository::HELD, tags: { "v4.1.0-1" => InvoiceRepository::RELEASED },
                                                        releases: ["v4.1.0-1"], files:)
  end

  def test_names_the_version_the_line_states_and_the_tag_of_its_next_build
    run_with(TRUNK)

    assert_equal ["version=4.1.0\n", "tag=v4.1.0-2\n", %({"":"4.1.0"})],
                 [outputs[/^version=.*\n/], outputs[/^tag=.*\n/], outputs[/^versions=(.*)$/, 1]]
    assert_includes summary, "Build 4f2a9c1 with the version 4.1.0: it would release as v4.1.0-2.\n"
  end

  def test_names_the_version_a_pushed_tags_tree_states
    run_with("GITHUB_REF_NAME" => "v4.1.0-2")

    assert_equal ["version=4.1.0\n", ["v4.1.0-2"]], [outputs[/^version=.*\n/], tags]
  end
end
