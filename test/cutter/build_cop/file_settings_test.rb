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

  def test_gives_nothing_for_a_file_with_no_build_cop_mapping
    assert_nil Cutter::FileSettings.new({}).build_cop
  end

  def test_guards_the_branch_the_file_names_where_it_lists_none
    @values = { "trunk" => "main", "build-cop" => { "days" => 5 } }

    assert_equal "main release/*", given.first
  end

  def test_guards_the_branches_the_file_lists_whatever_it_names_trunk
    @values = { "trunk" => "main", "build-cop" => { "branches" => ["trunk"] } }

    assert_equal "trunk", given.first
  end

  def test_gives_the_build_cop_mapping_of_a_file
    @values = { "build-cop" => { "days" => 5 } }

    assert_equal "5", Cutter::FileSettings.new(@values).build_cop.days_text
  end

  private

  def given
    settings = Cutter::FileSettings.new(@values).build_cop
    SHOWN.map { settings.public_send(it) }
  end
end
