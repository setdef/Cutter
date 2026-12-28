# frozen_string_literal: true

require_relative "ancestry"

module Cutter
  class NextAncestry < Ancestry
    def before?(other)
      # A version commit that an earlier Cutter made beside the branch, on the
      # commit that this one goes on, counts too.
      at?(other) || (place(other) ? true : false)
    end
  end
end
