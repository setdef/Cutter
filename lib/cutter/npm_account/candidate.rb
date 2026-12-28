# frozen_string_literal: true

module Cutter
  module NpmAccount
    class Candidate
      def initialize(name, known)
        @name = name
        @known = known
      end

      # @dynamic name
      attr_reader :name

      def known? = @known
    end
  end
end
