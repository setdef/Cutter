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
        cutter init sets a project up. It writes .config/cutter.yml, with the
        name of your main branch and your packages, and
        .github/workflows/build-cop.yml, the workflow that takes back a commit
        that breaks trunk. It leaves a file that is there already as it is.

        Then it shows the two jobs to add to the workflow that runs your
        tests, prepare and release, pinned at the release of Cutter that this
        cutter came with.

        It finds that workflow, your main branch, and your packages by
        itself. When it can't tell, it asks on a terminal, and with --no-input
        it stops and says which option answers.
      TEXT

      EXAMPLES = {
        "cutter init --dry-run" => "Show what it would write, and write nothing",
        "cutter init" => "Set up this project",
        "cutter init --workflow test.yml" => "Say which workflow runs your tests",
        "cutter init --changelog CHANGELOG.md" => "Answer for one project, and ask nothing"
      }.freeze

      # The formats init writes its answer in.
      FORMATS = %w[text json].freeze

      # The options init takes beyond the global ones.
      OPTIONS = %i[dry_run workflow changelog package no_input].freeze

      def initialize(build = Build.new)
        super("init", Guide.new("Set up a project", ABOUT, EXAMPLES),
              InitRun.for(build), Takes.new(OPTIONS, FORMATS))
      end
    end
  end
end
