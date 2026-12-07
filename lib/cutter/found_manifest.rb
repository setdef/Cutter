# frozen_string_literal: true

require_relative "found_tree"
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
    LOCKFILE = "Gemfile.lock"
    # Where `bundle gem` puts a gem's version: lib/NAME/version.rb, below
    # the gem's root, each `-` of the name a folder (checked with Bundler
    # 4.0.20, which put `invoice-tools`'s in lib/invoice/tools/version.rb).
    VERSION_RB = %r{\A(?:(.*)/)?lib/(.+)/version\.rb\z}
    # The extension of a gemspec's file name.
    GEMSPEC = ".gemspec"

    def lock(_text, tree)
      root = self.root
      found = root && tree.at(root, LOCKFILE)
      { "path" => found, "kind" => LOCKFILE, "name" => name } if found
    end

    private

    def gemspec? = path.end_with?(GEMSPEC)

    def root = gemspec? ? FoundTree.parent(path) : VERSION_RB.match(path)&.then { it[1].to_s }

    def name = gemspec? ? File.basename(path, GEMSPEC) : VERSION_RB.match(path).to_a.last.to_s.tr("/", "-")
  end
end
