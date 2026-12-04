# frozen_string_literal: true

require "stringio"

class Terminal < StringIO
  def tty?
    # Output a person reads, as a stream that a terminal shows is.
    true
  end
end
