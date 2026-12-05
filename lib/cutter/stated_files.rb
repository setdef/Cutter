# frozen_string_literal: true

module Cutter
  class StatedFiles
    def initialize(github, files, commit)
      @github = github
      @files = files
      @commit = commit
      @stated = nil
    end

    def other_than(version) = stated.reject { it.version == version }

    def versions = stated.map(&:version)

    def to_s = "the version files at #{@commit[0, 7]}"

    private

    def stated
      # One request for each file, asked once.
      @stated ||= @files.map { StatedFile.new(it, @github.file(it.path, @commit)) }
    end
  end

  class StatedFile
    def initialize(file, text)
      @file = file
      @text = text
    end

    def version = (text = @text) && @file.stated(text)

    def to_s
      path = @file.path
      return "#{path} is not a file" unless @text

      stated = version
      stated ? "#{path} states #{stated}" : "#{path} has no line its declaration describes"
    end
  end
end
