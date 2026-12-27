# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Undoing
      def initialize(&undo)
        @undo = undo
        @done = false
      end

      def around
        yield
        @done = true
      ensure
        # Also when the person stops the command halfway.
        @undo.call unless @done
      end
    end
  end
end
