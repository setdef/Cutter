# frozen_string_literal: true

require "test_helper"
require "support/flaky_test_case"

class BuildCopTidiedGreenTest < FlakyTestCase
  def test_stops_the_try_and_deletes_its_branch
    assert_equal [FakeCI::Canceled.new(TRY), FakeCI::Deleted.new(BRANCH)], taken
  end

  def test_says_it_stops_the_try
    assert_equal "**trunk**: trunk is green: CI run [2](#{PAGE}/2) passed on #{BROKE.short}, so there is nothing to " \
                 "do. The build cop needs `#{BRANCH}` no more: it deletes each, and stops its runs.", decision.summary
  end

  def test_leaves_the_outputs_to_a_step_that_puts_a_branch_right
    assert_equal ["none", "", "", false, false], [*outputs, decision.acts?, decision.pending?]
  end

  def test_deletes_the_branch_of_a_try_that_ended
    before([1, "success"])

    assert_equal [FakeCI::Deleted.new(BRANCH)], taken
  end
end
