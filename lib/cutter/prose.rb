# frozen_string_literal: true

module Cutter
  module Prose
    def self.list(items)
      *rest, last = items
      rest.size < 2 ? items.join(" and ") : "#{rest.join(', ')}, and #{last}"
    end
  end
end
