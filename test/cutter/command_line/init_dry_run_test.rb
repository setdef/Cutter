# frozen_string_literal: true

require "json"
require "test_helper"
require "support/init_workflows_test_case"

class InitDryRunTest < InitWorkflowsTestCase
  SHOWN = "Would write .config/cutter.yml:\n\n  #{SCHEMA}  {}\n".freeze
  AGAIN = "\nNext, run cutter init without --dry-run to write .config/cutter.yml.\n"

  def test_shows_the_file_it_would_write_and_writes_nothing
    assert_equal [0, "#{SHOWN}#{JOBS.sub(/\nNext.*\n/, '')}#{AGAIN}", "", nil], init("--dry-run")
  end

  def test_takes_n_for_dry_run
    assert_nil init("-n").last
  end

  def test_says_the_file_would_hold_the_inputs_to_delete
    workflow("build-cop.yml", BUILD_COP)

    assert_includes init("-n")[1], "Delete these inputs from your workflows, which .config/cutter.yml would hold:\n"
  end

  def test_says_in_json_that_it_wrote_nothing
    out, written = init("-n", "--json").values_at(1, 3)

    assert_equal [false, nil], [JSON.parse(out)["written"], written]
  end

  def test_refuses_as_it_would_write_when_the_file_exists
    add(SETTINGS => "title: Invoice\n")

    assert_equal 1, init("-n").first
  end

  def test_points_at_dry_run_to_see_the_file_on_standard_output
    assert_equal "cutter: init writes a file, not standard output; pass --dry-run to see what it would write\n",
                 init("--config", "-")[2]
  end
end
