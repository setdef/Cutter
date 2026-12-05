# frozen_string_literal: true

require "did_you_mean"
require "optparse"
require_relative "formats"
require_relative "option_table"
require_relative "refusal"

module Cutter
  module CommandLine
    class UsageError < Refusal
      def self.unknown(word, kind, known)
        new("unknown #{kind} #{word}; #{advice(word, known, "run cutter help to see the #{kind}s")}")
      end

      def self.foreign(command, word)
        new("#{command} takes no #{word}; run cutter help #{command} to see its options")
      end

      def self.format(command, word, formats)
        return new("#{command} writes #{OptionTable.list(formats)}, not #{word}") if Formats::ALL.key?(word)

        new("unknown format #{word}; #{advice(word, formats, "run cutter help #{command} to see the formats")}")
      end

      def self.advice(word, known, otherwise)
        guesses = DidYouMean::SpellChecker.new(dictionary: known).correct(word)
        guesses.empty? ? otherwise : "did you mean #{guesses.fetch(0)}?"
      end

      def self.of(error, known)
        flag, value = error.args.first.to_s.split("=", 2)
        case error
        when OptionParser::MissingArgument then new("#{flag} needs a value after it")
        when OptionParser::NeedlessArgument then new("#{flag} takes no value; leave out =#{value}")
        else unknown(flag.to_s, "option", known)
        end
      end
    end
  end
end
