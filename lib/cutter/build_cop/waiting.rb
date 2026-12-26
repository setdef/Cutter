# frozen_string_literal: true

require_relative "clear"

module Cutter
  module BuildCop
    class Waiting < Clear
      def pending? = true
    end
  end
end
