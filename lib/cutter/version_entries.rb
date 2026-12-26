# frozen_string_literal: true

require_relative "key_path"
require_relative "package_entries"
require_relative "paths_entry"
require_relative "project_entries"
require_relative "shared_entry"

module Cutter
  class VersionEntries
    KEY = "version-files"

    def self.each(mapping, place)
      mapping[KEY].to_a.each_with_index.map { |entry, at| yield entry, place.key(KEY).index(at) }
    end

    def self.own(mapping, place)
      each(mapping, place) { |entry, at| PathsEntry.read(entry, at) if entry.key?("paths") }.compact
    end

    def self.shared(mapping, names)
      each(mapping, KeyPath.new) { |entry, at| SharedEntry.new(entry, at, names) }
    end

    def initialize(values)
      packages = values["packages"].to_a
      place = KeyPath.new.key("packages")
      own = packages.each_with_index.map { |package, at| VersionEntries.own(package, place.index(at)) }
      @values = values
      @packages = PackageEntries.new(own, VersionEntries.shared(values, VersionEntries.names(packages)))
    end

    def self.names(packages) = packages.map { it.fetch("prefix").chomp("/") }

    def sole = ProjectEntries.new(VersionEntries.own(@values, KeyPath.new))

    def package(at) = @packages.package(at)
  end
end
