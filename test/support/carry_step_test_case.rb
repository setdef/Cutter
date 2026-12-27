# frozen_string_literal: true

require "stringio"
require "cutter/carry_inputs"
require "cutter/carry_step"
require "cutter/job"
require "cutter/step"
require "support/carrier_fixtures"
require "support/fake_line_clones"
require "support/fake_lines"
require "support/releases_output"
require "support/step_environment"

class CarryStepTestCase < Minitest::Test
  NOW = Time.utc(2026, 12, 4, 12)
  # A release of 1.1.0 from trunk, after 1.0.3, whose line exists.
  V110 = "b" * 40
  V103 = "3" * 40
  # A backport policy that keeps the newest line below trunk's living for
  # both kinds of fix.
  POLICY = "backports:\n  fixed:\n    - newest-minors: 1\n  security:\n    - newest-minors: 1\n"
  HELD = { tags: { "v1.0.3" => V103, "v1.1.0" => V110 }, releases: %w[v1.0.3 v1.1.0], trunk: [V110, V103],
           tips: { "release/1.0" => "a" * 40 }, branches: { "release/1.0" => "a" * 40 }, settings: POLICY }.freeze

  class Desk
    # Records what a step hands the desk, and gives back the status.
    attr_reader :settled

    def settle(concerns, cleared, status)
      @settled = [concerns.map(&:title), cleared]
      status
    end
  end

  def initialize(name)
    super
    @github = FakeLines.new(**HELD)
    @desk = Desk.new
    @clones = FakeLineClones.new(fixes: [CarrierFixtures::ROUNDS])
  end

  private

  attr_reader :github, :desk

  def hold(**state) = @github = FakeLines.new(**HELD, **state)

  def published(tag = "v1.1.0", commit = V110)
    carry("CUTTER_PUBLISHED" => "true", "CUTTER_RELEASES" => ReleasesOutput.of(tag, commit:))
  end

  def line_run(commit = "a" * 40, branch: "release/1.0")
    carry("CUTTER_PUBLISHED" => "false", "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => branch,
          "GITHUB_SHA" => commit)
  end

  def carry(overrides)
    StepEnvironment.open({ "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/heads/trunk",
                           **overrides }) do |env|
      step = Cutter::CarryStep.new(Cutter::CarryInputs.new(env, NOW), Cutter::Step.new(env, StringIO.new), @desk)
      status = step.run(@github, @clones)
      [status, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end
end
