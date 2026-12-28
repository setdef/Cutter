# frozen_string_literal: true

require_relative "build"
require_relative "command"
require_relative "guide"
require_relative "init_run"
require_relative "takes"

module Cutter
  module CommandLine
    class Init < Command
      ABOUT = <<~TEXT
        cutter init writes .config/cutter.yml at the root of the git
        repository, for a project that has none, with each setting in which
        the project differs from the defaults of Cutter's workflows. It
        writes no other file. With --config FILE, it writes FILE instead.

        It reads which changelogs git tracks, and the repository's tags. When
        it finds several changelogs, or tags with a prefix, it asks on a
        terminal whether the repository releases one project or packages
        apart. --changelog and --package answer instead, and with --no-input
        it asks nothing, and fails when it needs an answer.

        When your mainline branch isn't called trunk, and the clone's
        branches leave one answer, it writes the name as trunk.

        It reads each workflow in .github/workflows, and moves the inputs of
        Cutter's workflows that the file replaces into it, then lists each
        input to delete. When an input can't move, as an expression can't,
        it keeps every input Cutter reads with it, and lists them to keep.
        For a project whose workflows call none of Cutter's, it shows the
        jobs to add to its CI workflow, pinned at the commit of Cutter it
        was built from. It changes no workflow.

        It writes nothing over a file that exists, and exits with 1, unless
        given --force. With --dry-run, it shows the file it would write, and
        writes nothing.
      TEXT

      EXAMPLES = {
        "cutter init --dry-run" => "Show the file it would write, and write nothing",
        "cutter init" => "Write .config/cutter.yml",
        "cutter init --changelog CHANGELOG.md" => "Answer for one project, and ask nothing",
        "cutter init --force --dry-run" => "Show what --force would write"
      }.freeze

      # The formats init writes its answer in.
      FORMATS = %w[text json].freeze

      # The options init takes beyond the global ones.
      OPTIONS = %i[force dry_run changelog package no_input].freeze

      def initialize(build = Build.new)
        super("init", Guide.new("Write .config/cutter.yml for a project that has none", ABOUT, EXAMPLES),
              InitRun.for(build), Takes.new(OPTIONS, FORMATS))
      end
    end
  end
end
