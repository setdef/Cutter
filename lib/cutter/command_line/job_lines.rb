# frozen_string_literal: true

require_relative "printable"

module Cutter
  module CommandLine
    class JobLines
      # Where Cutter's documentation shows the jobs, for a build of Cutter
      # with nothing to pin.
      GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/how-to/cutter-init.md"
      # The two jobs, as that page shows them, indented to go under `jobs:`,
      # each pinned at `%<pin>s`.
      JOBS = {
        "prepare" => <<~YAML,
          prepare:
            uses: setdef/Cutter/.github/workflows/prepare.yml@%<pin>s
            permissions:
              contents: write
              actions: read
              issues: write
        YAML
        "release" => <<~YAML
          release:
            needs: [%<needs>s]
            if: ${{ !cancelled() }}
            uses: setdef/Cutter/.github/workflows/release.yml@%<pin>s
            permissions:
              contents: write
              actions: write
              issues: write
        YAML
      }.freeze
      USES = %r{\A(?i:setdef/cutter)/\.github/workflows/(?<kind>prepare|release)\.yml@\S+\z}

      def self.kind(job) = USES.match(job["uses"].to_s)&.[](:kind)

      def initialize(pin, workflow)
        @pin = pin
        @workflow = workflow&.name
        @jobs = workflow ? workflow.jobs : {}
      end

      # @dynamic workflow
      attr_reader :workflow

      def missing = JOBS.keys - @jobs.values.map { JobLines.kind(it) }

      def lines
        return unless @pin.ref

        text = missing.map { format(JOBS.fetch(it), pin: @pin, needs:) }.join("\n")
        text.gsub(/^(?=.)/, "  ") unless text.empty?
      end

      def request
        # What asks a person to add the jobs that aren't there.
        return if missing.empty?

        shown = lines
        return "Add #{these} to #{place}:\n\n#{shown}" if shown

        "Add the jobs #{missing.join(' and ')} to #{place}, as #{GUIDE} shows.\n"
      end

      private

      def these = missing.one? ? "this job" : "these jobs"

      def place
        file = @workflow
        file ? "#{Printable.name(file)}, which runs your tests" : "the workflow that runs your tests"
      end

      def needs
        # Every other job, so that none is still running when the release job
        # looks at the run.
        own = @jobs.reject { |_, job| JobLines.kind(job) }.keys
        ["prepare", *(own.empty? ? ["test"] : own)].join(", ")
      end
    end
  end
end
