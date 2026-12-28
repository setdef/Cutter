# frozen_string_literal: true

require_relative "audit"
require_relative "tap"

module Cutter
  module Homebrew
    class Taps
      def self.name(repository) = repository.downcase.sub("/homebrew-", "/")

      def initialize(repositories, brew, folder)
        @repositories = repositories
        @brew = brew
        @folder = folder
      end

      def shelf(repository, project)
        name = Taps.name(repository)
        # Homebrew finds a tap by its place among its folders.
        checkout = @repositories.checkout(repository, File.join(@folder, name.sub("/", "/homebrew-")))
        Tap.new(checkout, Audit.new(@brew, name), @repositories.project(project))
      end
    end
  end
end
