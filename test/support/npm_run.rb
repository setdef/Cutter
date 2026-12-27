# frozen_string_literal: true

require "json"
require "support/artifact_folder"
require "support/github_stand_in"
require "support/npm_script"
require "support/npm_tarball"
require "support/summarized_run"

# One run of exe/npm, with a stand-in for GitHub and npm's registry, and one
# for the npm program.
NpmRun = Data.define(:status, :out, :err, :summary, :asked)

class NpmRun
  EXE = File.expand_path("../../exe/npm", __dir__)
  RELEASES = JSON.generate({ "" => { "tag" => "v0.4.0", "version" => "0.4.0", "commit" => "4f2a9c1" } })
  FILES = { "packages/invoice.tgz" => NpmTarball.of({ name: "invoice", version: "0.4.0", repository: "acme/invoice" }),
            "bin/keep" => "" }.freeze
  # The run's token and the token that asks for the ID token, on standard
  # input; the environment holds others, which Cutter must not read.
  INPUT = "run-token\nrequest-token"
  VARIABLES = { "GITHUB_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/heads/trunk",
                "CUTTER_NODE" => "success", "CUTTER_ARTIFACT" => "npm-packages", "CUTTER_RELEASES" => RELEASES,
                "CUTTER_GITHUB_TOKEN" => "from-environment" }.freeze

  def self.run(variables = {})
    GitHubStandIn.open do |stand_in|
      answer(stand_in)
      ArtifactFolder.open(FILES) { with(it, stand_in.url, variables) }
    end
  end

  def self.with(folder, url, variables)
    script = NpmScript.new(File.join(folder, "bin"))
    places = { "GITHUB_API_URL" => url, "ACTIONS_ID_TOKEN_REQUEST_URL" => "#{url}/idtoken?api-version=2.0",
               "CUTTER_NPM_URL" => url, "CUTTER_ARTIFACT_PATH" => File.join(folder, "packages"),
               "PATH" => script.search_path }
    new(*SummarizedRun.of(EXE, INPUT, VARIABLES.merge(places, variables)), script.asked)
  end

  def self.answer(stand_in)
    stand_in.on("GET /idtoken?api-version=2.0&audience=npm%3A127.0.0.1", { "value" => "id.token" })
    stand_in.on("POST /-/npm/v1/oidc/token/exchange/package/invoice", { "token" => "npm.token" }, 201)
    stand_in.on("GET /invoice/0.4.0", {}, 404)
    stand_in.on("GET /invoice/latest", { "version" => "0.0.0-setup" })
  end

  def output = out + err + summary

  def ended = [status, summary]
end
