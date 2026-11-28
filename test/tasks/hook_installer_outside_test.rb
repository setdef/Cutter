# frozen_string_literal: true

require "test_helper"
require "support/hook_folders"
require "tasks/hook_installer"

class HookInstallerOutsideTest < Minitest::Test
  include HookFolders

  def test_writes_nothing_in_a_hooks_folder_outside_the_git_directory
    hook = shared_hook

    refute install(hook).written
    refute_path_exists hook
  end

  def test_says_which_outside_folder_it_left_alone_and_why
    hook = shared_hook

    assert_includes install(hook).message,
                    "Left #{File.dirname(hook)} alone: it is outside this repository's git directory"
  end

  def test_gives_the_line_to_add_to_the_outside_folder_s_hook
    assert_includes install(shared_hook).message, "'mise exec -- bundle exec rake'"
  end

  def test_leaves_a_hook_in_an_outside_folder_as_it_is
    hook = shared_hook
    File.write(hook, "#!/bin/sh\necho shared\n")

    refute install(hook).written
    assert_equal "#!/bin/sh\necho shared\n", File.read(hook)
  end
end
