# frozen_string_literal: true

module Cutter
  module BuildCop
    class FileSettings
      # A key the file leaves out takes the documented default of the input it
      # replaces, as the release's settings do.
      DEFAULTS = { "branches" => %w[trunk release/*], "per-push-workflow" => "", "days" => 3 }.freeze

      def initialize(values, problem: nil)
        @values = DEFAULTS.merge(values)
        @problem = problem
      end

      # @dynamic problem
      attr_reader :problem

      def branches = @values.fetch("branches").join(" ")

      def per_push_workflow = @values.fetch("per-push-workflow")

      def days_text = days.to_s

      def days = @values.fetch("days")
    end
  end
end
