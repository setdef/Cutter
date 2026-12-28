# frozen_string_literal: true

require_relative "caller_input"
require_relative "printable"

module Cutter
  module CommandLine
    class CutterCall
      # A job's `uses:` that calls one of Cutter's workflows. GitHub reads an
      # owner's and a repository's name in any case.
      USES = %r{\A(?i:setdef/cutter)/\.github/workflows/(?<kind>release|version|build-cop)\.yml@(?<ref>\S+)\z}

      # The inputs of each of Cutter's workflows that .config/cutter.yml
      # holds in their place.
      MOVED = { "release" => %w[changelog packages record-command title release-without-tag],
                "version" => %w[changelog packages], "build-cop" => %w[branches per-push-workflow days] }.freeze

      def self.of(file, id, job)
        found = USES.match(job["uses"].to_s) if job.is_a?(Hash)
        new(file, id, found, job["with"]) if found
      end

      def initialize(file, job, found, with)
        @file = file
        @job = job
        @found = found
        @with = with.is_a?(Hash) ? with : {}
      end

      # @dynamic file, job
      attr_reader :file, :job

      def place = "the #{Printable.name(@job)} job in #{Printable.name(@file)}"

      def release? = kind != "build-cop"

      def ref = @found[:ref].to_s

      def inputs
        # In the order the job gives them, as a person reads the file.
        moved = MOVED.fetch(kind)
        @with.filter_map { |key, value| CallerInput.new(self, key, value) if moved.include?(key) }
      end

      private

      def kind = @found[:kind].to_s
    end
  end
end
