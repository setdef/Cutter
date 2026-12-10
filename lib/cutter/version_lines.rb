# frozen_string_literal: true

require "digest"
require_relative "commit_texts"

module Cutter
  class VersionLines
    def initialize(github, commit, lines)
      @texts = CommitTexts.new(github, commit)
      @lines = lines
    end

    def sha(path)
      lines = @lines.select { it.path == path }
      text = @texts[path] unless lines.empty?
      VersionLines.rewritten(text, lines)&.then { VersionLines.blob(it) } if text
    end

    def self.rewritten(text, lines)
      lines.reduce(text) { |written, line| line.written(written) } if lines.all? { it.raises?(text) }
    end

    def self.blob(text)
      # git names a file's contents by this hash, which GitHub lists in a
      # tree. The contents endpoint gives text with each byte that isn't
      # UTF-8 replaced, so a file that holds such a byte gets another hash
      # than the commit's, and never passes for a rewrite of its line.
      bytes = text.b
      Digest::SHA1.hexdigest("blob #{bytes.bytesize}\0#{bytes}")
    end
  end
end
