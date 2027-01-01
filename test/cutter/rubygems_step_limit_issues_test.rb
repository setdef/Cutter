# frozen_string_literal: true

require "test_helper"
require "support/rubygems_limit_test_case"

class RubyGemsStepLimitIssuesTest < RubyGemsLimitTestCase
  def test_says_in_the_issue_that_the_limit_holds_the_files_back
    push({ "v1.2.0" => PLATFORMS }, :limited)

    assert_includes desk.told, "RubyGems.org's limit on pushes is reached, so Cutter didn't push " \
                               "invoice-1.2.0-java.gem, invoice-1.2.0-x86_64-linux.gem, and invoice-1.2.0.gem, " \
                               "which can go up later"
  end

  def test_says_in_the_issue_to_run_the_job_again_later
    push({ "v1.2.0" => GEM }, :limited)

    assert_includes desk.told, Cutter::UnpublishedGems::LATER
  end

  def test_doesnt_say_to_set_up_a_gem_that_only_waits
    push({ "v1.2.0" => GEM }, :limited)

    refute_match(/cutter connect|Put right/, desk.told)
  end

  def test_says_both_what_to_put_right_and_to_wait_when_a_release_has_both
    push({ "v1.2.0" => PLATFORMS }, "No.", :limited)
    told = desk.told
    said = ["No.", Cutter::UnpublishedGems::SETUP, Cutter::UnpublishedGems::LATER]

    assert_empty(said.reject { told.include?(it) })
  end
end
