# frozen_string_literal: true

require "test_helper"
require "support/scarce_test_case"

class ReleaseCommandUntaggedLimitTest < ScarceTestCase
  def test_makes_no_tag_that_it_may_not_be_able_to_publish
    allow(NEEDED + SPARE - 1)

    assert_equal [0, [], []], [run_packages, github.created, github.published]
  end

  def test_keeps_what_the_records_of_its_releases_take
    allow(NEEDED + SPARE)
    run_packages

    assert_equal [["invoice/v0.4.0"], "record-tag=invoice/v0.4.0\n"],
                 [github.published.map(&:tag), outputs.lines.grep(/\Arecord-tag/).join]
  end

  def test_says_which_package_it_leaves_and_why
    allow(NEEDED + SPARE)
    run_packages

    assert_includes summary, "GitHub allows this repository's runs 73 more requests until 08:00 UTC, too few to " \
                             "release receipt/v1.3.0 from 4f2a9c1 and record it beside this run's other releases and " \
                             "your other workflows, so Cutter leaves it to a later run\n"
  end
end
