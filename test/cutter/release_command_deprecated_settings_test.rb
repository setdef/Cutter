# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/deprecation_words"

class ReleaseCommandDeprecatedSettingsTest < CommandTestCase
  INPUTS = DeprecationWords::INPUTS
  RECORD_COMMAND = DeprecationWords::RECORD_COMMAND
  DEFAULTS = DeprecationWords::DEFAULTS

  def test_says_in_a_second_notice_that_a_record_command_from_an_input_is_deprecated
    run_with(DEFAULTS.merge("CUTTER_RECORD_COMMAND" => "rake version"))

    assert_equal "::notice::#{INPUTS}\n::notice::#{RECORD_COMMAND}\n", whole_annotations
  end

  def test_says_only_that_a_record_command_from_the_settings_file_is_deprecated
    hold("record-command: rake version\n")
    run_with(DEFAULTS)

    assert_equal ["::notice::#{RECORD_COMMAND}\n", true], [whole_annotations, whole_summary.start_with?(RECORD_COMMAND)]
  end

  def test_says_nothing_of_inputs_when_the_settings_file_holds_the_settings
    hold("title: Ledger\n")
    run_with("CUTTER_TITLE" => "Invoice", "CUTTER_RELEASE_WITHOUT_TAG" => "false")

    assert_equal "", whole_annotations
  end

  def test_says_nothing_of_a_file_that_leaves_record_command_empty
    hold("record-command: \"\"\n")
    run_with(DEFAULTS)

    assert_equal "", whole_annotations
  end

  def test_says_nothing_when_cutter_cant_use_the_settings
    hold("title: 1\n")
    run_with(DEFAULTS.merge("CUTTER_TITLE" => "Invoice"))

    assert_equal "::error::Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string\n",
                 whole_annotations
  end
end
