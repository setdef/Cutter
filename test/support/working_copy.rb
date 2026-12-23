# frozen_string_literal: true

class WorkingCopy
  def initialize(folder)
    @folder = folder
  end

  def check_out = git("reset", "--hard", "--quiet")

  def write(changelog) = File.write(path, changelog.to_s)

  def stage(changelog)
    write(changelog)
    git("add", "CHANGELOG.md")
  end

  def delete = File.delete(path)

  def stage_deletion = git("rm", "--quiet", "CHANGELOG.md")

  def unmerge
    # As a merge that conflicts leaves it: in the index at the stages of the two
    # sides, and at none that a commit could take.
    blob = IO.popen(["git", "-C", @folder, "rev-parse", "HEAD:CHANGELOG.md"], &:read).strip
    entries = File.join(@folder, ".git", "unmerged")
    File.binwrite(entries, "0 #{'0' * blob.size}\tCHANGELOG.md\n" \
                           "100644 #{blob} 2\tCHANGELOG.md\n100644 #{blob} 3\tCHANGELOG.md\n")
    git("update-index", "--index-info", in: entries)
  end

  def revert(commit)
    git("-c", "user.name=Reverter", "-c", "user.email=reverter@example.test", "revert", "--no-commit", commit)
  end

  private

  def path = File.join(@folder, "CHANGELOG.md")

  def git(*, **) = system("git", "-C", @folder, *, exception: true, **)
end
