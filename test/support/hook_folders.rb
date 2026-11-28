# frozen_string_literal: true

require "fileutils"
require "tmpdir"

# Temporary folders laid out like a clone: a root, holding a repository whose
# git directory is where a hook belongs.
module HookFolders
  def setup
    super
    @root = File.realpath(Dir.mktmpdir)
    FileUtils.mkdir_p(git_directory)
  end

  def teardown
    FileUtils.remove_entry(root)
    super
  end

  private

  attr_reader :root

  def git_directory
    File.join(root, "repository", ".git")
  end

  def install(hook)
    HookInstaller.new(hook, git_directory).install
  end

  def hook_in(*folders)
    File.join(git_directory, *folders, "pre-commit")
  end

  def existing_hook(text)
    hook_in("hooks").tap do |hook|
      FileUtils.mkdir_p(File.dirname(hook))
      File.write(hook, text)
    end
  end

  def broken_symlink_hook
    hook_in("hooks").tap do |hook|
      FileUtils.mkdir_p(File.dirname(hook))
      File.symlink(File.join(root, "missing"), hook)
    end
  end

  def shared_hook
    File.join(root, "shared-hooks", "pre-commit").tap { |hook| FileUtils.mkdir_p(File.dirname(hook)) }
  end
end
