# frozen_string_literal: true

require_relative "../settings_text"
require_relative "../unusable_settings"
require_relative "refusal"
require_relative "replaced_settings"

module Cutter
  module CommandLine
    class UsableText
      def initialize(draft, target)
        @draft = draft
        @target = target
      end

      def to_s
        reason = @draft.unwritten
        raise Unwritten, "wrote no #{name}: #{reason}" if reason

        # The workflows' own check, so that init never writes a file they
        # would stop on.
        case (settings = SettingsText.new(text).settings)
        when UnusableSettings then raise Refusal, "can't write #{name}: #{settings.problem}"
        else text
        end
      end

      private

      def name = @target.name

      def text = @text ||= @draft.text(ReplacedSettings.new(@target).others)
    end
  end
end
