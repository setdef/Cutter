# frozen_string_literal: true

require "cutter/issues"
require "cutter/issues/tally"
require "cutter/project"
require "cutter/stable_branch"
require "cutter/stable_report"
require "cutter/step"
require "cutter/tagged"
require "support/fake_github"
require "support/step_environment"

module StableRepository
  # acme/invoice once 1.0.0 is out, with v1.1.0 tagged on the commit the run
  # built.
  RELEASED = "1a0b0c0#{'0' * 33}".freeze
  TAGGED = StepEnvironment::SHA
  HELD = { tags: { "v1.0.0" => RELEASED, "v1.1.0" => TAGGED }, releases: %w[v1.0.0 v1.1.0] }.freeze

  def self.stable(github, name = "v1.1.0", project = Cutter::Project.new("CHANGELOG.md"))
    Cutter::StableBranch.new(github, Cutter::Tagged.new(project.tag(name), TAGGED), project)
  end

  def self.report(env, out)
    # Tells of a move on `out`, and in the summary that `env` gives, and files
    # no issue.
    Cutter::StableReport.new(Cutter::Step.new(env, out), Cutter::Issues::Tally.new(Cutter::Issues::NOBODY),
                             "stable")
  end
end
