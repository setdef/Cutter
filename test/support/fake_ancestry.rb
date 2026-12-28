# frozen_string_literal: true

module FakeAncestry
  def place(commit, other)
    @requests << :place
    return :over if @held.beside[commit] == other

    :before if reached?(standing(commit), other)
  end

  def contains?(head, commit)
    @requests << :contains?
    head == commit || reached?(commit, head)
  end

  def in_history?(commit, descendant)
    @requests << :in_history?
    commit == descendant || reached?(commit, descendant)
  end

  private

  def reached?(before, after) = histories.values.any? { it.before?(before, after) }

  def standing(commit)
    # A version commit that no branch holds stands where its parent does.
    @held.beside.fetch(commit, commit)
  end
end
