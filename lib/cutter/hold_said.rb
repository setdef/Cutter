# frozen_string_literal: true

require_relative "hold"
require_relative "settings_file"
require_relative "unusable_settings"

module Cutter
  class HoldSaid
    def initialize(tip, tag)
      @tip = tip
      @tag = tag
    end

    def gone = Hold.notice("GitHub has no branch #{@tip.branch} any more, #{unreleased}")

    def setting
      case (settings = @tip.settings)
      when UnusableSettings then unreadable(settings.problem)
      else set unless settings.release_without_tag?
      end
    end

    def reverted(revert, commit)
      short = revert.short
      Hold.notice("#{short} on #{@tip.branch} reverts #{reverted_said(commit)}, #{unreleased}: the run of #{short}, " \
                  "or of a later commit, releases the other changes when it passes")
    end

    private

    def reverted_said(commit)
      short = commit.short
      short == ran ? short : "#{short}, which #{ran} contains"
    end

    def set
      Hold.notice("release-without-tag is false in #{SettingsFile::PATH} at #{@tip}, #{unreleased}: once a push to " \
                  "#{@tip.branch} sets it to true or takes it out, the run of that commit, or of a later one, " \
                  "releases the changes when it passes")
    end

    def unreadable(problem)
      Hold.warning("#{problem}; Cutter can't tell whether #{@tip.branch} holds its releases, #{unreleased}: put the " \
                   "file right, and the run of that commit, or of a later one, releases the changes when it passes")
    end

    def unreleased = "so Cutter doesn't release #{@tag} from #{ran}"

    def ran = @tip.commit[0, 7].to_s
  end
end
