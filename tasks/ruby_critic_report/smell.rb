# frozen_string_literal: true

class RubyCriticReport
  class Smell
    def initialize(path, entry)
      @path = path
      @entry = entry
    end

    def to_s
      type, context, message = @entry.fetch_values("type", "context", "message")
      "#{@path}:#{line}: #{type} in #{context}: #{message}"
    end

    private

    def line = @entry.fetch("locations").first.fetch("line")
  end
end
