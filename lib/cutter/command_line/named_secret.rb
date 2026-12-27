# frozen_string_literal: true

require_relative "refusal"

module Cutter
  module CommandLine
    class NamedSecret
      # The value of a job's secret that names one of the repository's.
      FORM = /\A\$\{\{\s*secrets\.(?<name>[A-Za-z_]\w*)\s*\}\}\z/

      def initialize(job, key, usual)
        @job = job
        @key = key
        @usual = usual
      end

      def name = FORM.match(@job.given("secrets", @key))&.[](:name) || raise(Refusal, missing)

      private

      def missing
        "the job in #{@job.place} passes no secret of yours as #{@key}; give it #{@key}: ${{ secrets.#{@usual} }} " \
          "under secrets:, and run this again"
      end
    end
  end
end
