# frozen_string_literal: true

require_relative "coverage"
require_relative "kept_versions"
require_relative "stated_files"

module Cutter
  class FolderFiles
    def initialize(source, reads, folder)
      @source = source
      @reads = reads
      @folder = folder
    end

    def at(github, news, version)
      own = @source.at(@reads.from(github), news, @folder)
      StatedFiles.new(news.commit) do
        Coverage.new(own.to_a, KeptVersions.new(news, version, own)).to_a
      end
    end
  end
end
