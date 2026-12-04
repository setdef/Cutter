# frozen_string_literal: true

module Cutter
  module CommandLine
    module Prose
      def self.list(items)
        *rest, last = items
        rest.size < 2 ? items.join(" and ") : "#{rest.join(', ')}, and #{last}"
      end
    end
  end
end
