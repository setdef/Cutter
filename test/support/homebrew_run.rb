# frozen_string_literal: true

require "json"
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
  KEY = "-----BEGIN OPENSSH PRIVATE KEY-----\nprivate-half\n-----END OPENSSH PRIVATE KEY-----"
  # The run's token and the deploy key, on standard input; the environment
  # holds another token, which Cutter must not read.
  INPUT = "run-token\n#{KEY}".freeze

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
    assets = recipes::FILES.map { { "name" => it, "url" => "", "digest" => "sha256:#{'e' * 64}" } }
    { "/invoice/releases/tags/v1.3.0" => { "assets" => assets },
      "/#{File.basename(repository)}" => { "default_branch" => "trunk" },
      "/invoice/releases?per_page=100" => [{ "tag_name" => "v1.3.0", "published_at" => "now" }],
      "/invoice" => { "full_name" => "a/b" } }.each { |path, said| stand_in.on("GET /repos/acme#{path}", said) }
    stand_in.on("GET /meta", { "ssh_keys" => ["ssh-ed25519 AAAA"] })
  end

  def self.of(tap, variables, input)
    variables = { "CUTTER_RELEASES" => RELEASES, "CUTTER_GITHUB_TOKEN" => "from-environment", **tap.variables,
                  **variables }
    ended = SummarizedRun.of(exe, input, variables)
    new(*ended, tap.asked, tap.file(recipes::PATH))
  end

  def output = out + err + summary

  def ended = [status, summary]
end
