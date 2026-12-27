# frozen_string_literal: true

module FakeReleasedCommit
  def continue_from(commit)
    continued << commit
    # The branch has gone on from the commit's parent.
    nil
  end

  def continued
    # Each released commit that the checkout was told to make the next commit
    # on.
    @continued ||= []
  end

  def paths = @files.keys
end
