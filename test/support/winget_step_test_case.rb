# frozen_string_literal: true

require "cutter/github/published_files"
require "cutter/winget/source"
require "cutter/winget_step"
require "support/recording_desk"
require "support/step_environment"
require "support/winget_test_case"

class WinGetStepTestCase < WinGetTestCase
  ZIP = "invoice-x64-mingw-ucrt.zip"

  def initialize(name)
    super
    @desk = RecordingDesk.new
    @out = StringIO.new
  end

  def setup
    super
    released("v0.4.0")
    stand_in.on("GET /repos/acme/invoice", { html_url: "https://github.com/acme/invoice",
                                             description: "Prints invoices", license: { spdx_id: "MIT" } })
  end

  private

  attr_reader :desk, :out

  def told = @desk.concerns.fetch(0).body("Run 7")

  def released(tag, name = ZIP)
    asset = { name:, url: "#{stand_in.url}/files/#{name}", digest: "sha256:#{WinGetFiles::DIGEST}" }
    stand_in.on("GET /repos/acme/invoice/releases/tags/#{tag}", { assets: [asset] })
    stand_in.raw("GET /files/#{name}", WinGetFiles::BYTES)
  end

  def run_step(tags)
    releases = JSON.generate(tags.transform_values { { tag: it } })
    source = Cutter::WinGet::Source.new(connection, "acme/invoice",
                                        Cutter::GitHub::PublishedFiles.new(connection, "acme/invoice"),
                                        WinGetFiles::TAR)
    StepEnvironment.open do |env|
      Cutter::WinGetStep.new(releases, Cutter::Step.new(env, @out), @desk).run({ "" => proposal }, source)
    end
  end
end
