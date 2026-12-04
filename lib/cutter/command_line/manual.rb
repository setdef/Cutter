# frozen_string_literal: true

module Cutter
  module CommandLine
    class Manual
      ABOUT = <<~TEXT
        cutter checks a project's files by the rules Cutter's workflows apply to
        them, on your machine or in your CI, before a push.
      TEXT

      EXAMPLES = <<~TEXT
        Examples:
          cutter lint
          cutter lint -C path/to/project
          cutter lint --format github
          cutter lint --config - < cutter.yml
      TEXT

      STATUSES = <<~TEXT
        Exit status:
          0    No problem
          1    A problem in a file cutter checked
          2    cutter couldn't answer: a mistyped command or option, no git
               repository, or a file it can't read
          130  Interrupted
      TEXT

      ISSUES = "https://github.com/setdef/Cutter/issues"

      REPORT = "Report a problem with cutter at #{ISSUES}.\n".freeze

      def initialize(topics, options)
        @topics = topics
        @options = options
      end

      def full = [ABOUT, usage("COMMAND"), EXAMPLES, commands, options, STATUSES, REPORT].join("\n")

      def concise = [ABOUT, usage("COMMAND"), commands, "Run cutter --help for every option.\n"].join("\n")

      def of(topic) = [topic.about, usage(topic.usage), options, STATUSES].join("\n")

      private

      def usage(words) = "Usage:\n  cutter #{words} [OPTION...]\n"

      def commands
        rows = @topics.to_h { [it.usage, it.summary] }
        width = rows.keys.map(&:size).max.to_i
        "Commands:\n#{rows.map { |usage, summary| "  #{usage.ljust(width)}  #{summary}\n" }.join}"
      end

      def options = "Options:\n#{@options}"
    end
  end
end
