# frozen_string_literal: true

require_relative "option_table"
require_relative "table"

module Cutter
  module CommandLine
    class Manual
      ABOUT = <<~TEXT
        cutter writes a project's settings file for Cutter's workflows, and
        checks a project's files by the rules those workflows apply to them,
        on your machine or in your CI, before a push.
      TEXT

      # The first two are the examples of the concise help.
      EXAMPLES = {
        "cutter lint" => "Check a project's settings and changelog",
        "cutter init --dry-run" => "Show the settings it would write",
        "cutter init" => "Write the settings file",
        "cutter lint -C path/to/project" => "Check a project in another folder",
        "cutter lint --format github" => "Annotate each problem in GitHub Actions",
        "cutter lint --config - < cutter.yml" => "Check settings from standard input"
      }.freeze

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
        [ABOUT, usage("COMMAND"), listing("Examples", EXAMPLES), commands,
         options(OptionTable.summary(OptionTable::GLOBAL)), STATUSES, REPORT].join("\n")
      end

      def concise
        [ABOUT, usage("COMMAND"), listing("Examples", EXAMPLES.first(2).to_h), commands,
         "Run cutter --help for every option.\n"].join("\n")
      end

      def page(examples, about, words, lines)
        [listing("Examples", examples), about, usage(words), options(lines), STATUSES].join("\n")
      end

      private

      def listing(heading, rows) = Table.new(heading, rows).to_s

      def usage(words) = "Usage:\n  cutter #{words} [OPTION...]\n"

      def commands = listing("Commands", @topics.to_h { [it.usage, it.summary] })

      def options(lines) = "Options:\n#{lines}"
    end
  end
end
