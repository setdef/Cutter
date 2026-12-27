# frozen_string_literal: true

require "support/winget_step_run"
require "support/winget_test_case"

class WinGetStepTestCase < WinGetTestCase
  ZIP = "invoice-x64-mingw-ucrt.zip"

  def setup
    super
    released("v0.4.0")
    stand_in.on("GET /repos/acme/invoice/releases?per_page=100", [])
    stand_in.on("GET /repos/acme/invoice", { html_url: "https://github.com/acme/invoice",
                                             description: "Prints invoices", license: { spdx_id: "MIT" } })
  end

  private

  def released(tag, name = ZIP)
    asset = { name:, url: "#{stand_in.url}/files/#{name}", digest: "sha256:#{WinGetFiles::DIGEST}" }
    stand_in.on("GET /repos/acme/invoice/releases/tags/#{tag}", { assets: [asset] })
    stand_in.raw("GET /files/#{name}", WinGetFiles::BYTES)
  end

  def run_step(tags = { "" => "v0.4.0" }, **) = WinGetStepRun.of(tags, connection, **)
end
