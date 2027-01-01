# frozen_string_literal: true

require "test_helper"
require "support/rubygems_limit_test_case"

class RubyGemsStepLimitTest < RubyGemsLimitTestCase
  def test_pushes_nothing_after_rubygems_answers_that_the_limit_is_reached
    assert_equal ["java bytes"], push(TWO, :limited)
  end

  def test_goes_on_after_a_refusal_that_is_not_the_limit
    assert_equal ["java bytes", "linux bytes", "receipt bytes"], push(TWO, "No.")
  end

  def test_says_once_how_many_files_of_how_many_releases_wait
    push(TWO, :limited)

    assert_equal ["::warning::RubyGems.org's limit on pushes stopped this run: 4 files of 2 releases wait. For 2 " \
                  "days after a release, the build cop runs the rubygems job again; after that, or without it, run " \
                  "the job again.\n"], out.string.lines.grep(/limit/)
  end

  def test_writes_in_the_summary_what_waits
    push({ "v1.2.0" => GEM }, :limited)

    assert_equal "RubyGems.org's limit on pushes stopped this run: 1 file of 1 release waits. For 2 days after a " \
                 "release, the build cop runs the rubygems job again; after that, or without it, run the job " \
                 "again.\n", summary
  end

  def test_counts_only_the_files_that_wait_for_the_limit
    push({ "v1.2.0" => PLATFORMS }, "No.", :limited)

    assert_includes out.string, "1 file of 1 release waits"
  end

  def test_says_nothing_of_a_limit_that_it_didnt_reach
    push({ "v1.2.0" => GEM }, "No.")

    refute_includes out.string, "limit"
  end

  def test_closes_the_issue_of_a_release_whose_every_file_rubygems_lists_once_the_limit_is_reached
    self.catalog = FakeCatalog.new({ "receipt" => ["receipt-2.0.1.gem"] })
    push(TWO, :limited)

    assert_equal [["Cutter can't publish `invoice/v1.2.0` to RubyGems.org"],
                  ["rubygems releases", "rubygems receipt/v2.0.1"]], desk.settled
  end
end
