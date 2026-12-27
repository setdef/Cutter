# frozen_string_literal: true

class RecordingDesk
  # The concerns a step handed the desk, and the keys it cleared.
  attr_reader :concerns, :cleared

  def settle(concerns, cleared, status)
    @concerns = concerns
    @cleared = cleared
    status
  end
end
