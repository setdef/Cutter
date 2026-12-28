# frozen_string_literal: true

require_relative "command"
require_relative "guide"
require_relative "lint_run"
require_relative "takes"

module Cutter
  module CommandLine
    class Lint < Command
      ABOUT = <<~TEXT
        cutter lint checks a project by the rules that Cutter's workflows
        apply, before you push. It checks:

          .config/cutter.yml, or each FILE in its place
          each changelog's ## [Unreleased] section
          each file and line that version-files lists
          the workflow with Cutter's jobs, for a checkout step that lacks
          Cutter's commit, a job that the release doesn't wait for, and
          pins of Cutter that differ

        It writes a line for each problem, as FILE:LINE:COLUMN: message, and
        exits with 1 when it finds one. With --places, it also lists each line
        where Cutter will write the next version number, those that it finds
        by itself included.
      TEXT

      EXAMPLES = {
        "cutter lint" => "Check this project",
        "cutter lint -C path/to/project" => "Check a project in another folder",
        "cutter lint --places" => "List each line with your version number",
        "cutter lint --format github" => "Annotate each problem in GitHub Actions",
        "cutter lint --config - < cutter.yml" => "Check settings from standard input"
      }.freeze

      def initialize
        super("lint [FILE...]", Guide.new("Check a project before you push", ABOUT, EXAMPLES),
              LintRun.method(:new), Takes.new(%i[places config]))
      end
    end
  end
end
