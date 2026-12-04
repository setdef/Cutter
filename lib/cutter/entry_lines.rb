# frozen_string_literal: true

module Cutter
  class EntryLines
    def initialize(entries)
      @texts = []
      @places = []
      # @type var heading: String?
      heading = nil
      entries.each_with_index do |entry, at|
        name = entry.heading
        lay(["", "### #{name}", ""], nil) unless name == heading
        heading = name
        lay(entry.to_s.lines(chomp: true), at)
      end
      lay([""], nil)
    end

    # @dynamic texts
    attr_reader :texts

    def size = @texts.size

    def places(range) = @places[range].to_a.filter_map { it }.uniq

    private

    def lay(texts, place)
      @texts.concat(texts)
      @places.concat([place] * texts.size)
    end
  end
end
