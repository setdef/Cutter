# frozen_string_literal: true

require_relative "../unpublishable"
require_relative "release"

module Cutter
  module Recipes
    class Releases
      def initialize(project, files)
        @project = project
        @files = files
      end

      def find(tag)
        found = @files.of(tag.to_s) or raise Unpublishable, "GitHub has no published release of #{tag}"
        Release.new(@project, tag, found)
      end
    end
  end
end
