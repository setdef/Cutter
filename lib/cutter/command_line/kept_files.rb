# frozen_string_literal: true

require_relative "kept_fault"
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

      def of(entry) = @stated.select { it.declaration.equal?(entry) && it.version }

      def places
        @stated.flat_map { |stated| stated.places.map { KeptPlace.new(stated.path, it, @project.name) } }
      end

      def lacking(steps)
        # Nobody declared a file Cutter finds, so nobody has an entry to
        # put right.
        return [] if @project.unlisted?

        @stated.filter_map { KeptFault.new(it).finding(steps) }
      end
    end
  end
end
