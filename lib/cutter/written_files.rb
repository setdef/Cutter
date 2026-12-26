# frozen_string_literal: true

require_relative "exact_versions"
require_relative "judged_files"
require_relative "left_places"
require_relative "stated_place"
require_relative "target_versions"

module Cutter
  class WrittenFiles
    def initialize(github, project, news, target)
      @files = ->(also) { project.files_at(github, news, TargetVersions.new(target, also)) }
      @project = project
      @news = news
      @target = target
    end

    def stated(owners)
      plain = @files.call(ExactVersions::NONE)
      raised = StatedPlace.in(plain.to_a).select { it.above?(@target) }
      owners.judging([*left, *raised]) { judged(plain, it) } || plain
    end

    def left_by_cutter(owners)
      # What a tag's tree still states of a version that Cutter wrote.
      owners.judging(left) { |past| past.written(left, @project).select { past.cutters?(it) } }.to_a
    end

    private

    def left = @left ||= LeftPlaces.new(@files, @news, @target).to_a

    def judged(plain, owners)
      written = owners.written(left, @project)
      stated = written.empty? ? plain : @files.call(ExactVersions.new(written.map(&:version)))
      files = stated.to_a
      JudgedFiles.new(@news.commit, files, owners.persons(StatedPlace.in(files), written.map(&:key)))
    end
  end
end
