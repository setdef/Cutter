# frozen_string_literal: true

module Cutter
  class TaggedFiles
    def initialize(files, tag)
      @files = files
      @version = tag.version.to_s
    end

    def problem
      other = @files.other_than(Version.parse(@version))
      return if other.empty?

      "#{@files} don't all state #{@version}: #{other.join(', ')}; tag the next version on a commit whose version " \
        "files state it"
    end
  end
end
