# frozen_string_literal: true

require_relative "option_table"

module Cutter
  module CommandLine
    class Manual
      ABOUT = <<~TEXT
        cutter writes a project's settings file for Cutter's workflows, and
        checks a project's files by the rules those workflows apply to them,
        on your machine or in your CI, before a push.
      TEXT

      EXAMPLES = <<~TEXT
        Examples:
          cutter init
          cutter init --dry-run
          cutter lint
          cutter lint -C path/to/project
          cutter lint --format github
          cutter lint --config - < cutter.yml
      TEXT

      STATUSES = <<~TEXT
        Exit status:
          0    No problem
          1    A problem in a file cutter checked, or a file cutter init
               would write exists, or would hold nothing
          2    cutter couldn't answer: a mistyped command or option, no git
               repository, a file it can't read or write, or a question it
               couldn't ask
          130  Interrupted
          141  The reader of standard output stopped reading, as head does
      TEXT

      # GitHub Issues are open to the project's collaborators only.
      FORUM = "https://forum.setdef.com/c/cutter"

      REPORT = "Ask questions and report problems on the Cutter forum:\n  #{FORUM}\n".freeze

      def initialize(topics)
        @topics = topics
      end

      def full
        [ABOUT, usage("COMMAND"), EXAMPLES, commands, options(OptionTable.summary(OptionTable::GLOBAL)), STATUSES,
         REPORT].join("\n")
      end

      def concise = [ABOUT, usage("COMMAND"), commands, "Run cutter --help for every option.\n"].join("\n")

      def page(about, words, lines) = [about, usage(words), options(lines), STATUSES].join("\n")

      private

      def usage(words) = "Usage:\n  cutter #{words} [OPTION...]\n"

      def commands
        rows = @topics.to_h { [it.usage, it.summary] }
        width = rows.keys.map(&:size).max.to_i
        "Commands:\n#{rows.map { |usage, summary| "  #{usage.ljust(width)}  #{summary}\n" }.join}"
      end

      def options(lines) = "Options:\n#{lines}"
    end
  end
end
