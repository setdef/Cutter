# frozen_string_literal: true

require_relative "version_around"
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

    def kept(contents, commit, version)
      text = contents.file(path, commit)
      KeptManifest.new(self, text) if text && files.all? { it.stated(text) == version }
    end
  end

  # A manifest whose files state the version Cutter looks for, with its
  # text.
  class KeptManifest
    def initialize(manifest, text)
      @manifest = manifest
      @text = text
    end

    def files = @manifest.files

    def locks(tree) = @manifest.locks(@text, tree)
  end

  # A `package.json`, whose package npm locks in the package-lock.json
  # beside it.
  class NpmManifest < FoundManifest
    LOCKFILE = "package-lock.json"

    def locks(_text, tree) = [tree.beside(path, LOCKFILE)].compact.map { { "path" => it, "kind" => LOCKFILE } }
  end

  # A `Cargo.toml` or `pyproject.toml`, whose package Cargo or uv locks in
  # the nearest lockfile at or above it, as a workspace's members are
  # locked in its root's, by the name the manifest gives.
  class WorkspaceManifest < FoundManifest
    def initialize(path, kind, lockfile, below)
      super(path, kind)
      @lockfile = lockfile
      @name = VersionLine.new(below:, before: 'name = "', after: '"', value: VersionAround::NAME)
    end

    def locks(text, tree)
      lock = tree.above(path, @lockfile)
      name = @name.stated(text)
      lock && name ? [{ "path" => lock, "kind" => @lockfile, "name" => name }] : []
    end
  end

  # A gem's gemspec, or its `lib/NAME/version.rb`, each `-` of the name a
  # folder, as `bundle gem` lays out a gem (checked with Bundler 4.0.20,
  # which put `foo-bar`'s version in lib/foo/bar/version.rb). Bundler
  # locks the gem in the Gemfile.lock beside its gemspec.
  class GemManifest < FoundManifest
    LOCKFILE = "Gemfile.lock"
    # The extension of a gemspec's file name.
    GEMSPEC = ".gemspec"

    def locks(_text, tree)
      folder, name = gem
      lock = tree.gem_lock(folder, name, LOCKFILE)
      lock ? [{ "path" => lock, "kind" => LOCKFILE, "name" => name }] : []
    end

    private

    def gem
      return [File.dirname(path), File.basename(path, GEMSPEC)] if path.end_with?(GEMSPEC)

      folder, required = path.delete_suffix("/version.rb").split(%r{(?:\A|/)lib/}, 2)
      [folder.to_s.then { it.empty? ? "." : it }, required.to_s.tr("/", "-")]
    end
  end
end
