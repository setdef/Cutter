# frozen_string_literal: true

require "test_helper"
require "support/rubygems_step_test_case"

class RubyGemsStepIssuesTest < RubyGemsStepTestCase
  def test_says_that_rubygems_has_the_version_and_files_nothing
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new([:taken]))

    assert_equal [true, [[], ["rubygems releases", "rubygems v1.2.0"]]],
                 [out.string.include?("::notice::RubyGems.org has the version of invoice-1.2.0.gem already"),
                  desk.settled]
  end

  def test_files_an_issue_when_rubygems_refuses_a_push
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new(["RubyGems.org answered 403 to POST /api/v1/gems"]))

    assert_equal ["Cutter can't publish `v1.2.0` to RubyGems.org"], desk.settled.first
  end

  def test_links_the_guide_that_sets_a_gem_up_in_the_issue
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new(["RubyGems.org answered 404 to POST /exchange_token"]))

    assert_includes desk.told, "[Push your gem to RubyGems.org](#{Cutter::UnpublishedGems::GUIDE})"
  end

  def test_gives_the_command_that_sets_a_gem_up_in_the_issue
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new(["RubyGems.org answered 404 to POST /exchange_token"]))

    assert_includes desk.told, "```sh\ncutter connect rubygems\n```"
  end

  def test_warns_with_what_rubygems_said
    run_step({ "v1.2.0" => GEM }, FakeRegistry.new(["RubyGems.org answered 403 to POST /api/v1/gems"]))

    assert_includes out.string, "::warning::Cutter can't publish v1.2.0 to RubyGems.org: RubyGems.org answered 403 " \
                                "to POST /api/v1/gems"
  end

  def test_says_in_the_issue_that_the_gem_for_every_platform_stayed_back_and_why
    run_step({ "v1.2.0" => GEM.merge("invoice-1.2.0-x86_64-linux.gem" => "linux bytes") }, FakeRegistry.new(["No."]))

    assert_includes desk.told, "Cutter didn't push invoice-1.2.0.gem, which RubyGems would install on a computer " \
                               "whose platform's gem is missing. It goes up once RubyGems.org has " \
                               "invoice-1.2.0-x86_64-linux.gem."
  end

  def test_succeeds_when_it_files_an_issue
    assert_equal 0, run_step({}, FakeRegistry.new)
  end
end
