# frozen_string_literal: true

module Cutter
  module CommandLine
    class EntryCount
      def initialize(entry, files)
        @entry = entry
        @places = files.sum { it.places.size }
        @files = files.map(&:path).uniq.size
      end

      def lacking
        return [] unless @places.zero?

        [["#{@entry} covers no place that states a version Cutter changes: #{@entry.sought}", @entry.steps]]
      end

      def to_h = { entry: @entry.key, pattern: @entry.pattern, places: @places, files: @files }

      def to_s = "#{@entry} covers #{Report.count(@places, 'place')} in #{Report.count(@files, 'file')}."
    end
  end
end
