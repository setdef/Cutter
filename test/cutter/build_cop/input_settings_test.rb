# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/input_settings"

class BuildCopInputSettingsTest < Minitest::Test
  SHOWN = %i[problem branches per_push_workflow days_text days].freeze

  INPUTS = { "CUTTER_BRANCHES" => "trunk release/*", "CUTTER_PER_PUSH_WORKFLOW" => "per-push.yml",
             "CUTTER_DAYS" => "0.5" }.freeze

  def initialize(name)
    super
    @env = INPUTS
  end

  def test_gives_what_the_inputs_say
    assert_equal [nil, "trunk release/*", "per-push.yml", "0.5", 0.5], given
  end

  def test_keeps_the_text_of_the_days_as_given
    assert_equal ["1e2", 100.0], given("CUTTER_DAYS" => "1e2").last(2)
  end

  def test_says_why_a_days_input_cant_be_used
    problem = "the days input is many, and it has to be a number above 0 and at most 400"

    assert_equal [problem, nil], given("CUTTER_DAYS" => "many").values_at(0, 4)
  end

  def test_refuses_days_above_the_most_or_not_above_zero
    ["0", "401", "-1"].each do |days|
      assert_equal "the days input is #{days}, and it has to be a number above 0 and at most 400",
                   given("CUTTER_DAYS" => days).first
    end
  end

  private

  def given(changed = {})
    settings = Cutter::BuildCop::InputSettings.new(@env.merge(changed))
    SHOWN.map { settings.public_send(it) }
  end
end
