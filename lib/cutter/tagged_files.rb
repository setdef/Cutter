# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class TaggedFiles
    def initialize(github, files, tagged)
      @files = StatedFiles.new(github, files, tagged.commit)
      @version = tagged.version.to_s
    end

    def problem
      other = @files.other_than(@version)
      return if other.empty?

      "#{@files} don't all state #{@version}: #{other.join(', ')}; tag the next version on a commit whose version " \
        "files state it"
    end
  end
end
