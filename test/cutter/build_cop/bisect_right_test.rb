# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectRightTest < BisectTestCase
  class Acting
    def acts? = true

    def stops? = false
  end

  def test_puts_right_the_report_it_ends_with_beside_a_step_that_acts
    reported
    right = decision.beside(Acting.new)

    assert_equal [false, false, true], [right.stops?, right.summary.include?("stays red"), right.acts?]
  end

  def test_still_deletes_the_branches_once_put_right
    deleted = reported
    decision.beside(Acting.new).take(live)

    assert_equal deleted, github.changes
  end

  private

  def reported
    deleted = branched(FIRST, PARENT)
    [SECOND, FIRST, PARENT].each { failing(it) }
    deleted
  end
end
