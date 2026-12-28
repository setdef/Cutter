# frozen_string_literal: true

module Cutter
  module CommandLine
    module InputValue
      class Expression
        def reason = "its value is an expression, which GitHub works out only in a run"

        def setting = nil
      end

      class Text
        def initialize(value)
          @value = value
        end

        def reason = ("its value is not a string" unless value.is_a?(String))

        def setting = value

        private

        # @dynamic value
        attr_reader :value
      end

      class Flag < Text
        def reason = ("its value is not true or false" unless [true, false].include?(value))
      end

      class Number < Text
        def reason = ("its value is not a number" unless value.is_a?(Numeric))
      end
    end
  end
end
