# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"
require_relative "release_concerns"

module Cutter
  module StableConcerns
    # The key of the problem of the branch for the newest stable release.
    KEY = "release stable"
    MOVING = "[Moving `stable`](#{ReleaseConcerns::REFERENCE}#moving-stable)".freeze
    # Each issue's words for what Cutter tried and what to do, with the
    # branch's name as code at each %<shown>s.
    BEHIND = ["Cutter recorded the release, and then tried to move %<shown>s to it, as #{MOVING} says.",
              "Give the release workflow a GitHub App with the `app-id` input and the `app-private-key` secret, put " \
              "right what GitHub refused, or move %<shown>s yourself. Cutter closes this issue once a run finds " \
              "%<shown>s at the highest release."].freeze
    FOREIGN = ["Cutter recorded the release, and left %<shown>s alone: it moves that branch by force, as " \
               "#{MOVING} says, and only from the commit of a release's tag, where Cutter leaves it.",
               "If %<shown>s is for something else, give another name as `stable` in `.config/cutter.yml`, and " \
               "Cutter makes a branch of that name. If it is meant for Cutter, move it to the newest release's tag, " \
               "or delete it. Cutter closes this issue once a run finds the branch at the highest release."].freeze

    def self.behind(name, message) = build(name, message, BEHIND)

    def self.foreign(name, message) = build(name, message, FOREIGN)

    def self.build(name, message, words)
      shown = Issues::Literal.new(name).span
      tried, todo = words.map { format(it, shown:) }
      Issues::Concern.new(key: KEY, title: "Cutter can't move #{shown} to the highest release", happened: [message],
                          tried: tried.to_s, todo: todo.to_s)
    end
    private_class_method :build
  end
end
