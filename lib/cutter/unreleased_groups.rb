# frozen_string_literal: true

require_relative "unreleased_part"

module Cutter
  class UnreleasedGroups
    def self.of(changelog) = new(changelog.groups.map { UnreleasedPart.new(it) })

    def initialize(parts)
      @parts = parts
    end

    def with(changes)
      changes.group_by(&:heading).reduce(UnreleasedGroups.new(@parts)) do |groups, (heading, entries)|
        groups.add(heading, entries)
      end
    end

    def add(heading, entries)
      at = @parts.index { it.under?(heading) }
      UnreleasedGroups.new(at ? extended(at, entries) : inserted(heading, entries))
    end

    def to_a = @parts.map(&:to_a)

    private

    def extended(at, entries) = [*@parts.take(at), @parts.fetch(at).with(entries), *@parts.drop(at + 1)]

    def inserted(heading, entries)
      # A new heading goes before the first one that Keep a Changelog lists
      # after it, so the section keeps that order.
      before = @parts.index { it.after?(heading) } || @parts.size
      @parts.dup.insert(before, UnreleasedPart.titled(heading).with(entries))
    end
  end
end
