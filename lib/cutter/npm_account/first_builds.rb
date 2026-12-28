# frozen_string_literal: true

module Cutter
  module NpmAccount
    class FirstBuilds
      def initialize(release, repository)
        # The packages of the newest release, which npm gets as first versions.
        @release = release
        @repository = repository
        @missing = []
      end

      def names = @release.packages.map(&:name)

      def named(name) = @release.packages.find { it.name == name }

      def fault(package) = package.held(@missing) || package.unfit(@repository)

      def missed(name)
        # A package that needs one which npm didn't take stays back too.
        @missing << name
      end
    end
  end
end
