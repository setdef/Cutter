# frozen_string_literal: true

require_relative "stated_file"

module Cutter
  class Coverage
    def initialize(own, kept)
      @own = own
      @kept = kept
    end

    def to_a = [*@own, *pins]

    private

    def pins = @own.flat_map { it.pins(@kept, claimed(it.path)) }.select(&:version)

    def claimed(path)
      # A project's own declaration of a line is the one that writes it.
      @own.map(&:file).select { it.path == path }
    end
  end
end
