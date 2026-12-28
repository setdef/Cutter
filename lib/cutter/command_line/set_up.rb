# frozen_string_literal: true

module Cutter
  module CommandLine
    class SetUp
      NEXT = "Next, give each of your jobs there needs: prepare, and its checkout step " \
             "ref: ${{ needs.prepare.outputs.commit }}. Then run cutter lint.\n"

      def initialize(files, jobs)
        @kept, @written = files.partition(&:there?)
        @jobs = jobs
      end

      def put = @written.each(&:write)

      def tell(view) = view.finish(document, [files, @jobs.request].compact, nexts)

      private

      # @dynamic written
      attr_reader :written

      def document
        { written: written.map(&:name), kept: @kept.map(&:name), workflow: @jobs.workflow, jobs: @jobs.lines }
      end

      def files = [*writings, *@kept.map { "Kept #{it.name}, which is there already.\n" }].join

      def writings = written.map { "Wrote #{it.name}.\n" }

      def nexts = NEXT
    end
  end
end
