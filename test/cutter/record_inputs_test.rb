# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"
require "cutter/credentials"
require "cutter/record_inputs"

class RecordInputsTest < Minitest::Test
  def initialize(name)
    super
    @env = { "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/tags/v0.4.0",
             "CUTTER_RECORD_COMMAND" => "", "GITHUB_SERVER_URL" => "https://github.com",
             "GITHUB_REPOSITORY" => "acme/invoice" }
  end

  def test_names_the_callers_workflow_by_its_file
    assert_equal "ci.yml", inputs.workflow
  end

  def test_runs_the_record_command_with_bash_as_a_step_of_github_actions_does
    # bash's -e stops at the failing line, and pipefail fails a pipe when
    # any command in it fails.
    @env["CUTTER_RECORD_COMMAND"] = "false | true; exit 0"

    assert_equal "the record-command exited with 1", inputs.command.problem(Dir.pwd, {})
  end

  def test_checks_out_each_branch_in_the_folder_it_is_given
    Dir.mktmpdir do |folder|
      checkout = inputs.checkouts(folder, Cutter::Credentials.new("t", "https://github.com")).call("release/1.0")

      assert_equal [folder, "release/1.0"], [checkout.folder, checkout.branch]
    end
  end

  private

  def inputs = Cutter::RecordInputs.new(@env, StringIO.new, Time.now)
end
