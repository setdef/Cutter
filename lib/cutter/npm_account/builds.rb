# frozen_string_literal: true

require_relative "../npm/package"
require_relative "../version_spelling"

module Cutter
  module NpmAccount
    class Builds
      def initialize(folder)
        @folder = folder
      end

      def newest
        # A file has its version in its name, so earlier builds stay there.
        versions = packages.to_h { [it, VersionSpelling::SEMVER.read(it.version)] }
        top = versions.values.compact.max
        versions.select { |_, version| version == top }.keys
      end

      private

      def packages = Dir.glob("*.tgz", base: @folder).sort.map { Npm::Package.read(File.join(@folder, it)) }
    end
  end
end
