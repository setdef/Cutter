# frozen_string_literal: true

module Cutter
  class FoundTree
    def initialize(paths, folder)
      @folder = folder
      @paths = paths.select { it.start_with?(folder) }.to_set
    end

    def named(&) = @paths.select { yield File.basename(it) }

    def at(folder, name) = File.join(folder, name).delete_prefix("./").then { it if @paths.include?(it) }

    def beside(path, name) = at(File.dirname(path), name)

    def gem_lock(folder, name, lockfile) = (at(folder, lockfile) if at(folder, "#{name}.gemspec"))

    def above(path, name)
      # The nearest lockfile at or above the manifest, as Cargo and uv lock
      # a workspace's members in its root's, and no further up than the
      # project's folder.
      folders(File.dirname(path)).lazy.map { "#{it}#{name}" }.find { @paths.include?(it) }
    end

    private

    def folders(folder)
      inner = folder == "." ? "" : "#{folder}/"
      return [inner] if inner.size <= @folder.size

      [inner, *folders(File.dirname(folder))]
    end
  end
end
