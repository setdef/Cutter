# frozen_string_literal: true

require "test_helper"
require "support/hook_folders"
require "tasks/hook_installer"

class HookInstallerLocationTest < Minitest::Test
  include HookFolders

  def test_creates_no_outside_folder_that_does_not_exist_yet
    refute install(File.join(root, "not", "yet", "pre-commit")).written
    refute_path_exists File.join(root, "not")
  end

  def test_writes_through_a_symlink_that_resolves_inside_the_git_directory
    folder = File.join(git_directory, "hooks")
    FileUtils.mkdir_p(folder)
    File.symlink(folder, File.join(root, "link"))

    assert install(File.join(root, "link", "pre-commit")).written
    assert_path_exists File.join(folder, "pre-commit")
  end

  def test_leaves_alone_a_symlink_inside_the_git_directory_that_resolves_outside
    hook = shared_hook
    File.symlink(File.dirname(hook), File.join(git_directory, "hooks"))

    refute install(hook_in("hooks")).written
    refute_path_exists hook
  end
end
