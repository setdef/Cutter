# frozen_string_literal: true

require_relative "declared_version"
require_relative "version_file"

module Cutter
  class DeclaredLine
    def initialize(declaration)
      @path = declaration.fetch("path")
      @files = VersionFile.declared(declaration)
    end

    def at(github, commit)
      text = github.file(@path, commit)
      DeclaredVersion.new("#{@path} at #{commit[0, 7]}", text && @files.map { it.stated(text) })
    end
  end
end
