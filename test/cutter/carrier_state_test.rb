# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierStateTest < CarrierTestCase
  def test_waits_for_a_ci_run_on_the_tip_that_hasnt_ended
    assert_equal ["", "release/1.0 waits for its CI run on aaaaaaa to end.\n"], said(:running)
    assert_empty clones.clone.pushes
  end

  def test_starts_ci_on_a_tip_with_no_run
    assert_equal "release/1.0 has no CI run on its tip, aaaaaaa, and started ci.yml there.\n", said(:untested).last
    assert_equal [FakeLines::Started.new("ci.yml", "release/1.0")], github.requests
  end

  def test_warns_when_github_doesnt_start_ci_on_a_tip_with_no_run
    hold(error: Cutter::GitHub::Error.new("GitHub answered 422 to POST /dispatches"))

    assert_equal "::warning::release/1.0 has no CI run on its tip, aaaaaaa. GitHub answered 422 to POST " \
                 "/dispatches; the next run of ci.yml on release/1.0 tests it.\n", said(:untested).first
  end

  def test_carries_nothing_when_the_commits_the_line_lacks_hold_no_fix
    clone_with(fixes: [])

    assert_equal "release/1.0 lacks no fix of the kinds it takes, released from trunk up to v1.1.0.\n", said.last
  end

  def test_warns_and_leaves_the_line_to_a_later_run_when_github_fails
    hold(error: Cutter::GitHub::Error.new("GitHub answered 502 to GET /compare"))

    assert_equal "::warning::GitHub answered 502 to GET /compare; a later run carries fixes onto release/1.0.\n",
                 said(:failed).first
  end
end
