# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepRaceTest < RecordStepTestCase
  def test_records_on_trunk_as_it_stands_after_a_lost_race
    lose(1)

    assert_equal [0, "0"], [record, pushed_file("rival.txt")]
  end

  def test_writes_the_changelog_again_on_the_new_tip
    lose(1)
    record

    assert_equal [2, 1], [checkout.fetches, pushed_file("CHANGELOG.md").scan("## [0.4.0]").size]
  end

  def test_runs_the_record_command_again_on_the_new_tip
    lose(2)
    record

    assert_equal 3, command.runs.size
  end

  def test_warns_and_succeeds_after_three_lost_races
    lose(3)

    assert_equal [0, [], "::warning::trunk moved under every try to record v0.4.0; a later run of the release job " \
                         "records it\n"], [record, pushed, out.string]
  end

  def test_starts_no_workflow_after_three_lost_races
    lose(3)
    record

    assert_empty started
  end

  private

  def lose(races) = @checkout = FakeCheckout.new(TRUNK, answers: [FakeCheckout::LOST] * races)
end
