# frozen_string_literal: true

module Cutter
  class PackageFiles
    def initialize(folder, packages, prefix)
      @folder = folder
      @packages = packages
      @prefix = prefix
    end

    # @dynamic prefix
    attr_reader :prefix

    def symlink = @folder.symlink

    def paths
      # A file is a package's as a tag is: by the longest tag prefix its path
      # in the artifact starts with.
      @folder.paths.select { claimant(it) == @prefix }
    end

    def assets = paths.to_h { [File.basename(it), @folder.path_of(it)] }.sort.to_h

    def stray = @folder.paths.find { claimant(it).empty? }

    def any? = !@folder.paths.empty?

    private

    def claimant(path) = @packages.of_tag(path).line_prefix
  end
end
