# frozen_string_literal: true

require_relative "../tag_prefix"
require_relative "packages_layout"

module Cutter
  module CommandLine
    class PackageProposal
      def initialize(changelogs, prefixes)
        # A changelog at the root has no folder to name a package by, and
        # in a repository of packages it is usually the repository's own.
        @folders = changelogs.map { File.dirname(it) }.reject { it == "." }
        @prefixes = prefixes
      end

      def layout
        proposed = PackagesLayout.new(@folders.map { [prefix(it), "#{it}/CHANGELOG.md"] })
        proposed if proposed.named?
      end

      private

      def prefix(folder)
        base = File.basename(folder)
        # A prefix the tags have goes with the folder its title names, by its
        # path or by its own name.
        @prefixes.find { [folder, base].include?(TagPrefix.new(it).title) } || "#{shared?(base) ? folder : base}/"
      end

      def shared?(base) = @folders.count { File.basename(it) == base } > 1
    end
  end
end
