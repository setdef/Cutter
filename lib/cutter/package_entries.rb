# frozen_string_literal: true

require_relative "project_entries"
require_relative "shared_entry"

module Cutter
  class PackageEntries
    def initialize(own, shared)
      # What each package lists itself, then what every package shares.
      @packages = own.each_with_index.map { |entries, at| [*entries, *shared.map { it.package(at) }] }
    end

    def package(at) = ProjectEntries.new(@packages.fetch(at), @packages.flatten)
  end
end
