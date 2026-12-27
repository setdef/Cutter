# frozen_string_literal: true

require_relative "description"

module Cutter
  module Homebrew
    class Heading
      def initialize(name, project)
        @name = name
        @project = project
      end

      def lines(downloads)
        ["class #{constant} < Formula", %(desc "#{description}"), %(homepage "#{@project.page}"),
         *downloads.first, *license]
      end

      private

      def license = [@project.license].compact.map { %(license "#{it}") }

      def constant
        # Homebrew looks for the class that the file's name gives.
        @name.split(/[-_.]/).map(&:capitalize).join.tr("+", "x")
      end

      def description
        given = Description.new(@project.description, @name).to_s
        given.empty? ? "Program from #{@project.name}" : given
      end
    end
  end
end
