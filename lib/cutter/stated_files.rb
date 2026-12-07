# frozen_string_literal: true

require_relative "stated_file"

module Cutter
  class StatedFiles
    def self.read(github, files, commit)
      # One request for each file, asked once.
      new(commit) { files.map { StatedFile.new(it, github.file(it.path, commit)) } }
    end

    def initialize(commit, &reading)
      @commit = commit
      @reading = reading
      @stated = nil
    end

    def files = stated.map(&:file)

    def other_than(version) = stated.reject { it.version == version }

    def versions = stated.map(&:version)

    def ahead_of(version) = stated.select { it.ahead_of?(version) }

    def unreadable = stated.select(&:unreadable?)

    def to_s = "the version files at #{@commit[0, 7]}"

    private

    def stated = @stated ||= @reading.call
  end
end
