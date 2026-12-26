# frozen_string_literal: true

require "cutter/build_cop/commit"

class LinearHistory
  def initialize(shas)
    # A branch's commits, oldest first, each the parent of the next.
    @shas = shas
  end

  def hold?(commit) = @shas.include?(commit)

  def before?(commit, descendant) = @shas.take(@shas.index(descendant) || 0).include?(commit)

  def between(base, head, messages = {})
    # Up to the branch's tip, when `head` is no commit but the branch's name.
    first, last = [base, head].map { @shas.index(it) }
    @shas[first..last].each_cons(2).map do |parent, sha|
      Cutter::BuildCop::Commit.new(sha:, message: messages.fetch(sha, ""), parents: [parent])
    end
  end
end
