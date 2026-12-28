# frozen_string_literal: true

module Cutter
  module CommandLine
    class JobLines
      # Where Cutter's documentation shows the jobs, for a build of Cutter
      # with nothing to pin.
      GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/getting-started.md"

      # The jobs, as docs/getting-started.md shows them, indented to go
      # under `jobs:`, each pinned at `%<pin>s`. The release job's `if:`
      # makes GitHub start it after a job it needs failed, so that Cutter's
      # check of the run runs.
      JOBS = <<~YAML.gsub(/^(?=.)/, "  ").freeze
        cut:
          uses: setdef/Cutter/.github/workflows/cut.yml@%<pin>s
          permissions:
            contents: write

        release:
          needs: [cut]
          if: ${{ !cancelled() }}
          uses: setdef/Cutter/.github/workflows/release.yml@%<pin>s
          permissions:
            contents: write
            actions: write
            issues: write
      YAML

      def initialize(pin)
        @pin = pin
      end

      def lines
        format(JOBS, pin: @pin) if @pin.ref
      end

      def text
        jobs = lines
        return "\nAdd the cut and release jobs to your CI workflow, as #{GUIDE} shows.\n" unless jobs

        "\nAdd these jobs to your CI workflow, under jobs:, with each job that tests in the cut job's needs:, and " \
          "each one that builds or tests in the release job's needs:\n\n#{jobs}"
      end
    end
  end
end
