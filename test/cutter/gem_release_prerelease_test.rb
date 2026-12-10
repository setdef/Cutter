# frozen_string_literal: true

require "test_helper"
require "support/rubygems_step_test_case"

class GemReleasePrereleaseTest < RubyGemsStepTestCase
  TAG = "v2.0.0-beta.1"

  def test_pushes_a_pre_releases_gem_named_as_rubygems_spells_its_version
    registry = FakeRegistry.new
    run_step({ TAG => { "invoice-2.0.0.pre.beta.1.gem" => "gem" } }, registry, [TAG])

    assert_equal ["gem"], registry.pushed
  end

  def test_refuses_a_pre_releases_gem_named_as_semantic_versioning_spells_its_version
    run_step({ TAG => { "invoice-2.0.0-beta.1.gem" => "gem" } }, FakeRegistry.new, [TAG])

    assert_includes out.string, "invoice-2.0.0-beta.1.gem is named for no gem of 2.0.0.pre.beta.1"
  end
end
