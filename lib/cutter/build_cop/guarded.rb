# frozen_string_literal: true

module Cutter
  module BuildCop
    class Guarded
      def self.default(settings)
        # `release/*` stands in a repository of packages too, for the branches
        # it had before it had packages.
        prefixes = ["", *settings.packages.to_a.map(&:line_prefix)].uniq
        [settings.branches.trunk, *prefixes.map { "#{it}release/*" }].join(" ")
      end

      def initialize(patterns)
        @patterns = patterns.split
      end

      def include?(branch)
        # File::FNM_PATHNAME keeps `*` from matching `/`, as the `branches`
        # input says.
        @patterns.any? { File.fnmatch?(it, branch, File::FNM_PATHNAME) }
      end

      def to_s = @patterns.join(" ")
    end
  end
end
