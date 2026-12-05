# frozen_string_literal: true

require_relative "found_manifest"

module Cutter
  module FoundManifests
    # The manifests Cutter looks for, by file name; a gemspec is found by
    # its extension.
    BY_NAME = { "version.rb" => ->(path) { GemManifest.new(path, "version.rb") },
                "package.json" => ->(path) { NpmManifest.new(path, "package.json") },
                "Cargo.toml" => ->(path) { WorkspaceManifest.new(path, "Cargo.toml", "Cargo.lock", "[package]") },
                "pyproject.toml" => ->(path) { WorkspaceManifest.new(path, "pyproject.toml", "uv.lock", "[project]") } }
              .freeze

    def self.named?(name) = BY_NAME.key?(name) || name.end_with?(GemManifest::GEMSPEC)

    def self.at(path)
      name = File.basename(path)
      name.end_with?(GemManifest::GEMSPEC) ? GemManifest.new(path, "gemspec") : BY_NAME.fetch(name).call(path)
    end
  end
end
