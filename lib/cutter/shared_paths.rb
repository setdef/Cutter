# frozen_string_literal: true

require_relative "named_line"
require_relative "paths_entry"

module Cutter
  class SharedPaths < PathsEntry
    def initialize(declaration, name, shared)
      super(name.in(declaration.fetch("paths")), NamedLine.new(declaration, name), shared.name)
      @shared = shared
    end

    private

    def lacking(texts, _before) = @shared.lacking(texts)
  end
end
