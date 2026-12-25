# frozen_string_literal: true

module Cutter
  class PathGems
    SECTION = /\APATH\n/
    REMOTE = /^  remote: (.*)$/
    BETWEEN_SECTIONS = /\n{2,}/

    def initialize(lockfile, text)
      @folder = File.dirname(lockfile)
      @text = text
    end

    def section(gem)
      spec = /^    #{Regexp.escape(gem.name)} \(/
      sections.find { at?(it, gem.root) && spec.match?(it) }
    end

    private

    def sections
      # Git on Windows checks a lockfile out with CRLF line ends.
      @text.delete("\r").split(BETWEEN_SECTIONS).grep(SECTION)
    end

    def at?(section, root)
      # A remote is a path from the lockfile's folder, so both are read as
      # paths below one folder that stands for the repository's root.
      File.expand_path(File.join(@folder, section[REMOTE, 1].to_s), "/") == File.expand_path(root, "/")
    end
  end
end
