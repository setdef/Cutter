# frozen_string_literal: true

module Cutter
  module Recipes
    class ProgramArchives
      def initialize(release, form)
        @release = release
        # The name of an archive, with its program's name in the group
        # `program`.
        @form = form
      end

      def unversioned = matches.reject { versioned?(it) }

      def versioned = matches.find { versioned?(it) }&.[](0)

      private

      def matches = @release.names.filter_map { @form.match(it) }

      def versioned?(match) = @release.names_version?(match[:program].to_s)
    end
  end
end
