# frozen_string_literal: true

require "json"
require_relative "../unpublishable"

module Cutter
  module RecipesAccount
    class Said
      # What gh writes at the end of its line for GitHub's answer 404.
      MISSING = "(HTTP 404)"
      NOTHING = "gh gave no answer; run it again"

      def self.of(texts, done)
        out, err = texts.map { it.value.to_s }
        new(out.to_s, err.to_s, done)
      end

      def initialize(out, err, done)
        @out = out
        @err = err
        @done = done
      end

      def json
        check
        # GitHub answers some requests with nothing.
        @out.strip.empty? ? {} : JSON.parse(@out)
      rescue JSON::ParserError
        raise Unpublishable, "gh gave an answer that is no JSON", cause: nil
      end

      def done? = @done

      def found = (json unless missing?)

      def check
        raise Unpublishable, reason unless @done
      end

      private

      def missing? = !@done && reason.end_with?(MISSING)

      def reason
        # gh writes GitHub's reason on its line, and more of it on others.
        said = @err.split("\n").reject(&:empty?).join("; ")
        said.empty? ? NOTHING : said
      end
    end
  end
end
