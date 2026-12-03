# frozen_string_literal: true

require "cutter/changes"
require "cutter/entry"
require "cutter/fix"
require "support/fake_lines"

module CarrierFixtures
  def self.fix(digit, text) = Cutter::Fix.new(digit * 40, Cutter::Changes.new([Cutter::Entry.new("Fixed", text)]))

  def self.commit(letter, message) = FakeLines.commit(letter * 40, message)

  def self.revert(commit) = commit("f", "revert: #{commit.subject}\n\nThis reverts commit #{commit.sha}.\n")

  ROUNDS = fix("1", "Rounds half to even.")
  DUE = fix("2", "Counts weekends.")
  # The line's own commits: a fix Cutter carried, and a person's.
  PICK = commit("d", "fix: round half to even\n\n(cherry picked from commit #{ROUNDS.sha})\n")
  PERSON = commit("e", "fix: round down on 1.0\n")
end
