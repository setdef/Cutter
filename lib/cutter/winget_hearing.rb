# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "settings"
require_relative "winget/heard"
require_relative "winget/inquiries"

module Cutter
  class WinGetHearing
    def initialize(env, community, releases, jobs)
      @env = env
      @community = community
      @releases = releases
      @jobs = jobs
    end

    def hear(github, turns)
      verdicts = verdicts(Settings.winget(@env, github))
      # A run that goes on hides that its commit passed, so no job runs again
      # while the build cop looks for a commit that broke a branch.
      WinGet::Heard.new(turns.any?(&:busy?) ? verdicts : verdicts.map { it.carried_out(@jobs) })
    rescue GitHub::Error
      WinGet::Unheard.new($ERROR_INFO.to_s)
    end

    private

    def verdicts(enrollment)
      inquiries = WinGet::Inquiries.new(@community, enrollment.account, @jobs.now)
      enrollment.packages.flat_map { |prefix, id| inquiries.verdicts(id, @releases.of(prefix)) }
    end
  end
end
