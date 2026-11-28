# frozen_string_literal: true

require "test_helper"
require "support/hook_folders"
require "tasks/hook_installer"

class HookInstallerForeignTest < Minitest::Test
  include HookFolders

  def test_leaves_a_foreign_hook_alone
    hook = existing_hook("#!/bin/sh\necho foreign\n")

    refute install(hook).written
    assert_equal "#!/bin/sh\necho foreign\n", File.read(hook)
  end

  def test_says_why_it_left_a_foreign_hook_alone
    hook = existing_hook("#!/bin/sh\necho foreign\n")

    assert_includes install(hook).message, "Left #{hook} alone: it is not the hook bin/setup writes"
  end

  def test_gives_the_line_to_add_to_a_foreign_hook
    assert_includes install(existing_hook("#!/bin/sh\n")).message, "'mise exec -- bundle exec rake'"
  end

  def test_leaves_a_broken_symlink_alone
    hook = broken_symlink_hook

    refute install(hook).written
    refute_path_exists File.readlink(hook)
  end
end
