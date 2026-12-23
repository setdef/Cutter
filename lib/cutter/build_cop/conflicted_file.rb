# frozen_string_literal: true

require_relative "file_versions"

module Cutter
  module BuildCop
    class ConflictedFile
      def self.all(blobs, stages)
        stages.map { it.split("\t", 2) }.group_by(&:last).map do |path, versions|
          new(blobs, path.to_s, versions.map { it.first.to_s.split })
        end
      end

      def initialize(blobs, path, versions)
        @path = path
        @modes = versions.map { it.first.to_s }.uniq
        @versions = FileVersions.new(blobs, versions.to_h { [it.fetch(2), it.fetch(1)] })
      end

      def entry
        return unless @modes.one?

        blob = @versions.reverted
        "#{@modes.first} #{blob}\t#{@path}\0" if blob
      end
    end
  end
end
