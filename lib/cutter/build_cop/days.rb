# frozen_string_literal: true

module Cutter
  module BuildCop
    module Days
      MOST = 400

      def self.usable?(number) = number.positive? && number <= MOST
    end
  end
end
