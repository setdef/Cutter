# frozen_string_literal: true

require "json"
require "support/channel_run"
require "support/summarized_run"
require "support/uv_script"

# One run of exe/pypi, with a stand-in for GitHub and PyPI, and one for uv.
PyPIRun = Data.define(:status, :out, :err, :summary, :asked)

class PyPIRun
  extend ChannelRun

  EXE = File.expand_path("../../exe/pypi", __dir__)
  WHEEL = "invoice-0.4.0-py3-none-any.whl"
  FILES = { "wheels/#{WHEEL}" => "wheel", "bin/keep" => "" }.freeze
  # The environment holds another token than standard input, which Cutter must
  # not read.
  VARIABLES = { "CUTTER_UV" => "success", "CUTTER_ARTIFACT" => "wheels",
                "CUTTER_ARTIFACT_PROBE" => "skipped",
                "CUTTER_RELEASES" => JSON.generate({ "" => { "tag" => "v0.4.0" } }),
                "CUTTER_GITHUB_TOKEN" => "from-environment" }.freeze

  def self.answer(stand_in)
    stand_in.on("GET /idtoken?api-version=2.0&audience=pypi", { "value" => "id.token" })
    stand_in.on("GET /simple/invoice/", {}, 404)
    stand_in.on("POST /_/oidc/mint-token", { "token" => "pypi.token" })
  end

  def self.with(folder, url, variables)
    script = UvScript.new(File.join(folder, "bin"))
    places = { "GITHUB_API_URL" => url, "ACTIONS_ID_TOKEN_REQUEST_URL" => "#{url}/idtoken?api-version=2.0",
               "CUTTER_PYPI_URL" => url, "CUTTER_PYPI_UPLOAD_URL" => "#{url}/legacy/",
               "CUTTER_ARTIFACT_PATH" => File.join(folder, "wheels"), "PATH" => script.search_path }
    new(*SummarizedRun.of(EXE, "run-token\nrequest-token", VARIABLES.merge(places, variables)), script.asked)
  end

  def output = out + err + summary

  def ended = [status, summary]

  def uploads = asked.reject { it.include?("--dry-run") }

  def published = [status, uploads]
end
