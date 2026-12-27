# frozen_string_literal: true

require_relative "../unpublishable"
require_relative "../version_in_name"

module Cutter
  module Recipes
    class Release
      SHA256 = "sha256:"

      def initialize(repository, tag, files)
        @repository = repository
        @tag = tag
        @files = files
      end

      # @dynamic repository, tag
      attr_reader :repository, :tag

      def version = tag.version

      def names = @files.map(&:name)

      def names_version?(text) = VersionInName.new(version).in?(text)

      def owns?(address)
        # GitHub reads an owner's and a repository's name in any case.
        address.repository.casecmp?(repository) && tag.like?(address.tag)
      end

      def renamed(name, version) = VersionInName.new(version).replaced(name, self.version.to_s)

      def renamed_all(name, versions) = versions.reduce(name) { |current, version| renamed(current, version) }

      def digest(name)
        file = @files.find { it.name == name } or raise Unpublishable, "the release #{tag} has no file #{name}"
        stated = file.digest.to_s
        raise Unpublishable, "GitHub gives no SHA-256 of #{name}" unless stated.start_with?(SHA256)

        stated.delete_prefix(SHA256)
      end
    end
  end
end
