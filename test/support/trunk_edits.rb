# frozen_string_literal: true

module TrunkEdits
  # What people and Cutter do to a BareTrunk, each from a clone of their own.
  PUSH = %w[push -q origin HEAD:trunk].freeze

  def push_as(email, files, message)
    author = ["-c", "user.name=bot", "-c", "user.email=#{email}"]
    from_clone(files, %w[add -A], [*author, "commit", "-q", "-m", message])
  end

  def pull_onto(files)
    # Someone committed before the newest commit reached them, and pulled, so
    # that commit is the merge's second parent.
    from_clone(files, %w[checkout -q -b mine HEAD~1], %w[commit -q -a -m mine], %w[merge -q --no-edit trunk])
  end

  def rename(from, to) = from_clone({}, ["mv", from, to], %w[commit -q -m rename])

  def tag(name) = BareTrunk.git("--git-dir", url, "tag", "-a", name, "-m", name, "trunk")

  private

  def from_clone(files, *steps) = Dir.mktmpdir { |clone| commit_from(clone, files, [*steps, PUSH]) }
end
