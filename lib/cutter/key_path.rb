# frozen_string_literal: true

module Cutter
  class KeyPath
    # A key of these characters reads plainly in a path; any other is quoted,
    # with its control characters escaped, so that it can't end or start a
    # line of a message.
    PLAIN = /\A[\w-]+\z/

    def initialize(parts = [])
      @parts = parts
    end

    def key(name) = KeyPath.new([*@parts, PLAIN.match?(name) ? ".#{name}" : "[#{name.dump}]"])

    def index(at) = KeyPath.new([*@parts, "[#{at}]"])

    def to_s = @parts.empty? ? "it" : @parts.join.delete_prefix(".")
  end
end
