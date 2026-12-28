# frozen_string_literal: true

require "json"
require "support/app_key"
require "support/canned_recipes"
require "support/checked_run"
require "support/github_stand_in"
require "support/homebrew_tap"
require "support/invoice_formula"

# One run of exe/homebrew, with a stand-in for GitHub's API and Homebrew, and
# a tap on this computer. `brewed` is what Homebrew was asked, after its
# environment.
HomebrewRun = Data.define(:status, :out, :err, :summary, :brewed, :formula)

class HomebrewRun
  EXE = File.expand_path("../../exe/homebrew", __dir__)
  RELEASES = JSON.generate({ "" => { "tag" => "v1.3.0", "version" => "1.3.0", "commit" => "4f2a9c1" } })
  # The run's token and the App's key, on standard input; the environment
  # holds another token, which Cutter must not read.
  INPUT = "run-token\n#{AppKey::PEM}".freeze

  def self.recipes = InvoiceFormula

  def self.repository = "acme/homebrew-tap"

  def self.trunk = HomebrewTap

  def self.exe = EXE

  def self.run(overrides = {}, input: INPUT)
    GitHubStandIn.open do |stand_in|
      CannedRecipes.answer(stand_in, self)
      yield stand_in if block_given?
      with_tap { |tap| of(tap, { "GITHUB_API_URL" => stand_in.url, **overrides }, input) }
    end
  end

  def self.with_tap(&) = trunk.open(repository, { recipes::PATH => recipes::TEXT }, &)

  def self.of(tap, variables, input)
    variables = { "CUTTER_RELEASES" => RELEASES, "CUTTER_GITHUB_TOKEN" => "from-environment",
                  "CUTTER_APP_ID" => "1234", **tap.variables, **variables }
    ended = ended_of(input, variables)
    new(*ended, tap.asked, tap.file(recipes::PATH))
  end

  def self.ended_of(input, variables) = CheckedRun.of(exe, input, variables)

  def output = out + err + summary

  def ended = [status, summary]
end
