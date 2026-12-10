# frozen_string_literal: true

require "test_helper"
require "support/declared_test_case"
require "support/record_step_test_case"

class RecordStepDeclaredTest < RecordStepTestCase
  VARIABLES = RecordStepTestCase::VARIABLES.merge("GITHUB_REF_NAME" => "v4.1.0-2").freeze
  RELEASED = InvoiceRepository::RELEASED
  SHA = StepEnvironment::SHA

  def initialize(name)
    super
    files = { ["CHANGELOG.md", RELEASED] => DeclaredTestCase::CHANGELOG, ["CHANGELOG.md", SHA] => DeclaredTestCase::LATER,
              ["CHANGELOG.md", "trunk"] => DeclaredTestCase::LATER,
              [".config/cutter.yml", SHA] => DeclaredTestCase::SETTINGS,
              ["runtime/sources.yml", SHA] => "ruby:\n  version: 4.1.0\n" }
    @github = FakeGitHub.new(**InvoiceRepository::HELD, tags: { "v4.1.0-1" => RELEASED, "v4.1.0-2" => SHA },
                                                        releases: %w[v4.1.0-1 v4.1.0-2], files:)
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => DeclaredTestCase::LATER })
  end

  def test_records_the_build_by_its_tag_and_its_version_with_the_build_number
    record

    assert_equal [["chore: record v4.1.0-2 in the changelog"], "## [Unreleased]\n\n## [4.1.0-2] - 2026-11-27\n"],
                 [pushed.map(&:message), pushed_file("CHANGELOG.md")[/\A(?:.*\n){3}/]]
  end
end
