# frozen_string_literal: true

module Cutter
  module Concealed
    def inspect = "#<#{self.class.name}>"
  end
end
