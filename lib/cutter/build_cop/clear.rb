# frozen_string_literal: true

require_relative "verbatim"

module Cutter
  module BuildCop
    class Clear
      # @dynamic branch
      attr_reader :branch

      def initialize(branch, why)
        @branch = branch
        @why = why
      end

      def action = "none"

      def commit = ""

      def run = ""

      def summary = "**#{Verbatim.new(@branch)}**: #{@why}"

      def acts? = false

      def stops? = false

      def pending? = false

      def beside(_step) = self

      def take(_hands) = nil
    end
  end
end
