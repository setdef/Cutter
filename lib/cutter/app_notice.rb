# frozen_string_literal: true

require_relative "line_concerns"
require_relative "line_outcome"

module Cutter
  class AppNotice < UnsettledNotice
    def initialize(line, summary, did)
      super(line, summary, LineConcerns.app(line, summary, did))
    end
  end
end
