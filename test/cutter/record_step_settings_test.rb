# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepSettingsTest < RecordStepTestCase
  def test_runs_the_record_command_the_settings_file_gives
    hold("record-command: rake version\n")
    record

    assert_equal ["rake version"], command.texts
  end

  def test_records_nothing_and_warns_when_cutter_cant_use_the_file
    hold("title: 1\n")

    assert_equal [0, [], "::warning::Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string\n"],
                 [record, pushed, out.string]
  end

  private

  def hold(text)
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", StepEnvironment::SHA] => text)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, files:)
  end
end
