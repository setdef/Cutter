# frozen_string_literal: true

require_relative "../settings_text"
require_relative "../unusable_settings"
require_relative "init_answer"
require_relative "layout_choice"
require_relative "repository"
require_relative "settings_target"
require_relative "survey"
require_relative "written_settings"

module Cutter
  module CommandLine
    class InitRun
      def initialize(options, console, build)
        @options = options
        @console = console
        @build = build
        @repository = Repository.new(options.directory, console.trace(options), "init")
      end

      def answer
        target = free(SettingsTarget.chosen(@options, @repository))
        text = checked(written, target)
        target.write(text)
        InitAnswer.new(target.name, text).write(@console.out, @options)
        0
      end

      private

      def free(target)
        name = target.name
        raise Unwritten, "#{name} exists; run cutter lint to check it, or pass --force to write over it" if
          target.taken? && !@options.force?

        target
      end

      def written
        survey = Survey.new(@repository.files, @repository.tags)
        values = LayoutChoice.new(@options, survey, @console).layout.settings
        WrittenSettings.new(values, @build.pin(@console.trace(@options)).schema).text
      end

      def checked(text, target)
        # The workflows' own check, so that init never writes a file they
        # would stop on.
        case (settings = SettingsText.new(text).settings)
        when UnusableSettings then raise Refusal, "can't write #{target.name}: #{settings.problem}"
        else text
        end
      end
    end
  end
end
