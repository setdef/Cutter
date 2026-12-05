# frozen_string_literal: true

module Cutter
  class ByteLines
    def initialize(text)
      # Bytes, so that a file that isn't UTF-8 is read as it is.
      @bytes = text.b
    end

    def to_a
      start = 0
      @bytes.each_line.map { |line| ByteLine.new(line, start).tap { start = it.after } }
    end
  end

  class ByteLine
    def initialize(line, start)
      @line = line
      @start = start
    end

    def content = @line.chomp

    def after = @start + @line.bytesize

    def starts?(text) = @line.start_with?(text)

    def place(around) = around.found(content)&.then { |at, size| [@start + at, size] }
  end
end
