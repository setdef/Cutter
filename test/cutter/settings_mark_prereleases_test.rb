# frozen_string_literal: true

require "test_helper"
require "cutter/settings"

class SettingsMarkPrereleasesTest < Minitest::Test
  # A run whose inputs are left at their defaults.
  RUN = Cutter::InputSettings::DEFAULTS.merge("GITHUB_SHA" => "4f2a9c1#{'0' * 33}").freeze
  # The settings file at the run's commit, which a test gives.
  Contents = Data.define(:text) do
    def file(_path, _commit) = text
  end

  def test_marks_prereleases_when_there_is_no_settings_file
    assert marks?(nil)
  end

  def test_marks_prereleases_when_the_file_says_nothing_of_it
    assert marks?("title: Invoice\n")
  end

  def test_marks_prereleases_when_the_setting_is_true
    assert marks?("mark-prereleases: true\ntitle: Invoice\n")
  end

  def test_leaves_prereleases_unmarked_when_the_setting_is_false
    refute marks?("mark-prereleases: false\ntitle: Invoice\n")
  end

  def test_takes_the_setting_from_a_file_that_leaves_the_release_settings_to_the_inputs
    refute marks?("mark-prereleases: false\n")
  end

  private

  def marks?(text) = Cutter::Settings.read(RUN, Contents.new(text)).mark_prereleases?
end
