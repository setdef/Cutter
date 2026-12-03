# frozen_string_literal: true

module Cutter
  module GitHub
    class Error < StandardError
      # @dynamic status
      attr_reader :status

      def initialize(message = nil, status: nil)
        super(message)
        @status = status
      end
    end

    class Unanswered < Error; end
  end
end
