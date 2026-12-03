# frozen_string_literal: true

require_relative "line_problem"

module Cutter
  class UnreadLine < LineProblem
    def initialize(line, problem)
      # A fetch that GitHub refuses is refused in every run: a later run would
      # fetch the same commits with the same token and be refused again.
      super(line, "#{problem}, so Cutter carried no fix onto #{line}.", :unread)
    end
  end
end
