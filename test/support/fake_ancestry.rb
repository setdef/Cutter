# frozen_string_literal: true

module FakeAncestry
  def ancestor?(commit, descendant)
    @requests << :ancestor?
    # GitHub counts the parent of a version commit, and what comes before it,
    # as before that one, whichever branch has it.
    commit == @held.beside[descendant] || reached?(standing(commit), standing(descendant))
  end

  def place(commit, other)
    @requests << :place
    return :over if @held.beside[commit] == other

    :before if reached?(standing(commit), other)
  end

  def in_history?(commit, descendant)
    @requests << :in_history?
    tip = histories[descendant]&.tip || descendant
    commit == tip || reached?(commit, tip)
  end

  private

  def reached?(before, after) = histories.values.any? { it.before?(before, after) }

  def standing(commit)
    # A version commit that no branch holds stands where its parent does.
    @held.beside.fetch(commit, commit)
  end
end
