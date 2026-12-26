# frozen_string_literal: true

module Cutter
  class Claims
    def initialize(stated)
      @stated = stated
    end

    # No place that any file writes.
    NONE = new([])

    def files(path) = on(path).filter_map(&:file)

    def with(others) = [*@stated, *others.reject { it.within?(on(it.path)) }]

    private

    def on(path) = @stated.select { it.path == path }
  end
end
