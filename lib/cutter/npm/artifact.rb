# frozen_string_literal: true

require_relative "../built_files"
require_relative "package"

module Cutter
  module Npm
    class Artifact
      def initialize(name, folder)
        @files = BuiltFiles.new(name, folder, ".tgz")
      end

      def to_s = @files.to_s

      def packages(prefix) = @files.of(prefix) { Package.read(it) }
    end
  end
end
