# frozen_string_literal: true

require "did_you_mean"
require "optparse"
require_relative "formats"
require_relative "option_table"
require_relative "refusal"

module Cutter
  module CommandLine
    class UsageError < Refusal
      def self.unknown(word, kind, known, help = "cutter help")
        guesses = DidYouMean::SpellChecker.new(dictionary: known).correct(word)
        advice = guesses.empty? ? "run #{help} to see the #{kind}s" : "did you mean #{guesses.fetch(0)}?"
        new("unknown #{kind} #{word}; #{advice}")
      end

      def self.foreign(command, word)
        new("#{command} takes no #{word}; run cutter help #{command} to see its options")
      end

      def self.format(command, word, formats)
        return unknown(word, "format", formats, "cutter help #{command}") unless Formats::ALL.key?(word)

        new("#{command} writes #{OptionTable.list(formats)}, not #{word}")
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
