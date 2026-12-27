# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_tag"
require_relative "unproposed_releases"
require_relative "winget/asked"
require_relative "winget/place"
require_relative "winget/unready"

module Cutter
  class WinGetRelease
    def initialize(prefix, tag, step)
      @prefix = prefix
      @tag = tag
      @version = ReleaseTag.version(tag)
      @step = step
    end

    def key = UnproposedReleases.key(@tag)

    def to_s = @tag

    def propose(proposals, source, &)
      proposal = proposals.of(@prefix)
      offer(proposal, source, &) if proposal
      []
    rescue GitHub::Error, WinGet::Unready
      # Asked: the request has this version, and waits for a person.
      yield if $ERROR_INFO.is_a?(WinGet::Asked)
      [$ERROR_INFO.to_s]
    end

    def moot(releases)
      older(releases.of(@prefix)).map { UnproposedReleases.key(it.tag) }
    rescue GitHub::Error
      # The next release closes them.
      []
    end

    private

    def older(releases) = releases.select { WinGet::Place.new(it.version, @version).superseded? }

    def offer(proposal, source)
      # WinGet gives everybody the highest version, and has no name for
      # another.
      return @step.notice("Cutter doesn't propose the pre-release #{@tag} to WinGet.") if @version.prerelease?

      @step.notice(proposal.make(source.candidate(@tag, @version)))
      # WinGet has this version or a later one, or a request adds it.
      yield
    end
  end
end
