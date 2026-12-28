# frozen_string_literal: true

module Cutter
  module CommandLine
    class NamedChoice
      def initialize(choice, trunk)
        @choice = choice
        @trunk = trunk
      end

      def settings = @trunk.settings.merge(@choice.settings)

      def settings_left_to(answering) = @trunk.settings.merge(@choice.settings_left_to(answering))
    end
  end
end
