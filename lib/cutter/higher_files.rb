# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class HigherFiles
    def initialize(files)
      @files = files
    end

    def said(tag, short)
      version = tag.version
      "#{StatedFiles.said(@files)}, higher than #{version}, which this run previews as #{tag}, so Cutter writes " \
        "nothing into the version files at #{short} and releases nothing from #{short} as #{tag}: it lowers only a " \
        "version that it wrote, and never below one that a person wrote. To release #{tag}, write #{version} there"
    end
  end
end
