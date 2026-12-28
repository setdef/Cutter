# frozen_string_literal: true

require_relative "../file_settings"
require_relative "../named_trunk"
require_relative "../settings"
require_relative "../unusable_settings"
require_relative "input_settings"

module Cutter
  module BuildCop
    module GivenSettings
      def self.read(env, github)
        # No file says nothing of the build cop, as one with no `build-cop`
        # mapping does, so its inputs stand.
        file = Settings.file(env, github) || Cutter::FileSettings.new({})
        return file if file.is_a?(UnusableSettings)

        guarding(file.build_cop || InputSettings.read(env, file.branches), github)
      end

      def self.guarding(settings, github)
        # A branch that was renamed still has its red runs, and a revert would
        # push it back into being. A project that lists its branches says
        # itself which are there.
        trunk = settings.trunk unless settings.is_a?(UnusableSettings)
        missing = NamedTrunk.new(github, trunk).missing("the build cop reverts nothing") if trunk
        missing ? UnusableSettings.new(missing) : settings
      end
      private_class_method :guarding
    end
  end
end
