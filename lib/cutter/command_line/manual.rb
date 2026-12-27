# frozen_string_literal: true

require_relative "links"
require_relative "option_table"
require_relative "table"

module Cutter
  module CommandLine
    class Manual
      ABOUT = <<~TEXT
        cutter writes a project's settings file for Cutter's workflows, and
        checks a project's files by the rules those workflows apply to them,
        on your machine or in your CI, before a push. It also sets up package
        registries to take your releases from those workflows.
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
               would write exists, or would hold nothing, or a package
               that cutter connect couldn't set up
          2    cutter couldn't answer: a mistyped command or option, no git
               repository, a file it can't read or write, or a question it
               couldn't ask
          130  Interrupted
          141  The reader of standard output stopped reading, as head does
      TEXT

      def initialize(topics)
        @topics = topics
      end

      def full
        [ABOUT, usage("COMMAND"), Table.new("Examples", EXAMPLES), commands,
         options(OptionTable.summary(OptionTable::GLOBAL)), STATUSES, documentation(Links::REFERENCE), Links::REPORT].join("\n")
      end

      def concise
        [ABOUT, usage("COMMAND"), Table.new("Examples", EXAMPLES.first(2).to_h), commands,
         "Run cutter --help for every option.\n"].join("\n")
      end

      def page(guide, words, lines)
        [Table.new("Examples", guide.examples), guide.about, usage(words), options(lines), STATUSES,
         documentation("#{Links::REFERENCE}#cutter-#{words.split.first}")].join("\n")
      end

      private

      def documentation(link) = "Documentation:\n  #{link}\n"

      def usage(words) = "Usage:\n  cutter #{words} [OPTION...]\n"

      def commands = Table.new("Commands", @topics.to_h { [it.usage, it.summary] })

      def options(lines) = "Options:\n#{lines}"
    end
  end
end
