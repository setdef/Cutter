# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandDeprecationTest < CommandTestCase
  DOCS = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/release.md"
  INPUTS = "The changelog, packages, record-command, title, and release-without-tag inputs are deprecated, and a " \
           "later major version of Cutter will remove them. `cutter init` moves them into .config/cutter.yml, " \
           "which the release and version workflows both read: #{DOCS}#the-settings-file".freeze
  RECORD_COMMAND = "record-command is deprecated, and a later major version of Cutter will remove it. " \
                   "version-files in .config/cutter.yml keeps your version files in step before the tag: " \
                   "#{DOCS}#version-files".freeze
  # A caller who gave none of the inputs a value other than its default.
  DEFAULTS = { "CUTTER_TITLE" => "", "CUTTER_RELEASE_WITHOUT_TAG" => "true" }.freeze
  OTHER_BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "feature/csv" }.freeze

  def test_says_nothing_when_every_input_holds_its_default
    run_with(DEFAULTS)

    assert_equal "", whole_annotations
  end

  def test_says_in_a_notice_and_the_summary_that_a_given_input_is_deprecated
    run_with(DEFAULTS.merge("CUTTER_TITLE" => "Invoice"))

    assert_equal ["::notice::#{INPUTS}\n", true], [whole_annotations, whole_summary.start_with?("#{INPUTS}\n")]
  end

  { "CUTTER_CHANGELOG" => "docs/CHANGELOG.md", "CUTTER_RELEASE_WITHOUT_TAG" => "false",
    "CUTTER_PACKAGES" => "invoice/ docs/CHANGELOG.md", "CUTTER_RECORD_COMMAND" => "rake version" }.each do |name, value|
    define_method("test_says_it_when_only_#{name.downcase}_differs_from_its_default") do
      run_with(DEFAULTS.merge(name => value))

      assert_equal "::notice::#{INPUTS}\n", whole_annotations.lines.first
    end
  end

  def test_says_it_once_for_the_run_however_many_inputs_the_caller_gave
    run_with(DEFAULTS.merge("CUTTER_TITLE" => "Invoice", "CUTTER_CHANGELOG" => "docs/CHANGELOG.md"))

    assert_equal 1, whole_annotations.scan("::notice::").size
  end

  def test_says_it_in_a_run_for_a_branch_it_previews
    run_with(DEFAULTS.merge("GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
                            "CUTTER_RELEASE_WITHOUT_TAG" => "false"))

    assert_equal "::notice::#{INPUTS}\n", whole_annotations
  end

  def test_says_it_in_a_run_for_a_branch_it_previews_nothing_on
    run_with(DEFAULTS.merge(OTHER_BRANCH, "CUTTER_TITLE" => "Invoice"))

    assert_equal ["::notice::#{INPUTS}\n"], whole_annotations.lines.first(1)
  end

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

  def test_leaves_the_run_unchanged_by_the_notice
    status = run_with(DEFAULTS.merge("CUTTER_TITLE" => "Invoice"))

    assert_equal [0, ["Invoice 0.4.0"]], [status, github.published.map(&:title)]
  end

  def test_says_nothing_when_cutter_cant_use_the_settings
    hold("title: 1\n")
    run_with(DEFAULTS.merge("CUTTER_TITLE" => "Invoice"))

    assert_equal "::error::Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string\n",
                 whole_annotations
  end
end
