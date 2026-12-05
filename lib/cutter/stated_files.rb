# frozen_string_literal: true

require_relative "version"

module Cutter
  class StatedFiles
    def initialize(github, files, commit)
      @github = github
      @files = files
      @commit = commit
      @stated = nil
    end

    def files = @files.to_a

    def other_than(version) = stated.reject { it.version == version }

    def versions = stated.map(&:version)

    def stating(version) = stated.select { it.version == version }.map(&:file)

    def ahead_of(version) = stated.select { it.ahead_of?(version) }

    def unreadable = stated.select(&:unreadable?)

    def to_s = "the version files at #{@commit[0, 7]}"

    private

    def stated
      # One request for each file, asked once.
      @stated ||= files.map { StatedFile.new(it, @github.file(it.path, @commit)) }
    end
  end

  class StatedFile
    def initialize(file, text)
      @file = file
      @text = text
    end

    # @dynamic file
    attr_reader :file

    def version = (text = @text) && @file.stated(text)

    def ahead_of?(other)
      # A file that states no readable version stands in for `other` itself,
      # so it is ahead of none.
      (reading || other) > other
    end

    def unreadable? = version ? !reading : false

    def to_s
      path = @file.path
      return "#{path} is not a file" unless @text

      stated = version
      stated ? "#{path} states #{stated}" : "#{path} has no line its declaration describes"
    end

    private

    def reading = (stated = version) && Version.read(stated)
  end
end
