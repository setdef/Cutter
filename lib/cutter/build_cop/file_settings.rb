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
        # A file Cutter can't use answers only why, as a days input the build
        # cop can't read does.
        when UnusableSettings then file
        # No file, or a file with no `build-cop` mapping, says nothing of the
        # build cop, so its inputs stand.
        else (file.build_cop if file&.build_cop?)
        end
      end

      def initialize(values)
        @values = DEFAULTS.merge(values)
      end

      def branches = @values.fetch("branches").join(" ")

      def per_push_workflow = @values.fetch("per-push-workflow")

      def days_text = days.to_s

      def days = @values.fetch("days")
    end
  end
end
