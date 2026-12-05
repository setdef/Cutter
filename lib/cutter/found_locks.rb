# frozen_string_literal: true

require_relative "version_around"
require_relative "version_line"

module Cutter
  # A manifest whose lockfile, if any, stands beside it under a fixed name,
  # and names no package.
  class LockBeside
    def initialize(lockfile)
      @lockfile = lockfile
    end

    def locks(path, _text, tree) = [tree.beside(path, @lockfile)].compact.map { { "path" => it, "kind" => @lockfile } }
  end

  # A manifest whose package a workspace's lockfile, at or above it, names
  # by the name the manifest gives.
  class LockAbove
    def initialize(lockfile, below)
      @lockfile = lockfile
      @name = VersionLine.new(below:, before: 'name = "', after: '"', value: VersionAround::NAME)
    end

    def locks(path, text, tree)
      lock = tree.above(path, @lockfile)
      name = @name.stated(text)
      lock && name ? [{ "path" => lock, "kind" => @lockfile, "name" => name }] : []
    end
  end

  # A gem's version file, whose gem Bundler locks in the Gemfile.lock
  # beside the gemspec: `NAME.gemspec` itself, or `lib/NAME/version.rb`,
  # each `-` of the name a folder, as `bundle gem` lays a gem out (checked
  # with Bundler 4.0.20, which put `foo-bar`'s in lib/foo/bar/version.rb).
  class GemLock
    LOCKFILE = "Gemfile.lock"

    def locks(path, _text, tree)
      folder, name = gem_of(path)
      lock = tree.at(folder, LOCKFILE) if tree.at(folder, "#{name}.gemspec")
      lock ? [{ "path" => lock, "kind" => LOCKFILE, "name" => name }] : []
    end

    private

    def gem_of(path)
      return [File.dirname(path), File.basename(path, ".gemspec")] if path.end_with?(".gemspec")

      folder, required = path.delete_suffix("/version.rb").split(%r{(?:\A|/)lib/}, 2)
      [folder.to_s.empty? ? "." : folder.to_s, required.to_s.tr("/", "-")]
    end
  end
end
