# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

# A record step for a version that trunk's changelog has a heading for.
class RecordStepRecordedTest < RecordStepTestCase
  def initialize(name)
    super
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => InvoiceChangelog::RECORDED })
  end

  def test_succeeds_and_pushes_nothing
    assert_equal [0, []], [record, pushed]
  end

  def test_runs_no_record_command
    record

    assert_empty command.runs
  end

  def test_starts_no_workflow
    record

    assert_empty started
  end

  def test_says_on_standard_error_that_trunk_records_the_version
    record

    assert_equal "Cutter: CHANGELOG.md at c0ffee0 on trunk has a ## [0.4.0] heading, so trunk already records " \
                 "v0.4.0\n", log.string
  end

  def test_says_in_the_summary_that_it_made_no_commit
    record

    assert_equal "Trunk already records v0.4.0, so Cutter made no commit and started no workflow.\n", summary
  end

  def test_takes_a_heading_without_a_date_for_the_record
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => "## [Unreleased]\n\n## [0.4.0]\n" })

    assert_equal [0, []], [record, pushed]
  end

  def test_takes_the_heading_for_the_record_in_a_changelog_with_no_unreleased_heading
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => "# Changelog\n\n## [0.4.0] - 2026-11-27\n" })

    assert_equal [0, []], [record, pushed]
  end

  def test_records_a_version_that_only_another_version_has_a_heading_for
    @checkout = FakeCheckout.new({ "CHANGELOG.md" => "#{InvoiceChangelog::TAGGED}\n## [0.4.1] - 2026-11-27\n" })

    assert_equal [0, 1], [record, pushed.size]
  end
end
