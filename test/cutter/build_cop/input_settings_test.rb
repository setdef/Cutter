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

  def test_reads_inputs_it_can_use_as_they_are
    settings = Cutter::BuildCop::InputSettings.read(@env, Cutter::BranchNames.new)

    assert_equal ["trunk release/*", "0.5"], [settings.branches, settings.days_text]
  end

  def test_reads_inputs_it_cant_use_as_settings_that_answer_only_why
    unusable = Cutter::BuildCop::InputSettings.read(@env.merge("CUTTER_DAYS" => "many"), Cutter::BranchNames.new)

    problem = "the days input is many, and it has to be a number above 0 and at most 400"

    assert_equal [Cutter::UnusableSettings, problem], [unusable.class, unusable.problem]
  end

  def test_guards_the_named_branch_and_the_release_lines_when_the_input_is_empty
    names = Cutter::BranchNames.new(trunk: "main")
    guarded = ["", "  ", "trunk"].map do |input|
      Cutter::BuildCop::InputSettings.read(@env.merge("CUTTER_BRANCHES" => input), names).branches
    end

    assert_equal ["main release/*", "main release/*", "trunk"], guarded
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
