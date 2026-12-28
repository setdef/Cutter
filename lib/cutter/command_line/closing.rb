# frozen_string_literal: true

module Cutter
  module CommandLine
    # What to do next: the lines for when everything is done, and those for when
    # something is left.
    Closing = Data.define(:done, :again)
  end
end
