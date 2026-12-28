# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandMissingTrunkTest < BuildCopSettingsTestCase
  MISSING = "GitHub has no branch main, which Cutter takes for your mainline branch, so the build cop reverts " \
            "nothing: give that branch's name as trunk in .config/cutter.yml"

  def test_files_the_setup_issue_and_reads_no_run
    with_file("trunk: main\n")

    assert_equal [0, [TITLE], []], [command(ISSUES), filed.map(&:title), listed]
    assert_includes body, MISSING
    refute_includes body, "trunk: main"
  end

  def test_guards_the_named_branch_once_it_is_there
    @github = SettingsCI.new(**held, runs: { "main" => [] }, names: ["main"], settings: "trunk: main\n")
    command

    assert_includes summary, "**main**: no CI run on main passed or failed"
  end
end
