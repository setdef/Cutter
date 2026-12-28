# frozen_string_literal: true

require_relative "command"
require_relative "guide"
require_relative "lint_run"
require_relative "takes"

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

        For a settings file with version-files, it checks that each file and
        line they list is there, states a version Cutter reads, and says how
        many places each entry with paths covers, by the tags of your clone. With --places, it lists
        every place Cutter keeps in step, those it finds by itself included.

        It writes each problem on a line of standard output, as
        FILE:LINE:COLUMN: message, or FILE: message when it has no place,
        then a line that counts them, and exits with 1. With no problem, it
        writes a line that names the files it checked. With --format json, it
        writes one JSON document of the files and the problems instead, and
        with --format github, each problem as an error annotation of a GitHub
        Actions job.
      TEXT

      EXAMPLES = {
        "cutter lint" => "Check this project's settings file and changelog",
        "cutter lint -C path/to/project" => "Check a project in another folder",
        "cutter lint --places" => "List each place Cutter writes a version in",
        "cutter lint --format github" => "Annotate each problem in GitHub Actions",
        "cutter lint --config - < cutter.yml" => "Check settings from standard input"
      }.freeze

      def initialize
        super("lint [FILE...]", Guide.new("Check .config/cutter.yml and each changelog it lists", ABOUT, EXAMPLES),
              LintRun.method(:new), Takes.new(%i[places]))
      end
    end
  end
end
