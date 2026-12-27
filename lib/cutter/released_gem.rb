# frozen_string_literal: true

require_relative "gem_file"
require_relative "version_spelling"

module Cutter
  class ReleasedGem
    class Untold
      def summarize(_text) = nil

      def notice(_message) = nil
    end

    UNTOLD = Untold.new

    def initialize(name, version, files)
      @name = name
      @version = version
      @files = files
    end

    # @dynamic name, version
    attr_reader :name, :version

    def without(held) = ReleasedGem.new(name, version, @files.reject { held.include?(it.name) })

    def files = @files.map(&:name)

    def push(files, registry)
      spelled = VersionSpelling::RUBYGEMS.spelled(version)
      @files.filter_map { GemFile.new(it, spelled, UNTOLD).push(files, registry) }
    end
  end
end
