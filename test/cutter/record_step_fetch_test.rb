# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepFetchTest < RecordStepTestCase
  class Unfetchable < FakeCheckout
    def fetch = raise(Cutter::GitFailure, "git fetch failed")
  end

  def initialize(name)
    super
    @checkout = Unfetchable.new(TRUNK)
  end

  def test_stops_when_trunk_cannot_be_fetched_and_says_a_rerun_helps
    assert_equal [0, "git fetch failed; a later run of the release job records it\n"], [record, summary]
  end
end
