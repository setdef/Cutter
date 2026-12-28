# frozen_string_literal: true

require "stringio"
require "cutter/job"
require "cutter/proven_command"
require "cutter/proving_run"
require "cutter/seen_run"
require "support/fake_proving"
require "support/step_environment"

module ProvenRuns
  URL = "https://github.com/acme/invoice/actions/runs"
  PARENT = "3e1d2c4#{'0' * 33}".freeze

  def self.seen(id, status: "completed", event: "push") = Cutter::SeenRun.new(id:, event:, status:, url: "#{URL}/#{id}")

  def self.green = [Cutter::Job.new(1, "test", "success")]

  def self.listing(runs) = runs.map { |id, differences = {}| seen(id, **differences) }

  def self.told(github, timer, variables = {})
    StepEnvironment.open(variables) do |env|
      out = StringIO.new
      Cutter::ProvenCommand.new(env, out, timer).run(github)
      [File.read(env.fetch("GITHUB_OUTPUT")), File.read(env.fetch("GITHUB_STEP_SUMMARY")), out.string]
    end
  end

  def self.found_with(timer, conclusions)
    jobs = conclusions.map.with_index(2) { |(name, conclusion), id| Cutter::Job.new(id, name, conclusion) }
    found(timer, [[[5]]], 5 => [*jobs, *green])
  end

  def self.found(timer, listings, jobs = {})
    # GitHub lists `listings` one after the other.
    github = FakeProving.new(listings: listings.map { listing(it) }, jobs:)
    Cutter::ProvingRun.new(github, "ci.yml", PARENT).found(timer)
  end
end
