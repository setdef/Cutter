# frozen_string_literal: true

# The commit that a test names as the copy of commit `number` on its parent.
# No branch reaches it.
Stray = Data.define(:number) do
  def copied = [number, number - 1]
end

class StrayCommit
  def initialize(folder, shas)
    @folder = folder
    @shas = shas
  end

  def sha(stray) = commit_of(*@shas.values_at(*stray.copied))

  private

  def commit_of(model, parent)
    tree = output("rev-parse", "#{model}^{tree}")
    output("-c", "user.name=Stray", "-c", "user.email=stray@example.test",
           "commit-tree", tree, "-p", parent, "-m", "docs: edit the changelog")
  end

  def output(*arguments) = IO.popen(["git", "-C", @folder, *arguments], &:read).strip
end
