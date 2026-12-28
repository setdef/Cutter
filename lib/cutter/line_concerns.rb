# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"
require_relative "release_concerns"

module Cutter
  module LineConcerns
    GUIDE = "[Release a fix for an older version]" \
            "(https://github.com/setdef/Cutter/blob/trunk/docs/how-to/patch-release.md)"
    BY_HAND = "cherry-pick each fix onto %<shown>s yourself, with `git cherry-pick -x`, as #{GUIDE} shows".freeze
    AFTER = "The next green run there takes every fix it lacks, and closes this issue."

    # What to do, by what keeps the fixes away, with the branch's name as code
    # at each %<shown>s.
    TODOS = {
      red: "Put %<shown>s right with a commit of your own. #{AFTER} If nobody uses that version any more, give it a " \
           "last day under `end-of-life`, as [Backports](#{ReleaseConcerns::REFERENCE}/backports.md) shows.",
      refused: "When a fix conflicts, #{BY_HAND}. When GitHub refused the push, [let Cutter push]" \
               "(#{ReleaseConcerns::REFERENCE}/README.md#let-cutter-push-to-trunk). #{AFTER}",
      unread: "Give the `release` job the [permissions](#{ReleaseConcerns::REFERENCE}/release.md#permissions) that " \
              "it needs. #{AFTER}",
      skipped: "Cherry-pick each of those fixes onto %<shown>s yourself, with `git cherry-pick -x`, as #{GUIDE} " \
               "shows. If there is no %<shown>s yet, make it at that version's newest tag. Cutter closes this issue " \
               "once a run there finds no fix that it has to skip.",
      app: "Give Cutter [a GitHub App](#{ReleaseConcerns::REFERENCE}/github-app.md), or #{BY_HAND}. If there is no " \
           "%<shown>s yet, make it at that version's newest tag, and Cutter goes on from there."
    }.freeze

    def self.key(line) = "carry #{line}"

    def self.shown(line) = Issues::Literal.new(line.to_s).span

    def self.red(line, summary) = build(:red, line, summary)

    def self.refused(line, summary) = build(:refused, line, summary)

    def self.unread(line, summary) = build(:unread, line, summary)

    def self.app(line, summary) = build(:app, line, summary)

    def self.skipped(line, summary) = build(:skipped, line, summary)

    def self.build(kind, line, summary)
      shown = shown(line)
      Issues::Concern.new(
        key: key(line), title: "Fixes wait for #{shown}", happened: [summary],
        tried: "Cutter tried to bring the fixes that trunk released to #{shown}, as [What Cutter does]" \
               "(#{ReleaseConcerns::REFERENCE}/backports.md#what-cutter-does) says.",
        todo: format(TODOS.fetch(kind), shown:)
      )
    end
    private_class_method :build
  end
end
