# frozen_string_literal: true

require_relative "found_manifest"

module Cutter
  module FoundManifests
    # The manifests Cutter looks for, by file name, of the kinds it ships;
    # a gemspec is found by its extension.
    BY_NAME = { "version.rb" => ->(path) { GemManifest.new(path, "version.rb") },
                "package.json" => ->(path) { NpmManifest.new(path) },
                "Cargo.toml" => ->(path) { WorkspaceManifest.new(path, "Cargo.toml", "Cargo.lock", "[package]") },
                "pyproject.toml" => ->(path) { WorkspaceManifest.new(path, "pyproject.toml", "uv.lock", "[project]") } }
              .freeze
    # The most manifests Cutter reads at a commit, a request each, so that a
    # repository of many, such as one that keeps example projects, costs no
    # more; with more, it finds none.
    MOST = 100

    def self.in(tree)
      manifests = tree.under.filter_map { at(it) }
      manifests.size > MOST ? [] : manifests
    end

    def self.at(path)
      name = File.basename(path)
      return GemManifest.new(path, "gemspec") if name.end_with?(GemManifest::GEMSPEC)

      BY_NAME[name]&.call(path)
    end
  end
end
