# frozen_string_literal: true

module Cutter
  module BuildCop
    class Verbatim
      MARKDOWN = /[\\`*_\[\]<>&|~#@:]/

      def initialize(text)
        @text = text
      end

      def on_a_line = @text.gsub(/[[:cntrl:]\p{Z}]+/, " ").strip

      def to_s = on_a_line.gsub(MARKDOWN) { "\\#{it}" }
    end
  end
end
