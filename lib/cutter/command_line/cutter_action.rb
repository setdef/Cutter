# frozen_string_literal: true

module Cutter
  module CommandLine
    class CutterAction
      def initialize(name)
        @name = name
        # GitHub reads an owner's and a repository's name in any case.
        @uses = %r{\A(?i:setdef/cutter)/#{Regexp.escape(name)}@\S+\z}
      end

      def to_s = "#{@name} action"

      def in?(job)
        steps = job["steps"]
        steps.is_a?(Array) && steps.grep(Hash).any? { @uses.match?(it["uses"].to_s) }
      end

      def environment_keys
        # A job names its environment, or gives its name beside other settings.
        [%w[environment name], %w[environment]]
      end
    end
  end
end
