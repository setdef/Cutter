# frozen_string_literal: true

module Cutter
  module CommandLine
    class KeptLint
      def initialize(projects, checkout)
        @projects = projects
        @checkout = checkout
        @kept = projects.map { checkout.kept(it) }
      end

      def problems = [*lacking, *uncovered, *left_out]

      def places = @kept.flat_map(&:places)

      private

      def lacking = @kept.each_with_index.flat_map { |kept, at| kept.lacking(steps(at)) }.uniq(&:first)

      def uncovered
        # An entry that already said why it covers nothing says no more.
        named = lacking.map(&:last)
        idle.reject { named.include?(it.steps) }.map do |entry|
          ["#{entry} covers no place that states a version Cutter changes: #{entry.sought}", entry.steps]
        end
      end

      def idle
        # An entry that every package shares may cover places of one alone.
        @kept.flat_map(&:entries).uniq(&:key).select { files_of(it).all? { |file| file.places.empty? } }
      end

      def files_of(entry) = @kept.flat_map { it.of(entry) }

      def steps(at) = @projects.fetch(at).version_files_steps(at)

      def left_out
        @kept.each_with_index.flat_map { |kept, at| kept.left_out(@checkout).map { [it, steps(at)] } }
      end
    end
  end
end
