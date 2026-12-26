# frozen_string_literal: true

module Cutter
  class FoundTree
    def initialize(paths, folder)
      @paths = paths.to_set
      @folder = folder
    end

    def under = @paths.select { @folder.empty? || it.start_with?("#{@folder}/") }

    def named(name) = @paths.select { File.basename(it) == name }

    def at(folder, name) = FoundTree.join(folder, name).then { it if @paths.include?(it) }

    def beside(path, name) = at(FoundTree.parent(path), name)

    def above(path, name)
      # Up to the repository's root, past the project's folder, as a Cargo
      # or uv workspace keeps one lockfile at its root for every member.
      folder = FoundTree.parent(path)
      loop do
        found = at(folder, name)
        return found if found || folder.empty?

        folder = FoundTree.parent(folder)
      end
    end

    def self.parent(path) = File.dirname(path).then { it == "." ? "" : it }

    def self.join(folder, name) = folder.empty? ? name : "#{folder}/#{name}"
  end
end
