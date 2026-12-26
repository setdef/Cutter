# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"

module Cutter
  module ReleaseConcerns
    # The keys of the problems of `stable`, and of a run for a branch that
    # can't tag its commit without a GitHub App.
    STABLE = "release stable"
    APP = "release app"
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/release.md"
    # What a run tried when it needs the App: a tag, or a version commit's
    # push, which the run's token is refused for the same reason.
    TAGGING = "A run for a branch tried to tag its commit and release it, and GitHub refused the run's token the " \
              "tag, at a commit whose workflow files differ from those on the default branch."
    WRITING = "A run for a branch tried to push a version commit, which writes the version it would release into " \
              "the files that the version-files setting declares, and GitHub refused the run's token that push, to a " \
              "branch whose workflow files differ from those on the default branch."

    def self.key(tag) = "release #{tag}"

    def self.title(tag) = "Cutter can't finish the release of #{Issues::Literal.new(tag.to_s).span}"

    def self.waiting(tag, message)
      shown = Issues::Literal.new(tag.to_s).span
      Issues::Concern.new(
        key: key(tag), title: title(tag), happened: [message],
        tried: "Cutter ran the release workflow for #{shown}, and a request to GitHub failed before it finished " \
               "the release, as the lines under What happened say.",
        todo: "The release of #{shown} waits for the release job to run again, so run it again. No later run " \
              "finishes it by itself, since a run for a branch finishes only a release that GitHub has published. " \
              "Cutter closes this issue once a run finds the release published and recorded."
      )
    end

    def self.branch_key(branch) = "release branch #{branch}"

    def self.branch(name, message)
      shown = Issues::Literal.new(name).span
      Issues::Concern.new(
        key: branch_key(name), title: "Cutter can't release from #{shown}", happened: [message],
        tried: "A run for #{shown} tried to release its commit, or to write a version commit, and GitHub refused a " \
               "request that every such run makes.",
        todo: "Put right what GitHub refused: the calling job's [permissions](#{REFERENCE}#permissions), a rule on " \
              "tags or on the branch, or the [GitHub App](#{REFERENCE}#a-github-app). The next run for #{shown} " \
              "then releases what waits. Cutter closes this issue once a run releases a commit of #{shown}."
      )
    end

    def self.unpublished(tag, message)
      shown = Issues::Literal.new(tag.to_s).span
      Issues::Concern.new(
        key: key(tag), title: title(tag), happened: [message],
        tried: "A run for a branch tagged its commit #{shown}, and a request to GitHub failed before the run " \
               "published the release.",
        todo: "Run the release job of the run named below again, before a later commit is released: it publishes " \
              "the release of #{shown} from the tag, which no later commit's run does. Once a later commit is " \
              "released, its release lists these changes under its own version, so close this issue. Cutter closes " \
              "it once a run finds the release of #{shown} published and recorded."
      )
    end

    def self.release(tag, message)
      shown = Issues::Literal.new(tag.to_s).span
      Issues::Concern.new(
        key: key(tag), title: title(tag), happened: [message],
        tried: "Cutter ran the release workflow for #{shown}: its checks, and, once they passed, the release, the " \
               "record on each branch, and the move of the branch for the newest stable release, as far as the lines " \
               "under What happened say.",
        todo: "Put right what the lines under What happened say, as [Why a run stops](#{REFERENCE}#why-a-run-stops) " \
              "explains each message, then run the release job again, or push a new tag. Cutter closes this issue " \
              "once a run finds the release of #{shown} published and recorded."
      )
    end

    def self.stable(name, message)
      shown = Issues::Literal.new(name).span
      Issues::Concern.new(
        key: STABLE, title: "Cutter can't move #{shown} to the highest release", happened: [message],
        tried: "Cutter recorded the release, and then tried to move #{shown} to it, as " \
               "[Moving `stable`](#{REFERENCE}#moving-stable) says.",
        todo: "Give the release workflow a GitHub App with the `app-id` input and the `app-private-key` secret, " \
              "put right what GitHub refused, or move #{shown} yourself. Cutter closes this issue once a run finds " \
              "#{shown} at the highest release."
      )
    end

    def self.app(message, tried = TAGGING)
      Issues::Concern.new(
        key: APP, title: "Cutter can't release a commit whose workflow files differ from the default branch's",
        happened: [message], tried:,
        todo: "Give the release workflow a GitHub App with the `app-id` input and the `app-private-key` secret, as " \
              "[A GitHub App](#{REFERENCE}#a-github-app) says. Without one, a later commit's run releases the " \
              "changes once GitHub takes its push and its tag from the run's token, as it does where each of the " \
              "commit's workflow files is at the tip of a branch. Cutter closes this issue once a run publishes a " \
              "release."
      )
    end
  end
end
