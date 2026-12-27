# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "../pypi/wheel"
require_relative "cloned"

module Cutter
  module PyPIAccount
    class Selection
      NONE = "found no name in a pyproject.toml, and no .whl file in dist/ of a project that your files name; build " \
             "the wheels first, or give the project's name: cutter connect pypi NAME"

      def self.given(word) = word.end_with?(".whl") ? built(word) : named(word)

      def self.named(word)
        unless PyPI::Wheel::PROJECT.match?(word)
          raise CommandLine::Refusal, "#{word.inspect} is no name of a PyPI project"
        end

        PyPI::Wheel.normal(word)
      end

      def self.built(path)
        wheel = PyPI::Wheel.new(path)
        fault = wheel.fault
        fault ? raise(CommandLine::Refusal, fault) : wheel.project
      end

      def initialize(words, project)
        @words = words
        @cloned = Cloned.new(project)
      end

      def names
        chosen = @words.empty? ? @cloned.names : @words.map { Selection.given(it) }.uniq
        raise CommandLine::Refusal, NONE if chosen.empty?

        chosen
      end
    end
  end
end
