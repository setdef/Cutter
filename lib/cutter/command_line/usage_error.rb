# frozen_string_literal: true

require "did_you_mean"
require "optparse"

module Cutter
  module CommandLine
    class UsageError < StandardError
      def self.unknown(word, kind, known)
        guesses = DidYouMean::SpellChecker.new(dictionary: known).correct(word)
        advice = guesses.empty? ? "run cutter help to see the #{kind}s" : "did you mean #{guesses.fetch(0)}?"
        new("unknown #{kind} #{word}; #{advice}")
      end

      def self.of(error, known)
        flag, value = error.args.first.to_s.split("=", 2)
        return new("#{flag} takes no value; leave out =#{value}") if error.is_a?(OptionParser::NeedlessArgument)

        unknown(flag.to_s, "option", known)
      end
    end
  end
end
