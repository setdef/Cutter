# frozen_string_literal: true

require_relative "unready"

module Cutter
  module WinGet
    class ListedFiles
      def initialize(manifest)
        @manifest = manifest
      end

      def to_a
        addresses = values("InstallerUrl")
        hashes = values("InstallerSha256")
        raise Unready, "the package's manifest has an address without a hash" unless addresses.size == hashes.size

        [addresses, hashes].transpose
      end

      def replaced
        files = to_a.flat_map { |listed| listed.zip(yield(listed.fetch(0))) }.to_h
        files.empty? ? @manifest : @manifest.gsub(Regexp.union(files.keys), files)
      end

      private

      def values(key) = @manifest.scan(/^[ \t-]*#{key}:[ \t]*["']?([^\s"']+)/).flatten.map(&:to_s)
    end
  end
end
