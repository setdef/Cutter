# frozen_string_literal: true

module Cutter
  module PyPIAccount
    class Wait
      def initialize(package, first)
        @package = package
        @first = first
      end

      # @dynamic package
      attr_reader :package

      def todo = "nothing yet: PyPI takes one new project for a workflow at a time, and #{@first} comes first"

      def run = "not set up: release #{@first} first, which makes room for it, then run cutter connect pypi again"

      def done = ""
    end
  end
end
