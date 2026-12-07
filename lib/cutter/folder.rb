# frozen_string_literal: true

module Cutter
  class Folder
    def initialize(path)
      @path = path
    end

    def symlink
      # Each entry is checked before File.file? follows it.
      entries.find { |entry| File.symlink?(File.join(@path, entry)) }
    end

    def paths = @paths ||= entries.select { |entry| File.file?(File.join(@path, entry)) }

    def assets = paths.to_h { |path| [File.basename(path), path_of(path)] }.sort.to_h

    def path_of(entry) = File.join(@path, entry)

    private

    def entries = @entries ||= Dir.glob("**/*", File::FNM_DOTMATCH, base: @path).sort
  end
end
