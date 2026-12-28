# frozen_string_literal: true

require "stringio"
require "cutter/homebrew/audit"
require "cutter/homebrew/channel"
require "cutter/homebrew/taps"
require "cutter/recipes/checking"
require "support/canned_recipes"
require "support/fake_brew"
require "support/homebrew_run"
require "support/step_environment"

# A run, in the tests' process, of the job that has Homebrew check the formulas
# and holds no key: its exit status, and what it hands over.
HomebrewCheckRun = Data.define(:status, :found)

class HomebrewCheckRun
  def self.of(tag)
    GitHubStandIn.open do |stand_in|
      CannedRecipes.answer(stand_in, HomebrewRun)
      HomebrewRun.with_tap { |tap| checked(tap, { "GITHUB_API_URL" => stand_in.url, **released(tag) }) }
    end
  end

  def self.released(tag) = { "CUTTER_RELEASES" => tag ? JSON.generate({ "" => { "tag" => tag } }) : "[]" }

  def self.checked(tap, variables)
    StepEnvironment.open({ **tap.variables, **variables }) do |env|
      status = checking(env).status("", "homebrew-tap", opening(env.fetch("CUTTER_TAPS")))
      new(status, JSON.parse(File.read(env.fetch("GITHUB_OUTPUT")).delete_prefix("checked=")))
    end
  end

  def self.checking(env)
    Cutter::Recipes::Checking.new(Cutter::Homebrew::CHANNEL, env, "run-token\n", [StringIO.new, StringIO.new])
  end

  def self.opening(folder)
    audits = ->(tap) { Cutter::Homebrew::Audit.new(FakeBrew.new(folder) { [] }, tap) }
    ->(repositories, &check) { check.call(Cutter::Homebrew::Taps.new(repositories, audits, folder)) }
  end

  def told
    faults, stopped = found.values_at("faults", "stopped")
    # The faults by the digest of each formula, whose value says nothing here.
    [status, faults.values, stopped]
  end
end
