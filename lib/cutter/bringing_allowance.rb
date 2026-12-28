# frozen_string_literal: true

module Cutter
  class BringingAllowance
    def initialize(record, version)
      @record = record
      @version = version
    end

    def problem = @record.problem

    def for(_change) = self

    def allows?(change, path) = @record.allows?(change, path) || @version.allows?(change, path)

    def kind
      # The tree states another version than the parent's, as a version
      # commit's does.
      @version.kind
    end

    def said = "#{@record.recorded}, writes it into the version files, and changes nothing else"

    def limit = "#{@record.limit} and the version files' lines that state a version, from lower ones"
  end
end
