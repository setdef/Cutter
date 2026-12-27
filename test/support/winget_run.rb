# frozen_string_literal: true

require "json"
require "support/channel_run"
require "support/summarized_run"
require "support/winget_answers"
require "support/winget_files"
require "support/winget_scripts"

# One run of exe/winget, with a stand-in for GitHub, and one for each program.
WinGetRun = Data.define(:status, :out, :err, :summary, :checked)

class WinGetRun
  extend ChannelRun

  EXE = File.expand_path("../../exe/winget", __dir__)
  FILES = { "bin/keep" => "" }.freeze
  SETTINGS = "winget: {package: Acme.Invoice, account: acme-bot}\n"
  ZIP = "invoice-x64-mingw-ucrt.zip"
  # The environment holds another token than standard input, which Cutter must
  # not read.
  VARIABLES = { "CUTTER_RELEASES" => JSON.generate({ "" => { "tag" => "v0.4.0" } }),
                "CUTTER_ACCOUNT_TOKEN" => "from-environment" }.freeze

  def self.answer(stand_in)
    stand_in.raw("GET /repos/acme/invoice/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}", SETTINGS)
    asset = { name: ZIP, url: "#{stand_in.url}/files/#{ZIP}", digest: "sha256:#{WinGetFiles::DIGEST}" }
    stand_in.on("GET /repos/acme/invoice/releases/tags/v0.4.0", { assets: [asset] })
    WinGetAnswers.new(stand_in).ready("0.3.0")
  end

  def self.with(folder, url, variables)
    scripts = WinGetScripts.new(File.join(folder, "bin"))
    ran = SummarizedRun.of(EXE, "run-token\naccount-token",
                           VARIABLES.merge(scripts.variables, { "GITHUB_API_URL" => url }, variables))
    new(*ran, scripts.checked)
  end

  def output = out + err + summary
end
