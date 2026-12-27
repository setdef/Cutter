# frozen_string_literal: true

require_relative "blocked_version"
require_relative "cut_paths"
require_relative "hold"
require_relative "later_tag"
require_relative "tagged"

module Cutter
  class CutCandidate
    def self.previewed(github, preview) = new(github, preview.project, preview.news, preview.tagged)

    def initialize(github, project, news, tagged)
      @github = github
      @project = project
      @news = news
      @tagged = tagged
    end

    # @dynamic tagged
    attr_reader :tagged

    def tag = @tagged.tag

    def behind? = version.behind.any?

    def held(branch_hold, paths)
      # A release whose tag is out is finished, whatever landed since, so that
      # no tag is left without its release.
      published || LaterTag.new(@news, @tagged).problem(@github) || blocked(paths) ||
        (branch_hold.of_release(@project, tag) unless @tagged.made?)
    end

    def unwritable = blocked(CutPaths.new(@github, @news.commit))

    def misplaced?(paths) = version.misplaced(paths) ? true : false

    def blocked(paths) = version.problem(@news.commit) || version.misplaced(paths)

    private

    def version = @version ||= BlockedVersion.new(tag, @project.files_at(@github, @news, tag))

    def published
      Hold.summary("GitHub has published #{tag}, so this run cuts nothing for it.") if @tagged.published?(@github)
    end
  end
end
