# frozen_string_literal: true

require_relative "packages"
require_relative "tagged"

module Cutter
  class RecordedRelease
    # A run for a tag records its tag, and a run for a branch the release
    # that its release step found unfinished.
    TAG_RUN = %w[GITHUB_REF_NAME GITHUB_SHA].freeze
    BRANCH_RUN = %w[CUTTER_RECORD_TAG CUTTER_RECORD_COMMIT].freeze

    def initialize(env)
      @env = env
    end

    def project = Packages.from(@env).of_tag(name)

    def tag = project.tag(name)

    def tagged = Tagged.new(tag, named.last)

    private

    def name = named.first

    def named = (@env.fetch("GITHUB_REF_TYPE") == "tag" ? TAG_RUN : BRANCH_RUN).map { @env.fetch(it) }
  end
end
