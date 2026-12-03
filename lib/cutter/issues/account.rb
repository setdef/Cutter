# frozen_string_literal: true

require_relative "literal"

module Cutter
  module Issues
    class Account
      def initialize(happened, tried, todo)
        @happened = happened
        @tried = tried
        @todo = todo
      end

      def to_s
        ["**What happened**", Literal.new(@happened.join("\n")).block, "**What Cutter tried**", @tried,
         "**What to do**", @todo].join("\n\n")
      end
    end
  end
end
