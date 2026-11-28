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

  def initialize(root)
    @root = root
    BareTrunk.git("init", "-q", "--bare", "-b", "trunk", url)
  end

  def server_url
    # A folder's URL has three slashes before a path that starts with a drive,
    # such as `C:/`, or with a slash.
    "file:///#{@root.delete_prefix('/')}"
  end

  def url = File.join(@root, "acme", "invoice.git")

  def push(files, message = "feat: change things")
    Dir.mktmpdir { |clone| commit_from(clone, files, message) }
  end

  def file(path) = BareTrunk.git("--git-dir", url, "show", "trunk:#{path}")

  def log = BareTrunk.git("--git-dir", url, "log", "--format=%s <%an> <%ae>", "trunk").lines(chomp: true)

  private

  def commit_from(clone, files, message)
    # The clone is the pusher's own, as someone else's would be.
    BareTrunk.git("clone", "-q", url, clone)
    files.each { |path, content| BareTrunk.write(clone, path, content) }
    [%w[add -A], ["commit", "-q", "-m", message], %w[push -q origin HEAD:trunk]].each do |step|
      BareTrunk.git("-C", clone, *step)
    end
  end
end
