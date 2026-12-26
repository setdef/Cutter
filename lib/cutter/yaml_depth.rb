# frozen_string_literal: true

require "psych"

module Cutter
  class YamlDepth < Psych::Handler
    def self.over?(text, most)
      # Throwing from the first level too deep keeps libyaml from reading
      # further into the text.
      catch(:depth) do
        Psych::Parser.new(new(most)).parse(text)
        false
      end
    rescue Psych::SyntaxError
      # `safe_load` stops at the same place, and reports it.
      false
    end

    def initialize(most)
      super()
      @room = most
    end

    def start_mapping(*) = enter

    def start_sequence(*) = enter

    def end_mapping = leave

    def end_sequence = leave

    def end_document(*)
      # `safe_load` reads no document after the first.
      throw(:depth, false)
    end

    private

    def enter
      @room -= 1
      throw(:depth, true) if @room.negative?
    end

    def leave
      @room += 1
    end
  end
end
