# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandMissingTrunkTest < BuildCopSettingsTestCase
  MISSING = "GitHub has no branch main, which Cutter takes for your mainline branch, so the build cop reverts " \
            "nothing: give that branch's name as trunk in .config/cutter.yml"
  DEFAULT = { "CUTTER_BRANCHES" => "" }.freeze

  def test_files_the_setup_issue_and_reads_no_run
    with_file("trunk: main\n")

    assert_equal [0, [TITLE], []], [command(ISSUES.merge(DEFAULT)), filed.map(&:title), listed]
    assert_includes body, MISSING
    refute_includes body, "trunk: main"
  end

  def test_says_so_for_a_build_cop_mapping_that_lists_no_branches
    with_file("trunk: main\nbuild-cop: {days: 1}\n")

    assert_equal [1, "::error::#{MISSING}\n"], [command, out.string]
  end

  def test_guards_the_branches_a_project_lists_without_looking_for_them
    with_file("trunk: main\nbuild-cop: {branches: [trunk]}\n")
    command

    refute_empty listed
  end

  def test_guards_the_named_branch_once_it_is_there
    @github = SettingsCI.new(**held, runs: { "main" => [] }, names: ["main"], settings: "trunk: main\n")
    command(DEFAULT)

    assert_includes summary, "**main**: no CI run on main passed or failed"
  end
end
