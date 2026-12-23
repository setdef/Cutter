# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/scratch_repository"
require "tasks/project_ruby_files"

class ProjectRubyFilesTest < Minitest::Test
  NOT_RUBY = {
    "README.md" => "ruby\n",
    "bin/setup" => "#!/bin/sh\n",
    "logo.png" => [255, 0, 254].pack("C*"),
    "notes" => "puts 1\n#!/usr/bin/env ruby\n",
    "empty" => ""
  }.freeze

  def test_lists_a_tracked_file_that_ends_in_rb_wherever_it_is
    assert_selects %w[lib/a.rb tasks/deep/b.rb], { "lib/a.rb" => "", "tasks/deep/b.rb" => "" }
  end

  def test_lists_the_files_that_ruby_tools_name_without_an_extension
    assert_selects %w[Gemfile Rakefile Steepfile sub/Rakefile],
                   { "Rakefile" => "", "Gemfile" => "", "Steepfile" => "", "sub/Rakefile" => "" }
  end

  def test_lists_a_tracked_file_whose_first_line_is_a_ruby_shebang
    assert_selects %w[exe/direct exe/env],
                   { "exe/direct" => "#!/usr/bin/ruby\n", "exe/env" => "#!/usr/bin/env ruby\nputs 1\n" }
  end

  def test_leaves_out_a_tracked_file_that_is_not_ruby
    assert_selects [], NOT_RUBY
  end

  def test_lists_a_file_that_git_neither_tracks_nor_ignores
    assert_selects %w[lib/deep/new.rb tool lib/a.rb], { "lib/a.rb" => "" },
                   untracked: { "lib/deep/new.rb" => "", "tool" => "#!/usr/bin/env ruby\n" }
  end

  def test_leaves_out_an_untracked_file_that_git_ignores
    assert_selects %w[lib/a.rb], { ".gitignore" => "/build/\n", "lib/a.rb" => "" },
                   untracked: { "build/out.rb" => "", "build/tool" => "#!/usr/bin/env ruby\n" }
  end

  def test_leaves_out_a_tracked_file_that_is_no_longer_in_the_folder
    assert_selects %w[lib/a.rb], { "lib/a.rb" => "", "lib/gone.rb" => "" }, removed: %w[lib/gone.rb]
  end

  def test_stops_when_git_cannot_list_the_files
    ArtifactFolder.open({}) do |folder|
      error = assert_raises(RuntimeError) { ProjectRubyFiles.new(File.join(folder, "missing")).paths }

      assert_match(/\Agit ls-files failed in /, error.message)
    end
  end

  private

  def assert_selects(paths, tracked, **others)
    ScratchRepository.open(tracked, **others) { |folder| assert_equal paths, ProjectRubyFiles.new(folder).paths }
  end
end
