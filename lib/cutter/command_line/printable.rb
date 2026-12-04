# frozen_string_literal: true

module Cutter
  module CommandLine
    module Printable
      # Characters a terminal or GitHub's runner acts on instead of showing,
      # such as an escape, which moves the cursor or colors the text after
      # it, and a line break, after which the runner reads a workflow
      # command; or that change how the text around them shows, such as a
      # bidirectional override.
      HIDDEN = /[\p{C}\p{Zl}\p{Zp}]/

      def self.name(text) = text.match?(HIDDEN) ? text.dump : text

      def self.text(text) = text.gsub(HIDDEN) { it.dump[1..-2].to_s }
    end
  end
end
