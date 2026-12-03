# frozen_string_literal: true

require_relative "issues/concern"
require_relative "issues/literal"

module Cutter
  module LineConcerns
    PUT_RIGHT = "Once a CI run on its tip passes, Cutter carries every fix it lacks, in order."
    REVERT = "The revert keeps the fix's `(cherry picked from commit SHA)` line on the branch, so Cutter doesn't " \
             "carry that fix there again."
    APP = "Give the release workflow a GitHub App, with the `app-id` input and the `app-private-key` secret, " \
          "which GitHub needs for any branch whose workflow files differ from the default branch's. Or put the " \
          "branch right yourself: cut it from the newest tag of its minor version, and cherry-pick each fix onto " \
          "it with `git cherry-pick -x`."

    # Each issue's words after the line's name, what Cutter tried, and what to
    # do, with the line's name as code at each %<shown>s.
    TEXTS = {
      red: ["is red, and fixes wait for it",
            "Cutter carried no fix onto %<shown>s, and started no CI run there.",
            "Put %<shown>s right with a commit of your own. #{PUT_RIGHT} If nobody uses that version any more, " \
            "delete the branch, which retires the line."],
      waiting: ["waits for a revert of a fix",
                "Cutter carried no other fix onto %<shown>s.",
                "Have the build cop guard %<shown>s with `revert: true`, which reverts the fix there, or revert " \
                "it with `git revert`. #{REVERT}"],
      refused: ["can't take carried fixes, and they wait for you",
                "Cutter carried fixes onto %<shown>s, and GitHub refused them.",
                "Look at what GitHub answered above. Every run's push is refused when a rule on the branch stops " \
                "`github-actions[bot]`, when the token may not push, and when the GitHub App isn't installed on " \
                "the repository. Put that right, or cherry-pick each fix onto %<shown>s yourself with " \
                "`git cherry-pick -x`. #{PUT_RIGHT}"],
      unread: ["can't be read, and fixes wait for you",
               "Cutter carried no fix onto %<shown>s, since GitHub refused its fetch of trunk's commits.",
               "Look at what GitHub answered above. GitHub refuses the fetch every run when the token may not " \
               "read the repository, as when the job that calls the release workflow grants no `contents` " \
               "permission. Put that right, or cherry-pick each fix onto %<shown>s yourself with " \
               "`git cherry-pick -x`. #{PUT_RIGHT}"],
      carry_app: ["needs a GitHub App, and fixes wait for it", "Cutter carried no fix onto %<shown>s.", APP],
      cut_app: ["needs a GitHub App, and fixes wait for it", "Cutter cut no %<shown>s.", APP],
      uncut: ["was not cut, and fixes for it wait for you",
              "Cutter cut no %<shown>s, and cuts a line only in the run that publishes the version that begins it.",
              "Cut %<shown>s from the newest tag of its minor version, with `git switch -c BRANCH TAG` and " \
              "`git push origin BRANCH`. #{PUT_RIGHT}"]
    }.freeze

    def self.key(line) = "carry #{line}"

    def self.red(line, summary) = build(:red, line, summary)

    def self.waiting(line, summary) = build(:waiting, line, summary)

    def self.refused(line, summary) = build(:refused, line, summary)

    def self.unread(line, summary) = build(:unread, line, summary)

    def self.app(line, summary, did) = build(:"#{did}_app", line, summary)

    def self.uncut(line, summary) = build(:uncut, line, summary)

    def self.shown(line) = Issues::Literal.new(line.to_s).span

    def self.build(kind, line, summary)
      shown = shown(line)
      words = TEXTS.fetch(kind)
      Issues::Concern.new(key: key(line), title: "#{shown} #{words.fetch(0)}", happened: [summary],
                          tried: format(words.fetch(1), shown:), todo: format(words.fetch(2), shown:))
    end
    private_class_method :build
  end
end
