# frozen_string_literal: true

require_relative "build"
require_relative "hold"
require_relative "release_concerns"

module Cutter
  class DeclaredCall
    def initialize(declared, news, project)
      @declared = declared
      @news = news
      @project = project
    end

    def unread = @declared.problem

    def version
      stated = @declared.version
      case (latest = @news.latest_build(stated)&.version)
      when Build then latest.next_build
      else Build.new(stated, 1)
      end
    end

    def held(tag) = breaking(tag)&.then { Hold.new(it, :notice, concerns: [ReleaseConcerns.release(tag, it)]) }

    def refusal(tag) = unread || breaking(tag) || uncalled(tag)

    private

    def breaking(tag)
      # A breaking entry raises a version's major number, and a build number
      # can't, so Cutter would break the promise its version rules keep.
      entry = @news.changes.find { it.change == :major }
      return unless entry

      "#{@news} lists the breaking entry \"#{entry.first_line}\" under ### #{entry.heading}, and a build number " \
        "can't raise the major number of the version #{@declared} states, so Cutter releases nothing as #{tag}"
    end

    def uncalled(tag)
      called = version
      return if tag.version == called

      "#{@declared} states #{called.stated}, whose next build Cutter would tag #{@project.tag_of(called)}, not #{tag}"
    end
  end
end
