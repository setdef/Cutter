# frozen_string_literal: true

require_relative "entry_count"

module Cutter
  module CommandLine
    class KeptLint
      def initialize(projects, checkout)
        @projects = projects
        @checkout = checkout
        @kept = projects.map { checkout.kept(it) }
      end

      def problems = [*lacking, *uncovered, *left_out]

      def counts
        entries = @kept.flat_map(&:entries).uniq(&:key)
        entries.map { |entry| EntryCount.new(entry, @kept.flat_map { it.of(entry) }) }
      end

      def places = @kept.flat_map(&:places)

      private

      def lacking = @kept.each_with_index.flat_map { |kept, at| kept.lacking(steps(at)) }.uniq(&:first)

      def uncovered
        # An entry that already said why it covers nothing says no more.
        named = lacking.map(&:last)
        counts.flat_map(&:lacking).reject { named.include?(it.last) }
      end

      def steps(at) = @projects.fetch(at).version_files_steps(at)

      def left_out
        @kept.each_with_index.flat_map { |kept, at| kept.left_out(@checkout).map { [it, steps(at)] } }
      end
    end
  end
end
