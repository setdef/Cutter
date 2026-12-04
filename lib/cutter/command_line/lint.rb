# frozen_string_literal: true

require_relative "command"
require_relative "lint_run"

module Cutter
  module CommandLine
    class Lint < Command
      ABOUT = <<~TEXT
        cutter lint checks .config/cutter.yml at the root of the git repository,
        and each changelog it lists, by the rules Cutter's workflows apply to
        them, so that a file it passes is one the workflows can use. Given FILE,
        or --config FILE, it checks that settings file in its place. With no
        settings file, it checks CHANGELOG.md, as the workflows do with their
        inputs' defaults.

        It writes each problem on a line of standard output, FILE: message,
        then a line that counts them, and exits with 1. With no problem, it
        writes a line that names the files it checked.
      TEXT

      def initialize = super("lint [FILE...]", "Check .config/cutter.yml and each changelog it lists", ABOUT, LintRun)
    end
  end
end
