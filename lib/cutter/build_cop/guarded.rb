# frozen_string_literal: true

module Cutter
  module BuildCop
    class Guarded
      def self.default(names) = "#{names.trunk} release/*"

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
