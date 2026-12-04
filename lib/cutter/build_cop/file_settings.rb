# frozen_string_literal: true

require_relative "../unusable_settings"

module Cutter
  module BuildCop
    class FileSettings
      # A key the file leaves out takes the documented default of the input it
      # replaces, as the release's settings do.
      DEFAULTS = { "branches" => %w[trunk release/*], "per-push-workflow" => "", "days" => 3 }.freeze

      def self.of(file)
        case file
        # The build cop's settings answer why they can't be used, as a days
        # input it can't read does.
        when UnusableSettings then new({}, problem: file.problem)
        # A file with no `build-cop` mapping says nothing of the build cop, so
        # its inputs stand.
        else (file.build_cop if file.build_cop?)
        end
      end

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
