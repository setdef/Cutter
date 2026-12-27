# frozen_string_literal: true

module Cutter
  module Scoop
    class Layout
      # Where Scoop looks for a bucket's manifests, when it is there, and else
      # among all of the bucket's files.
      FOLDER = "bucket"

      def initialize(root)
        @root = root
      end

      def paths = Dir.glob([*folder, "**", "*.json"].join("/"), base: @root).sort

      def home
        # A new bucket gets the folder, and one with manifests beside its
        # other files keeps them there.
        folder || (FOLDER if Dir.glob("*.json", base: @root).empty?)
      end

      private

      def folder = (FOLDER if File.directory?(File.join(@root, FOLDER)))
    end
  end
end
