# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"

class BareTrunk
  # Settings that keep each test's git the same on every machine.
  SETTINGS = ["-c", "core.autocrlf=false", "-c", "user.name=Ada", "-c", "user.email=ada@example.com"].freeze

  def self.open(files)
    Dir.mktmpdir { |root| yield new(root).tap { it.push(files) } }
  end

  def self.git(*) = Open3.capture2e("git", *SETTINGS, *).first

  def self.write(folder, path, content)
    file = File.join(folder, path)
    FileUtils.mkdir_p(File.dirname(file))
    File.binwrite(file, content)
  end

  def initialize(root, name = "acme/invoice")
    @root = root
    @name = name
    BareTrunk.git("init", "-q", "--bare", "-b", "trunk", url)
  end

  def server_url
    # A folder's URL has three slashes before a path that starts with a drive,
    # such as `C:/`, or with a slash.
    "file:///#{@root.delete_prefix('/')}"
  end

  def url = File.join(@root, "#{@name}.git")

  def push(files, message = "feat: change things") = push_to("trunk", files, message)

  def push_to(branch, files, message = "feat: change things")
    steps = [%w[add -A], ["commit", "-q", "-m", message], ["push", "-q", "origin", "HEAD:#{branch}"]]
    Dir.mktmpdir { |clone| commit_from(clone, files, steps) }
  end

  def revert(commit, message = nil)
    edit = message ? [["commit", "--amend", "-q", "-m", message]] : []
    steps = [["revert", "--no-edit", commit], *edit, %w[push -q origin HEAD:trunk]]
    Dir.mktmpdir { |clone| commit_from(clone, {}, steps) }
  end

  def file(path, branch = "trunk") = BareTrunk.git("--git-dir", url, "show", "#{branch}:#{path}")

  def log(branch = "trunk")
    BareTrunk.git("--git-dir", url, "log", "--format=%s <%an> <%ae>", branch).lines(chomp: true)
  end

  def shas = BareTrunk.git("--git-dir", url, "log", "--format=%H", "trunk").lines(chomp: true)

  private

  attr_reader :root

  def commit_from(clone, files, steps)
    # The clone is the pusher's own, as someone else's would be.
    BareTrunk.git("clone", "-q", url, clone)
    files.each { |path, content| BareTrunk.write(clone, path, content) }
    steps.each do |step|
      BareTrunk.git("-C", clone, *step)
    end
  end
end
