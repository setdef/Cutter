# frozen_string_literal: true

require "uri"

module Cutter
  module Issues
    class Marker
      # The first line of the body of each issue Cutter files: a comment,
      # which GitHub shows on no page, that names the problem.
      FORM = /\A<!-- cutter-issue (\S+) -->/

      def self.read(body) = body.to_s[FORM, 1]

      def initialize(key)
        # Encoded, a name from the calling repository holds no `>` or space
        # to end the comment or the key.
        @key = URI.encode_www_form_component(key)
      end

      def to_s = @key

      def line = "<!-- cutter-issue #{@key} -->"
    end
  end
end
