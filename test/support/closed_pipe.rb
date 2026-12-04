# frozen_string_literal: true

# Standard output whose reader has closed its end of the pipe: writing to it
# raises Errno::EPIPE, as a write to such a pipe does.
class ClosedPipe
  def print(*) = raise(Errno::EPIPE)
end
