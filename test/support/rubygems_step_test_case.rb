# frozen_string_literal: true

require "json"
require "stringio"
require "cutter/rubygems_step"
require "cutter/step"
require "cutter/told_releases"
require "cutter/unpublished_gems"
require "support/fake_catalog"
require "support/fake_registry"
require "support/fake_release_files"
require "support/step_environment"

class RubyGemsStepTestCase < Minitest::Test
  # A release's files as GitHub lists them, by name, with the bytes GitHub
  # sends for each.
  GEM = { "invoice-1.2.0.gem" => "gem bytes", "SHA256SUMS" => "sums" }.freeze

  class Desk
    # The titles of the concerns a step handed the desk, with the keys it
    # cleared, and the bodies of their issues.
    attr_reader :settled, :told

    def settle(concerns, cleared, status)
      @settled = [concerns.map(&:title), cleared]
      @told = concerns.map { it.body("Run 7") }.join
      status
    end
  end

  def initialize(name)
    super
    @desk = Desk.new
    @out = StringIO.new
    @summary = ""
    @catalog = FakeCatalog.new
  end

  private

  attr_reader :desk, :out, :summary
  attr_accessor :catalog

  def step = Cutter::Step.new({}, @out)

  def run_step(github, registry, tags = ["v1.2.0"])
    StepEnvironment.open do |env|
      status = rubygems_step(tags, env).run(FakeReleaseFiles.new(github), catalog, registry)
      @summary = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
      status
    end
  end

  def rubygems_step(tags, env)
    # The releases output maps each package's tag prefix to its release; any
    # key serves here.
    step = Cutter::Step.new(env, @out)
    Cutter::RubyGemsStep.new(JSON.generate(tags.to_h { [it, { "tag" => it }] }), step,
                             Cutter::ToldReleases.new(@desk, step, Cutter::UnpublishedGems))
  end
end
