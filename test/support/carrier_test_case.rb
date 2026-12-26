# frozen_string_literal: true

require "stringio"
require "tmpdir"
require "cutter/caller_workflows"
require "cutter/carrier"
require "cutter/release_line"
require "cutter/step"
require "cutter/tag"
require "cutter/tagged"
require "cutter/version"
require "support/carrier_fixtures"
require "support/fake_line_clones"
require "support/fake_lines"

class CarrierTestCase < Minitest::Test
  include CarrierFixtures

  TIP = "a" * 40
  LINE = Cutter::ReleaseLine.new("release/1.0", TIP, Cutter::Version.parse("1.0.0"), Cutter::Fix::KINDS.values)
  RELEASED = Cutter::Tagged.new(Cutter::Tag.new("v1.1.0"), "b" * 40)

  def initialize(name)
    super
    @github = FakeLines.new
    @clones = FakeLineClones.new(fixes: [ROUNDS])
  end

  private

  attr_reader :github, :clones

  def hold(**state) = @github = FakeLines.new(**state)

  def clone_with(**state) = @clones = FakeLineClones.new(**state)

  def outcome(state = :passed, line = LINE)
    workflows = Cutter::CallerWorkflows.new("ci.yml", Cutter::PerPushWorkflow.new("", github))
    Cutter::Carrier.new(github, clones, workflows, "CHANGELOG.md").onto(line, RELEASED, state)
  end

  def said(state = :passed, line = LINE)
    Dir.mktmpdir do |folder|
      summary = File.join(folder, "summary")
      out = StringIO.new
      outcome(state, line).write(Cutter::Step.new({ "GITHUB_STEP_SUMMARY" => summary }, out))
      [out.string, File.read(summary)]
    end
  end
end
