# frozen_string_literal: true

require "test_helper"
require "support/hook_folders"
require "tasks/hook_installer"

class HookInstallerTest < Minitest::Test
  include HookFolders

  def test_writes_the_hook_where_none_exists
    hook = hook_in("hooks")

    assert install(hook).written
    assert_equal HookInstaller::BODY, File.read(hook)
  end

  def test_makes_the_hook_executable
    hook = hook_in("hooks")
    requests = []
    HookInstaller.new(hook, git_directory, chmod: ->(mode, path) { requests << [mode, path] }).install

    assert_equal [[0o755, hook]], requests
  end

  def test_says_where_it_wrote_the_hook
    hook = hook_in("hooks")

    assert_equal "Installed #{hook}, which runs bundle exec rake before each commit.", install(hook).message
  end

  def test_writes_again_over_the_hook_it_wrote
    hook = hook_in("hooks")
    _first, again = Array.new(2) { install(hook) }

    assert again.written
    assert_equal HookInstaller::BODY, File.read(hook)
  end

  def test_writes_in_a_folder_inside_the_git_directory_that_does_not_exist_yet
    hook = hook_in("custom")

    assert install(hook).written
    assert_path_exists hook
  end
end
