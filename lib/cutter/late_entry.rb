# frozen_string_literal: true

module Cutter
  class LateEntry
    # @dynamic entry
    attr_reader :entry

    def initialize(entry, tag)
      @entry = entry
      @tag = tag
    end

    def gained?(earlier, later) = @entry.text.then { later.count(it) > earlier.count(it) }

    def place = "## [#{@tag.version}]"

    def counted(changelog)
      "Cutter counts #{self} in #{changelog} as new, since #{@tag} didn't list it and a commit that changed more " \
        "than documentation added it"
    end

    def unlisted(path)
      "#{path} lists #{self}, which #{@tag} didn't list, and no commit that changed more than documentation added " \
        "it, so Cutter releases nothing for it"
    end

    def to_s = "\"#{@entry.first_line}\" under #{place}"
  end
end
