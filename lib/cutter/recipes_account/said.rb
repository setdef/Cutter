# frozen_string_literal: true

require "json"
require_relative "../unpublishable"
require_relative "printed"

module Cutter
  module RecipesAccount
    class Said
      # What gh writes at the end of its line for GitHub's answer 404.
      MISSING = "(HTTP 404)"
      NOTHING = "gh gave no answer; run it again"
      # What gh auth status prints without a login. Of a token that GitHub
      # refuses, it prints that it failed to log in, and how to.
      LOGGED_OUT = "You are not logged in"
      ENDED = "gh didn't answer within %<seconds>s seconds, so cutter ended it; run this again"

      def self.of(texts, program)
        # First, since a stream ends only when the program that writes it does.
        done = program.succeeded?
        out, err = texts.map { it.within(program.grace) }
        new(out.to_s, err.to_s, done, program.ended_after)
      end

      def initialize(out, err, done, ended_after = nil)
        @out = out
        @err = err
        @done = done
        @ended_after = ended_after
      end

      def json
        check
        # GitHub answers some requests with nothing.
        @out.strip.empty? ? {} : JSON.parse(@out)
      rescue JSON::ParserError
        raise Unpublishable, "gh gave an answer that is no JSON", cause: nil
      end

      def done? = @done

      def bytes
        check
        @out.b
      end

      def logged_out? = @err.include?(LOGGED_OUT)

      def found_json = (json unless missing?)

      def check
        raise Unpublishable, reason unless @done
      end

      def reason
        # gh writes GitHub's reason on its line, and more of it on others.
        said = Printed.lines(@err)
        # After gh's words, so that a line of a 404's there answers nothing.
        said << format(ENDED, seconds: @ended_after) if @ended_after
        said.empty? ? NOTHING : said.join("; ")
      end

      private

      def missing? = !@done && reason.end_with?(MISSING)
    end
  end
end
