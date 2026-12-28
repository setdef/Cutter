# frozen_string_literal: true

require "json"
require "support/app_key"
require "support/canned_app"
require "support/github_stand_in"
require "support/homebrew_tap"
require "support/invoice_formula"
require "support/summarized_run"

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
  CHECK = File.expand_path("../../exe/homebrew-check", __dir__)

  def self.recipes = InvoiceFormula

  def self.repository = "acme/homebrew-tap"

  def self.trunk = HomebrewTap

  def self.exe = EXE

  def self.run(overrides = {}, input: INPUT)
    GitHubStandIn.open do |stand_in|
      answer(stand_in)
      yield stand_in if block_given?
      with_tap { |tap| of(tap, { "GITHUB_API_URL" => stand_in.url, **overrides }, input) }
    end
  end

  def self.with_tap(&) = trunk.open(repository, { recipes::PATH => recipes::TEXT }, &)

  def self.answer(stand_in)
    known.each { |path, said| stand_in.on("GET /repos/acme#{path}", said) }
    stand_in.on("GET /repos/#{repository}/installation", { "id" => 42 })
    stand_in.on(CannedApp::TOKENS, { "token" => CannedApp::TOKEN }, 201)
  end

  def self.known
    # What GitHub has of the project, its release, and the tap.
    assets = recipes::FILES.map { { "name" => it, "url" => "", "digest" => "sha256:#{'e' * 64}" } }
    { "/invoice/releases/tags/v1.3.0" => { "assets" => assets },
      "/#{File.basename(repository)}" => { "default_branch" => "trunk" },
      "/invoice/releases?per_page=100" => [{ "tag_name" => "v1.3.0", "published_at" => "now" }],
      "/invoice" => { "full_name" => "a/b" } }
  end

  def self.of(tap, variables, input)
    variables = { "CUTTER_RELEASES" => RELEASES, "CUTTER_GITHUB_TOKEN" => "from-environment",
                  "CUTTER_APP_ID" => "1234", **tap.variables, **variables }
    ended = ended_of(input, variables)
    new(*ended, tap.asked, tap.file(recipes::PATH))
  end

  def self.ended_of(input, variables)
    # As the workflow does: a job with no key has Homebrew check the formulas,
    # and hands what it found to the job that pushes.
    given = variables.except("CUTTER_APP_ID", "CUTTER_CHECKED")
    *checked, outputs = SummarizedRun.with_outputs(CHECK, "run-token\n", given)
    pushed = SummarizedRun.of(exe, input, { "CUTTER_CHECKED" => outputs[/^checked=(.*)$/, 1].to_s, **variables,
                                            "CUTTER_ARTIFACT" => "" })
    [[checked.first, pushed.first].max, *checked.drop(1).zip(pushed.drop(1)).map(&:join)]
  end

  def output = out + err + summary

  def ended
    # A test that fails for a script that did shows why.
    [status, status.zero? ? summary : err]
  end
end
