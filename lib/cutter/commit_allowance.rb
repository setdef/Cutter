# frozen_string_literal: true

require_relative "record_allowance"
require_relative "settings"
require_relative "unusable_settings"
require_relative "version_allowance"

module Cutter
  class CommitAllowance
    # The run of a version commit releases it, and a later release may tag a
    # record commit, when it is the first to pass with the version stated.
    TESTED = "tag-tested-commits-only is true, so a commit that may get a tag has to be tested whole"

    def initialize(env, github, parent)
      @env = env
      @github = github
      @parent = parent
    end

    def of(cutter)
      file = RunSettings.new(@env, @github).in(Settings.file(@env, @github))
      case (settings = Settings.from(@env, file))
      when UnusableSettings then settings.problem
      else claimed(cutter, settings, file)
      end
    end

    private

    def claimed(cutter, settings, file)
      return TESTED if settings.tag_tested_commits_only?

      version = VersionAllowance.new(@github, @parent, settings.packages, cutter.tags)
      cutter.recorded_tag ? RecordAllowance.of(settings, file, version) : version
    end
  end
end
