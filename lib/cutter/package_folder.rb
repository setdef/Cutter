# frozen_string_literal: true

module Cutter
  class PackageFolder
    def initialize(project)
      @prefix = project.line_prefix
      @changelog = project.changelog
      @folder = File.dirname(@changelog).then { it == "." ? "" : "#{it}/" }
    end

    # @dynamic prefix
    attr_reader :prefix

    def depth_of(path)
      return Float::INFINITY if path == @changelog

      path.start_with?(@folder) ? @folder.size : -1
    end
  end
end
