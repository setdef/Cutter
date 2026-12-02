# frozen_string_literal: true

class FakeTimer
  # @dynamic pauses
  attr_reader :pauses

  def initialize(seconds)
    @seconds = seconds
    @pauses = []
  end

  def over? = @pauses.sum >= @seconds

  def pause(seconds)
    @pauses << seconds
    nil
  end
end
