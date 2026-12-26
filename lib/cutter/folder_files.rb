# frozen_string_literal: true

require_relative "coverage"

module Cutter
  class FolderFiles
    def initialize(source, entries, folder)
      @source = source
      @entries = entries
      @folder = folder
    end

    def at(known) = known.files { covered(known) }

    private

    def covered(known) = coverage(known.stated(@source, @folder).to_a).of(known.texts) { known.kept(it) }

    def coverage(own) = Coverage.new(own, @source.none? ? [] : own, @entries)
  end
end
