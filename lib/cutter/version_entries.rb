# frozen_string_literal: true

require_relative "key_path"
require_relative "paths_entry"
require_relative "project_entries"

module Cutter
  class VersionEntries
    KEY = "version-files"

    def self.read(mapping, place)
      mapping[KEY].to_a.each_with_index.filter_map do |entry, at|
        PathsEntry.new(entry, place.key(KEY).index(at)) if entry.key?("paths")
      end
    end

    def initialize(values)
      @sole = VersionEntries.read(values, KeyPath.new)
      @packages = values["packages"].to_a.each_with_index.map do |package, at|
        VersionEntries.read(package, KeyPath.new.key("packages").index(at))
      end
    end

    def sole = ProjectEntries.new(@sole)

    def package(at) = ProjectEntries.new(@packages.fetch(at), @packages.flatten)
  end
end
