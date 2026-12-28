# frozen_string_literal: true

require "test_helper"
require "cutter/recipes_account/gate"
require "support/guard_test_case"

class RecipesGateTest < GuardTestCase
  Job = Data.define(:environment, :place)
  Console = Data.define(:err)
  Project = Data.define(:console, :packages)
  OPEN = "the job in ci.yml names no environment, and then a workflow on any branch could publish; give it " \
         "environment: npm, and run this again"

  def test_refuses_a_job_that_names_no_environment
    assert_equal OPEN, assert_raises(Cutter::CommandLine::Refusal) { gate("") }.message
  end

  def test_stops_without_a_login_of_gh
    hub.fail("auth status --hostname github.com", "You are not logged into any accounts on github.com")

    assert_match(/\Agh has no login for github\.com/, assert_raises(Cutter::CommandLine::Refusal) { gate.open }.message)
  end

  private

  def gate(environment = "npm")
    project = Project.new(Console.new(StringIO.new), [])
    Cutter::RecipesAccount::Gate.new(project, Job.new(environment, "ci.yml"), "npm", program: hub.program)
  end
end
