# frozen_string_literal: true

class ClosedPipe
  def print(*) = raise(Errno::EPIPE)
end
