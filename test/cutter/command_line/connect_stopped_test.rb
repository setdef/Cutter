# frozen_string_literal: true

require "test_helper"
require "support/connect_test_case"

class ConnectStoppedTest < ConnectTestCase
  def test_closes_the_channel_when_a_person_interrupts_a_task
    channel({ "a" => Interrupt.new, "b" => nil })

    assert_equal [130, %w[open a close]], [connect("canned").first, channel.log]
  end

  def test_closes_the_channel_when_it_is_told_to_end
    channel({ "a" => SignalException.new("TERM") })

    assert_raises(SignalException) { connect("canned") }
    assert_equal %w[open a close], channel.log
  end
end
