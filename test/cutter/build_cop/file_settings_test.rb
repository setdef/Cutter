# frozen_string_literal: true

require "test_helper"
require "cutter/file_settings"

class BuildCopFileSettingsTest < Minitest::Test
  SHOWN = %i[branches per_push_workflow days_text days].freeze

  def initialize(name)
    super
    @values = { "build-cop" => {} }
  end

  def test_gives_the_documented_default_of_each_input_for_a_key_the_file_leaves_out
    assert_equal ["trunk release/*", "", "3", 3], given
  end

  def test_gives_what_the_file_sets
    build_cop = { "branches" => ["trunk", "release/[0-9].*"], "per-push-workflow" => "per-push.yml", "days" => 0.5 }

    @values = { "build-cop" => build_cop }

    assert_equal ["trunk release/[0-9].*", "per-push.yml", "0.5", 0.5], given
  end

  def test_takes_a_default_for_the_keys_of_the_build_cop_the_file_leaves_out
    @values = { "build-cop" => { "branches" => ["release/*"] } }

    assert_equal ["release/*", "", "3", 3], given
  end

  def test_gives_a_file_cutter_cant_use_as_it_is
    unusable = Cutter::UnusableSettings.new("Cutter can't use .config/cutter.yml at 4f2a9c1: it is not YAML")

    assert_same unusable, Cutter::BuildCop::FileSettings.of(unusable)
  end

  def test_gives_nothing_for_no_file_and_for_a_file_with_no_build_cop_mapping
    answers = [nil, Cutter::FileSettings.new({})].map { Cutter::BuildCop::FileSettings.of(it) }

    assert_equal [nil, nil], answers
  end

  def test_gives_the_build_cop_mapping_of_a_file
    @values = { "build-cop" => { "days" => 5 } }

    assert_equal "5", Cutter::BuildCop::FileSettings.of(Cutter::FileSettings.new(@values)).days_text
  end

  private

  def given
    settings = Cutter::FileSettings.new(@values).build_cop
    SHOWN.map { settings.public_send(it) }
  end
end
