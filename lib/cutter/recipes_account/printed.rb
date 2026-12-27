# frozen_string_literal: true

require_relative "../command_line/printable"

module Cutter
  module RecipesAccount
    module Printed
      # GitHub's formats of a token, a password in an address, and what an
      # Authorization header has. A wrapper around gh may print any of them.
      SECRET = %r{\b(?:gh[pousr]|github_pat)_[\w.-]+|(?<=://)[^/\s]+(?=@)|(?<=(?i:authorization):).+}
      HIDDEN = "[secret]"

      def self.lines(text)
        # A Windows program may print in a code page that is no UTF-8.
        kept = text.scrub.split("\n").map(&:strip).reject(&:empty?)
        kept.map { CommandLine::Printable.text(it.gsub(SECRET, HIDDEN)) }
      end
    end
  end
end
