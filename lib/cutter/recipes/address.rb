# frozen_string_literal: true

require "uri"
require_relative "../release_tag"

module Cutter
  module Recipes
    class Address
      # The address of a file of a release on GitHub. A package's tag has a
      # slash, which GitHub writes as %2F, and takes either way.
      FORM = %r{\A(?<folder>https://github\.com/(?<repository>[^/]+/[^/]+)/releases/download/)
                (?<tag>[^\s?\#]+)/(?<file>[^/\s?\#]+)(?<rest>[?\#]\S*)?\z}x

      def self.read(text)
        parts = FORM.match(text)&.named_captures or return
        address = new(parts)
        address if ReleaseTag.find(address.tag)
      end

      def initialize(parts)
        @parts = parts
      end

      def repository = part("repository")

      def tag = URI.decode_uri_component(part("tag"))

      def version = ReleaseTag.version(tag)

      def at(release) = [part("folder"), spelled(release.tag.to_s), "/", file_of(release), part("rest")].join

      def digest(release) = release.digest(file_of(release))

      private

      def part(name) = @parts[name].to_s

      def file_of(release) = release.renamed(part("file"), version)

      def spelled(other) = part("tag").match?(/%2F/i) ? other.gsub("/", "%2F") : other
    end
  end
end
