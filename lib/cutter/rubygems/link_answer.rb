# frozen_string_literal: true

module Cutter
  module RubyGems
    class LinkAnswer
      def initialize(reply)
        @found = Hash.try_convert(reply.json).to_h
      end

      def pending? = @found["status"] == "pending"

      def code = @found["code"]
    end
  end
end
