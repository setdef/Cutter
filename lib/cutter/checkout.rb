# frozen_string_literal: true

require_relative "build_cop/reversal"
require_relative "checkout_file"
require_relative "fetch_answer"
require_relative "past"

module Cutter
  class Checkout
    # The account GitHub shows as the actor of what the run's token does,
    # with its user ID's noreply address. git takes these variables over any
    # setting.
    IDENTITY = { "GIT_AUTHOR_NAME" => "github-actions[bot]", "GIT_COMMITTER_NAME" => "github-actions[bot]",
                 "GIT_AUTHOR_EMAIL" => "41898282+github-actions[bot]@users.noreply.github.com",
                 "GIT_COMMITTER_EMAIL" => "41898282+github-actions[bot]@users.noreply.github.com" }.freeze

    def initialize(git, folder, remote)
      @git = git
      @folder = folder
      @remote = remote
    end

    # @dynamic folder
    attr_reader :folder

    def fetch(*commits, depth: 1)
      @git.run(%w[init -q])
      # The checkout holds each file's bytes as trunk has them, whatever the
      # machine's git converts line endings to, as Git for Windows does.
      @git.run(%w[config core.autocrlf false])
      @remote.fetch(@git, *commits, depth:)
      # FETCH_HEAD names the branch's tip first, before the other commits.
      @git.run(%w[checkout -q --force --detach FETCH_HEAD])
      @git.run(%w[clean -q -ffdx])
    end

    def branch = @remote.branch

    def tip = @git.run(%w[rev-parse HEAD]).strip

    def read(path) = place(path)&.then { File.binread(it).force_encoding(Encoding::UTF_8) }

    def write(path, text) = File.binwrite(place(path).to_s, text)

    def stage
      @git.run(%w[add -A])
      @git.run(%w[diff --cached --name-only -z --no-renames]).split("\0")
    end

    def undoes?(later, commit)
      # A commit that undoes another holds the tree that the revert of the
      # other makes on the commit's own parent, so each is needed with its
      # parent, which the branch's tip may be far ahead of.
      FetchAnswer.guarding(branch) { fetch(later, commit, depth: 2) }
      BuildCop::Reversal.new(@git, commit, "#{later}^").tree == @git.run(["rev-parse", "#{later}^{tree}"]).strip
    end

    def past(release, commit)
      @git.run(%w[init -q])
      # The release's commit comes along for its files' texts, which are what
      # the first commit after it changed.
      released = release.commit
      FetchAnswer.guarding(branch) { @remote.fetch_since(@git, release.tag, released, commit) }
      Past.new(@git, released, commit)
    end

    def commit(message) = @git.run(["commit", "-q", "-m", message], variables: IDENTITY)

    def push = @remote.push(@git)

    def push_with(credentials) = @remote.push(@git, credentials)

    private

    def place(path) = CheckoutFile.new(@folder, path).place
  end
end
