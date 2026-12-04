# frozen_string_literal: true

require_relative "answers"
require_relative "formats"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Options
      def initialize(chosen)
        @chosen = chosen
      end

      def checked
        names = Formats::ALL.keys
        names.include?(format) ? self : raise(UsageError.unknown(format, "format", names))
      end

      def help? = @chosen.key?(:help)

      def version? = @chosen.key?(:version)

      def debug? = @chosen.key?(:debug)

      def quiet? = @chosen.key?(:quiet)

      def no_color? = @chosen.key?(:color)

      def directory = @chosen.fetch(:directory, ".")

      def config_files = Array(@chosen[:config])

      def format = @chosen.fetch(:format, "text")

      def force? = @chosen.key?(:force)

      def dry_run? = @chosen.key?(:dry_run)

      def answers = Answers.new(@chosen[:changelog], Array(@chosen[:package]), @chosen.key?(:no_input))

      def beyond(keys) = @chosen.keys - keys
    end
  end
end
