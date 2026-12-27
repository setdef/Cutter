# frozen_string_literal: true

require "digest"

module Cutter
  class VersionLines
    def initialize(github, commit, lines)
      @github = github
      @commit = commit
      @lines = lines.group_by(&:path)
      @contents = {}
    end

    def paths = @lines.keys

    def sha(path) = contents(path)&.then { VersionLines.blob(it) }

    def contents(path) = @contents.fetch(path) { |name| @contents[name] = rewritten(name) }

    def self.blob(bytes)
      # git names a file's contents by this hash, which GitHub lists in a
      # tree.
      Digest::SHA1.hexdigest("blob #{bytes.bytesize}\0#{bytes}")
    end

    def self.written(lines, bytes)
      lines.reduce(bytes) { |text, line| line.written(text) }.b if lines.all? { it.raises?(bytes) }
    end

    private

    def rewritten(path)
      # The bytes, so that a file that isn't UTF-8 stays as it is.
      lines = @lines.fetch(path) { return }
      bytes = @github.bytes(path, @commit)
      VersionLines.written(lines, bytes) if bytes
    end
  end
end
