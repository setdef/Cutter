# frozen_string_literal: true

require "support/fake_checkout"
require "support/fake_github"
require "support/fake_tracker"
require "support/invoice_repository"
require "support/release_scene"

class ReleaseCommandTestCase < Minitest::Test
  # A run for trunk of acme/invoice, in which prepare made the commit
  # `PREPARED` for v0.4.0.
  RELEASED = InvoiceRepository::RELEASED
  PREPARED = "c0ffee0".ljust(40, "0").freeze
  LATER = "d00d1e5".ljust(40, "0").freeze
  PASSED = [Cutter::Job.new(1, "test", "success"), Cutter::Job.new(9, "release / release", nil)].freeze
  RUN = { "GITHUB_REF" => "refs/heads/trunk", "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
          "GITHUB_SHA" => RELEASED, "CUTTER_ISSUES" => "true",
          "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/release.yml@refs/heads/trunk" }.freeze

  def initialize(name)
    super
    @scene = ReleaseScene.new(trunk: FakeCheckout.new({ "CHANGELOG.md" => InvoiceChangelog::TAGGED }),
                              tracker: FakeTracker.new)
    @ran = nil
    held
  end

  private

  # What the job finds, and what came of the last run of it.
  attr_reader :scene, :ran

  def held(files: {}, **state)
    own = { ["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
            ["CHANGELOG.md", PREPARED] => InvoiceChangelog::RECORDED }
    scene.github = FakeGitHub.new(jobs: PASSED, trunk: [RELEASED, PREPARED], tags: { "v0.3.2" => RELEASED },
                                  releases: ["v0.3.2"], files: own.merge(files), **state)
  end

  def release(overrides = {}, note: { commit: PREPARED, tags: ["v0.4.0"] })
    @ran = scene.run({ **RUN, **overrides }, note)
    ran.status
  end

  def outputs = ran.outputs

  def summary = ran.summary

  def github = scene.github

  def tracker = scene.tracker

  def started = github.requests.grep(FakeGitHub::Started).map(&:branch)

  def created = github.created.map { [it.tag, it.commit] }

  def assert_nothing_out(why)
    assert_equal [[], [], "false", "{}"], [created, github.published, *outputs.values_at("published", "releases")]
    assert_includes summary, why
  end
end
