# frozen_string_literal: true

require_relative "kept_place"

module Cutter
  module CommandLine
    class KeptFiles
      def initialize(project, stated)
        @project = project
        @stated = stated
      end

      def entries = @project.entries

      def left_out(checkout) = checkout.left_out(@project, @stated.filter_map(&:file))

      def of(entry) = @stated.select { it.entry.equal?(entry) && it.version }

      def places
        @stated.flat_map { |stated| stated.places.map { KeptPlace.new(stated.path, it, @project.name) } }
      end

      def lacking(steps)
        # A file with no entry of its own to name is one the project lists
        # with a path.
        @stated.reject(&:version).map { [it.to_s, it.entry&.steps || steps] }
      end
    end
  end
end
