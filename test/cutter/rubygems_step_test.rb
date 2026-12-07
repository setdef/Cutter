# frozen_string_literal: true

require "test_helper"
require "support/rubygems_step_test_case"

class RubyGemsStepTest < RubyGemsStepTestCase
  def test_pushes_each_gem_of_the_release
    registry = FakeRegistry.new
    run_step({ "v1.2.0" => GEM.merge("invoice-1.2.0-x86_64-linux.gem" => "linux bytes") }, registry)

    assert_equal ["gem bytes", "linux bytes"], registry.pushed
  end

  def test_says_what_it_pushed
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new)

    assert_equal "Pushed invoice-1.2.0.gem to RubyGems.org.\n", summary
  end

  def test_closes_the_releases_issue_once_it_pushes_every_gem
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new)

    assert_equal [[], ["rubygems v1.2.0"]], desk.settled
  end

  def test_pushes_each_release_of_the_run
    registry = FakeRegistry.new
    run_step({ "invoice/v1.2.0" => GEM, "receipt/v2.0.1" => { "receipt-2.0.1.gem" => "receipt bytes" } }, registry,
             %w[invoice/v1.2.0 receipt/v2.0.1])

    assert_equal ["gem bytes", "receipt bytes"], registry.pushed
  end

  def test_pushes_nothing_of_one_point_oh_or_before
    registry = FakeRegistry.new
    run_step({}, registry, %w[v1.0.0 v0.9.3])

    assert_equal [[], 2], [registry.pushed, out.string.scan(/^::notice::Cutter pushes no gem of v/).size]
  end
end
