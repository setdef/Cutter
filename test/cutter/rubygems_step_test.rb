# frozen_string_literal: true

require "test_helper"
require "support/rubygems_step_test_case"

class RubyGemsStepTest < RubyGemsStepTestCase
  def test_pushes_each_gem_of_the_release
    registry = FakeRegistry.new
    run_step({ "v1.2.0" => GEM.merge("invoice-1.2.0-x86_64-linux.gem" => "linux bytes") }, registry)

    assert_equal ["linux bytes", "gem bytes"], registry.pushed
  end

  def test_pushes_the_gem_for_every_platform_once_rubygems_has_the_others
    registry = FakeRegistry.new([:taken])
    run_step({ "v1.2.0" => GEM.merge("invoice-1.2.0-x86_64-linux.gem" => "linux bytes") }, registry)

    assert_equal ["linux bytes", "gem bytes"], registry.pushed
  end

  def test_holds_no_gem_back_for_a_gem_of_another_name
    registry = FakeRegistry.new(["No."])
    run_step({ "v1.2.0" => { "invoice-cli-1.2.0-x86_64-linux.gem" => "linux bytes" }.merge(GEM) }, registry)

    assert_equal ["linux bytes", "gem bytes"], registry.pushed
  end

  def test_holds_the_gem_for_every_platform_back_for_a_platforms_gem_of_another_version
    registry = FakeRegistry.new
    run_step({ "v1.2.0" => GEM.merge("invoice-1.1.0-x86_64-linux.gem" => "linux bytes") }, registry)

    assert_empty registry.pushed
  end

  def test_says_what_it_pushed
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new)

    assert_equal "Published invoice-1.2.0.gem to RubyGems.org.\n", summary
  end

  def test_closes_its_issues_once_it_pushes_every_gem
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new)

    assert_equal [[], ["rubygems releases", "rubygems v1.2.0"]], desk.settled
  end

  def test_pushes_each_release_of_the_run
    registry = FakeRegistry.new
    run_step({ "invoice/v1.2.0" => GEM, "receipt/v2.0.1" => { "receipt-2.0.1.gem" => "receipt bytes" } }, registry,
             %w[invoice/v1.2.0 receipt/v2.0.1])

    assert_equal ["gem bytes", "receipt bytes"], registry.pushed
  end

  def test_pushes_one_point_oh_and_each_version_before_it
    registry = FakeRegistry.new
    run_step({ "v0.9.3" => { "invoice-0.9.3.gem" => "early bytes" }, "v1.0.0" => { "invoice-1.0.0.gem" => "bytes" } },
             registry, %w[v0.9.3 v1.0.0])

    assert_equal ["early bytes", "bytes"], registry.pushed
  end
end
