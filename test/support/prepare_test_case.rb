# frozen_string_literal: true

require "support/fake_checkout"
require "support/fake_command"
require "support/fake_github"
require "support/fake_tracker"
require "support/invoice_repository"
require "support/prepare_scene"

class PrepareTestCase < Minitest::Test
  # A run for trunk of acme/invoice, whose newest release is v0.3.2, at
  # trunk's newest commit, whose changelog calls for v0.4.0.
  RELEASED = InvoiceRepository::RELEASED
  TIP = "c0ffee0".ljust(40, "0").freeze
  FILES = { "CHANGELOG.md" => InvoiceChangelog::TAGGED, "lib/version.rb" => "VERSION = \"0.3.2\"\n" }.freeze
  RUN = { "GITHUB_REF" => "refs/heads/trunk", "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk",
          "GITHUB_SHA" => TIP, "CUTTER_ISSUES" => "true" }.freeze

  def initialize(name)
    super
    @scene = PrepareScene.new(command: FakeCommand.new, tracker: FakeTracker.new)
    @ran = nil
    held
  end

  private

  # What the job finds, and what came of the last run of it.
  attr_reader :scene, :ran

  def held(files = {}, before: FILES.fetch("lib/version.rb"), **state)
    # Gives the tip these files beside its own, on GitHub and in the checkout,
    # and the release before the version file `before`.
    tip = FILES.merge(files).compact
    scene.checkout = FakeCheckout.new(tip)
    texts = tip.transform_keys { [it, TIP] }.merge(["CHANGELOG.md", RELEASED] => InvoiceChangelog::RELEASED,
                                                   ["lib/version.rb", RELEASED] => before)
    scene.github = FakeGitHub.new(trunk: [RELEASED, TIP], tags: { "v0.3.2" => RELEASED }, releases: ["v0.3.2"],
                                  files: texts, **state)
  end

  def prepare(overrides = {})
    @ran = scene.run({ **RUN, **overrides })
    ran.status
  end

  def outputs = ran.outputs

  def summary = ran.summary

  def checkout = scene.checkout

  def pushed = checkout.pushed

  def made = pushed.fetch(0)

  def tracker = scene.tracker

  def assert_left_alone(why)
    assert_empty pushed
    assert_equal({ "commit" => TIP, "version" => "", "versions" => "{}" }, outputs.except("kept"))
    assert_includes summary, why
  end
end
