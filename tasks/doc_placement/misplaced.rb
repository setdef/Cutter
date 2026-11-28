# frozen_string_literal: true

class DocPlacement
  class Misplaced
    # @dynamic path, line
    attr_reader :path, :line

    def initialize(path, line)
      @path = path
      @line = line
    end

    def to_s
      "#{path}:#{line}: RDoc would read this comment as the documentation of the definition below it. " \
        "Write doc comments in the .rbs declarations in sig/."
    end
  end
end
