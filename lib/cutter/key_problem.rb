# frozen_string_literal: true

module Cutter
  class KeyProblem
    def initialize(path, words)
      @path = path
      @words = words
    end

    # @dynamic path
    attr_reader :path

    def to_s = "#{@path} #{@words}"
  end
end
