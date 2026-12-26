# frozen_string_literal: true

require_relative "key_problem"

module Cutter
  class KeyPath
    # A key of these characters reads plainly in a path; any other is quoted,
    # with its control characters escaped, so that it can't end or start a
    # line of a message.
    PLAIN = /\A[\w-]+\z/

    # Far longer than any setting's name, so only a key that is no setting
    # is cut, and a message can't carry most of a 512 KiB file.
    LONGEST = 64

    def initialize(parts = [], steps = [])
      @parts = parts
      @steps = steps
    end

    # @dynamic steps
    attr_reader :steps

    def self.part(name)
      cut = name[0, LONGEST].to_s
      return "[#{cut.dump}...]" unless cut == name

      PLAIN.match?(name) ? ".#{name}" : "[#{name.dump}]"
    end

    def key(name) = KeyPath.new([*@parts, KeyPath.part(name)], [*@steps, name])

    def index(at) = KeyPath.new([*@parts, "[#{at}]"], [*@steps, at])

    def problem(words) = KeyProblem.new(self, words)

    def to_s = @parts.empty? ? "it" : @parts.join.delete_prefix(".")
  end
end
