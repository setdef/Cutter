# frozen_string_literal: true

module Cutter
  module CommandLine
    class JobLines
      # Where Cutter's documentation shows the jobs, for a build of Cutter
      # with no commit to pin.
      GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/getting-started.md"

      # The jobs, as docs/getting-started.md shows them, indented to go
      # under `jobs:`, each pinned at `%<pin>s`. The release job's `if:`
      # makes GitHub start it after a job it needs failed, so that Cutter's
      # check of the run runs.
      JOBS = <<~YAML.gsub(/^(?=.)/, "  ").freeze
        version:
          uses: setdef/Cutter/.github/workflows/version.yml@%<pin>s
          permissions:
            contents: read

        release:
          needs: [version]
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
        commit = @pin.commit
        format(JOBS, pin: "#{commit} # #{@pin.label}") if commit
      end

      def text
        jobs = lines
        return "\nAdd the version and release jobs to your CI workflow, as #{GUIDE} shows.\n" unless jobs

        "\nAdd these jobs to your CI workflow, under jobs:, with each job that builds or tests in the release job's " \
          "needs:\n\n#{jobs}"
      end
    end
  end
end
