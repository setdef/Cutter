# frozen_string_literal: true

require_relative "../branch_names"
require_relative "../unusable_settings"
require_relative "days"
require_relative "guarded"

module Cutter
  module BuildCop
    class InputSettings
      # A number short enough that Float reads it as a finite one. Float warns
      # when a longer one overflows or underflows, as 1e999 does.
      READABLE = /\A\s*[+-]?(?:\d{1,20}(?:\.\d{0,20})?|\.\d{1,20})(?:e[+-]?\d{1,2})?\s*\z/i

      def self.read(env, names)
        settings = new(env, names)
        settings.problem&.then { UnusableSettings.new(it) } || settings
      end

      def initialize(env, names = BranchNames.new)
        @env = env
        @names = names
      end

      def problem
        return if days&.then { Days.usable?(it) }

        "the days input is #{days_text}, and it has to be a number above 0 and at most #{Days::MOST}"
      end

      def trunk = (@names.trunk if given.strip.empty?)

      def branches = trunk ? Guarded.default(@names) : given

      def per_push_workflow = @env.fetch("CUTTER_PER_PUSH_WORKFLOW")

      def days_text = @env.fetch("CUTTER_DAYS")

      def days = (Float(days_text, exception: false) if READABLE.match?(days_text))

      private

      def given = @env.fetch("CUTTER_BRANCHES")
    end
  end
end
