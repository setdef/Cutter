# frozen_string_literal: true

require_relative "hold"
require_relative "pushed_tag"
require_relative "release_concerns"
require_relative "version"

module Cutter
  class TagStory
    def initialize(env, github)
      @env = env
      @github = github
    end

    def names = [name]

    def commit = @env.fetch("GITHUB_SHA")

    def idle
      return if tag.version == Version::STABLE

      "Cutter doesn't release #{name}, since the only tag that a person pushes for it is 1.0.0's."
    end

    def hold(plans)
      plans.reject(&:published?).filter_map { refused(it.news) }.first
    end

    def unpassed(message) = ReleaseConcerns.release(name, message)

    def branch = tag.branches.trunk

    def goes_on?(released)
      # What waited for 1.0.0 goes on once it is out, with no other push.
      released.any? { it.tag.to_s == name }
    end

    private

    def name = @env.fetch("GITHUB_REF_NAME")

    def tag = @env.settings.packages.of_tag(name).tag(name)

    def refused(news)
      tag = news.tagged.tag
      problem = PushedTag.new(@github, news).problem or return
      message = "#{problem}, so Cutter doesn't release it. Its tag stays, so delete it before you push it again"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.release(tag, message)])
    end
  end
end
