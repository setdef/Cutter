# frozen_string_literal: true

module Cutter
  class KeyPath
    # A key of these characters reads plainly in a path; any other is quoted,
    # with its control characters escaped, so that it can't end or start a
    # line of a message.
    PLAIN = /\A[\w-]+\z/

    # Far longer than any setting's name, so only a key that is no setting
    # is cut, and a message can't carry most of a 64 KiB file.
    LONGEST = 64

    def initialize(parts = [])
      @parts = parts
    end

    def self.part(name)
      cut = name[0, LONGEST].to_s
      return "[#{cut.dump}...]" unless cut == name

      PLAIN.match?(name) ? ".#{name}" : "[#{name.dump}]"
    end

    def key(name) = KeyPath.new([*@parts, KeyPath.part(name)])

    def index(at) = KeyPath.new([*@parts, "[#{at}]"])

    def to_s = @parts.empty? ? "it" : @parts.join.delete_prefix(".")
  end
end
