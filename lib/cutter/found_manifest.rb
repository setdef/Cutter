# frozen_string_literal: true

require_relative "found_tree"
require_relative "gem_place"
require_relative "version_file"
require_relative "version_line"

module Cutter
  class FoundManifest
    def initialize(path, kind)
      @path = path
      @kind = kind
    end

    # @dynamic path
    attr_reader :path

    def files = VersionFile.declared("path" => @path, "kind" => @kind)
  end

  class NpmManifest < FoundManifest
    LOCKFILE = "package-lock.json"

    def initialize(path) = super(path, "package.json")

    def lock(_text, tree) = tree.beside(path, LOCKFILE)&.then { { "path" => it, "kind" => LOCKFILE } }
  end

  class WorkspaceManifest < FoundManifest
    # What Cargo and PyPI take as a package's name: letters, digits, `.`,
    # `_`, and `-`, starting with a letter or digit.
    NAME = /\A[A-Za-z0-9][A-Za-z0-9._-]*\z/

    def initialize(path, kind, lockfile, below)
      super(path, kind)
      @lockfile = lockfile
      @name = VersionLine.new(below:, before: 'name = "', after: '"', value: NAME)
    end

    def lock(text, tree)
      name = @name.stated(text)
      found = tree.above(path, @lockfile)
      { "path" => found, "kind" => @lockfile, "name" => name } if name && found
    end
  end

  class GemManifest < FoundManifest
    def lock(_text, tree) = GemPlace.of(path)&.lock(tree)
  end
end
