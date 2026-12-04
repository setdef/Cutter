# frozen_string_literal: true

require_relative "backports"
require_relative "packages"

module Cutter
  class InputSettings
    def initialize(env, backports = Backports::NONE)
      @env = env
      @backports = backports
      @packages = nil
    end

    # @dynamic backports
    attr_reader :backports

    def problem = packages.problem

    def packages = @packages ||= Packages.read(packages_text, changelog)

    def title = @env.fetch("CUTTER_TITLE")

    def record_command = @env.fetch("CUTTER_RECORD_COMMAND")

    def release_without_tag? = @env.fetch("CUTTER_RELEASE_WITHOUT_TAG") == "true"

    def recorded = { changelog:, packages: packages_text }

    private

    def changelog = @env.fetch("CUTTER_CHANGELOG")

    def packages_text = @env.fetch("CUTTER_PACKAGES")
  end
end
