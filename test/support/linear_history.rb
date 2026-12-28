# frozen_string_literal: true

require "cutter/build_cop/commit"

class LinearHistory
  def initialize(shas)
    # A branch's commits, oldest first, each the parent of the next.
    @shas = shas
  end

  def tip = @shas.last

  def hold?(commit) = @shas.include?(commit)

  def before?(commit, descendant) = @shas.take(@shas.index(descendant) || 0).include?(commit)

  def upto(head, messages)
    @shas.take(@shas.index(head) + 1).then { [nil, *it] }.each_cons(2).map do |parent, sha|
      Cutter::BuildCop::Commit.new(sha:, message: messages.fetch(sha, ""), parents: [parent].compact)
    end
  end

  def between(base, head, messages = {})
    first, last = [base, head].map { @shas.index(it) }
    @shas[first..last].each_cons(2).map do |parent, sha|
      Cutter::BuildCop::Commit.new(sha:, message: messages.fetch(sha, ""), parents: [parent])
    end
  end
end
