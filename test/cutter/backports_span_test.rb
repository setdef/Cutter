# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "support/backports_test_case"

class BackportsSpanTest < BackportsTestCase
  DAY = 86_400

  def test_names_the_lines_whose_first_release_was_published_within_the_span
    @published = { "v3.0.0" => NOW - (30 * DAY), "v2.2.0" => NOW - (31 * DAY) }

    policy = { "fixed" => [{ "released-within-days" => 30 }], "security" => [] }

    assert_equal [["release/3.0", [:fixed]]], living(policy)
  end

  def test_names_no_line_whose_first_version_has_no_release
    @published = { "v2.2.1" => NOW }

    assert_empty living({ "fixed" => [{ "released-within-days" => 30 }], "security" => [] })
  end

  def test_names_no_line_past_its_end_of_life
    policy = { "fixed" => [{ "newest-minors" => 3 }], "security" => [],
               "end-of-life" => { "release/3.0" => "2026-12-04", "release/2.2" => "2026-12-03" } }

    assert_equal [["release/3.0", [:fixed]], ["release/2.1", [:fixed]]], living(policy)
  end

  def test_ends_a_line_with_its_last_day_in_utc_whatever_the_zone_of_the_runs_clock
    policy = { "fixed" => [{ "newest-minors" => 1 }], "security" => [],
               "end-of-life" => { "release/3.0" => "2026-12-04" } }
    # 02:00 on December 5 in UTC.
    evening = Time.new(2026, 12, 4, 20, 0, 0, "-06:00")

    assert_empty Cutter::Backports.read(policy).living(lines, evening)
  end

  def test_judges_a_packages_lines_among_its_own_tags
    @tags = { "invoice/v1.0.0" => "1" * 40, "invoice/v1.1.0" => "2" * 40, "v1.2.0" => "3" * 40 }
    @project = Cutter::Package.new("invoice/", "CHANGELOG.md")
    @released = "1.1.0"

    policy = { "fixed" => [{ "newest-minors" => 2 }], "security" => [] }

    assert_equal [["invoice/release/1.0", [:fixed]]], living(policy)
  end
end
