# frozen_string_literal: true

module Cutter
  module LostRace
    # git refuses a push itself when the branch has commits that the push
    # lacks: ones it knows, or ones it has never fetched. When the branch
    # changes while the push runs, the server refuses it, and words that by
    # its version of git, or in GitHub's case by the ref's lock.
    BEHIND = /\[rejected\] \((?:non-fast-forward|fetch first)\)/
    MOVED = /incorrect old value provided|reference already exists/
    LOCK = /cannot lock ref '[^']*': (?:is at \h+ but expected \h+|#{MOVED}|Unable to create '[^']*': File exists\.)/
    # git's line, with --porcelain, for a push that another one beat to the
    # branch.
    LINE = /^!\t[^\t]*\t(?:#{BEHIND}|\[remote rejected\] \((?:#{MOVED}|#{LOCK})\))$/

    def self.in?(out) = LINE.match?(out)
  end
end
