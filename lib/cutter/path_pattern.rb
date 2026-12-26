# frozen_string_literal: true

module Cutter
  class PathPattern
    # The characters File.fnmatch? gives a meaning besides `*`, which stand for
    # themselves here.
    LITERAL = /[\\\[\]?]/
    # A name that starts with a period is matched as any other.
    FLAGS = File::FNM_PATHNAME | File::FNM_DOTMATCH

    def initialize(text)
      # A pattern that ends in `**` matches every file below, as one that ends
      # in `**/*` does.
      @glob = text.gsub(LITERAL) { "\\#{it}" }.sub(%r{(\A|/)\*\*\z}, '\1**/*')
    end

    def to_s = @glob

    def in(paths) = paths.select { File.fnmatch?(@glob, it, FLAGS) }
  end
end
