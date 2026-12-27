# frozen_string_literal: true

require_relative "guarded"

module Cutter
  module BuildCop
    class FileSettings
      # A key the file leaves out takes the documented default of the input it
      # replaces, as the release's settings do.
      DEFAULTS = { "branches" => %w[trunk release/*], "per-push-workflow" => "", "days" => 3 }.freeze

      def initialize(values, names)
        @trunk = names.trunk unless values.key?("branches")
        @values = DEFAULTS.merge("branches" => Guarded.default(names).split).merge(values)
      end

      # @dynamic trunk
      attr_reader :trunk

      def branches = @values.fetch("branches").join(" ")

      def per_push_workflow = @values.fetch("per-push-workflow")

      def days_text = days.to_s

      def days = @values.fetch("days")
    end
  end
end
