# frozen_string_literal: true

require "tmpdir"
require "support/bare_trunk"

class LineServer
  def self.write(clone, files)
    files.each { |path, content| BareTrunk.write(clone, path, content) }
    BareTrunk.git("-C", clone, "add", "-A")
  end

  def initialize(trunk)
    @trunk = trunk
  end

  def cut(branch, commit) = git("branch", "--force", branch, commit)

  def delete(branch) = git("branch", "-D", branch)

  def tag(name, commit) = git("tag", "-a", name, "-m", name, commit)

  def move_beside(name, files, message)
    # Moves the tag to a commit on trunk's newest that no branch holds.
    git("tag", "-d", name)
    @trunk.push_to("beside", files, message)
    tip("beside").tap { tag(name, it) }.tap { delete("beside") }
  end

  def push_onto(branch, files, message) = change(branch, message) { LineServer.write(it, files) }

  def remove_from(branch, path) = change(branch, "docs: drop #{path}") { BareTrunk.git("-C", it, "rm", "-q", path) }

  def tip(branch) = git("rev-parse", branch).strip

  def message(branch) = git("log", "-1", "--format=%B", branch)

  def people(branch) = git("log", "-1", "--format=%an <%ae> | %cn <%ce>", branch).strip

  def subjects(branch) = git("log", "--format=%s", branch).lines(chomp: true)

  def file(path, branch) = git("show", "#{branch}:#{path}")

  private

  def change(branch, message)
    Dir.mktmpdir do |clone|
      BareTrunk.git("clone", "-q", "-b", branch, @trunk.url, clone)
      yield clone
      BareTrunk.git("-C", clone, "commit", "-q", "-m", message)
      BareTrunk.git("-C", clone, "push", "-q", "origin", "HEAD:#{branch}")
    end
  end

  def git(*) = BareTrunk.git("--git-dir", @trunk.url, *)
end
