# frozen_string_literal: true

module Cutter
  module CommandLine
    class PackageFiles
      def initialize(given, written)
        @given = given
        @written = written
      end

      def to_h
        packages = @written["packages"]
        # A package keeps its version files by its prefix, and one that init
        # no longer writes loses them with its entry.
        written = packages ? @written.merge("packages" => packages.map { kept(it) }) : @written
        written.merge(@given.except("packages"))
      end

      private

      def kept(entry)
        found = @given["packages"].to_a.find { it["prefix"] == entry["prefix"] && it.key?("version-files") }
        found ? entry.merge("version-files" => found.fetch("version-files")) : entry
      end
    end
  end
end
