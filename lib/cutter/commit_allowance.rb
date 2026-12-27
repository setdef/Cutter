# frozen_string_literal: true

require_relative "record_allowance"
require_relative "settings"
require_relative "unusable_settings"
require_relative "version_allowance"

module Cutter
  class CommitAllowance
    def initialize(env, github, parent)
      @env = env
      @github = github
      @parent = parent
    end

    def of(cutter)
      file = Settings.file(@env, @github)
      case (settings = Settings.from(@env, file))
      when UnusableSettings then settings.problem
      else claimed(cutter, settings, file)
      end
    end

    private

    def claimed(cutter, settings, file)
      version = VersionAllowance.new(@github, @parent, settings.packages, cutter.tags)
      cutter.recorded_tag ? RecordAllowance.of(settings, file, version) : version
    end
  end
end
