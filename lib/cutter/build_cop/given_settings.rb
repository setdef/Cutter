# frozen_string_literal: true

require_relative "../file_settings"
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
        file.is_a?(UnusableSettings) ? file : file.build_cop || InputSettings.read(env, file.branches)
      end
    end
  end
end
