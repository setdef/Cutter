# frozen_string_literal: true

module Cutter
  module CommandLine
    class KeptLint
      def initialize(projects, checkout)
        @checkout = checkout
        # What each project keeps, with the keys to where the settings list it.
        @listed = projects.each_with_index.map do |project, at|
          [checkout.kept(project), project.version_files_steps(at)]
        end
        @kept = @listed.map(&:first)
      end

      def problems = [*lacking, *uncovered, *left_out]

      def places = @kept.flat_map(&:places)

      private

      def lacking = @listed.flat_map { |kept, steps| kept.lacking(steps) }.uniq(&:first)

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

      def left_out = @listed.flat_map { |kept, steps| kept.left_out(@checkout).map { [it, steps] } }
    end
  end
end
