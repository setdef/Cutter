# frozen_string_literal: true

require_relative "tap"

module Cutter
  module Homebrew
    class Taps
      def self.name(repository) = repository.downcase.sub("/homebrew-", "/")

      def initialize(repositories, audits, folder)
        @repositories = repositories
        # What checks the formulas of a tap, by its name.
        @audits = audits
        @folder = folder
      end

      def shelf(repository, project)
        name = Taps.name(repository)
        # Homebrew finds a tap by its place among its folders.
        checkout = @repositories.checkout(repository, File.join(@folder, name.sub("/", "/homebrew-")))
        Tap.new(checkout, @audits.call(name), @repositories.project(project))
      end
    end
  end
end
