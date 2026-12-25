# frozen_string_literal: true

require "fileutils"
require "open3"
require "shellwords"
require "support/child_ruby"
require "support/scratch_repository"

class HookedCheckout
  # git's settings for a commit, so that it needs no identity from the machine
  # that runs the tests.
  IDENTITY = ["-c", "user.name=Ada", "-c", "user.email=ada@example.com"].freeze
  # The hook does what a test does with a scratch repository, after loading
  # the suite's isolation.
  SCRATCH = 'ScratchRepository.open({ "Gemfile" => "# A fixture\n" }) { }'
  SUITE = [Gem.ruby, "-I", File.expand_path("..", __dir__), "-r", "support/git_isolation",
           "-r", "support/scratch_repository", "-e", SCRATCH].freeze

  # What `state` answers for a checkout the hook did nothing to: a repository
  # that is not bare, and an index of the one committed file.
  UNTOUCHED = ["false\n", "README.md\n"].freeze

  def self.open
    ScratchRepository.open({ "README.md" => "# Invoice\n" }) do |folder|
      yield new(folder).tap(&:commit).install_hook
    end
  end

  def initialize(folder)
    @folder = folder
  end

  def install_hook
    hook = File.join(@folder, ".git", "hooks", "pre-commit")
    FileUtils.mkdir_p(File.dirname(hook))
    File.write(hook, "#!/bin/sh\nexec #{Shellwords.join(SUITE)}\n", mode: "wb", perm: 0o755)
    self
  end

  def linked_worktree
    tree = File.join(@folder, "linked")
    output("worktree", "add", "--quiet", "--detach", tree)
    self.class.new(tree)
  end

  def commit
    # `--all` has git hand the hook a temporary index, which the commit is made
    # from afterward. The hook's Ruby needs no gem, and loads its files before
    # Bundler could choose the versions of the default gems they require.
    Open3.capture2e(ChildRuby::UNBUNDLED, "git", *IDENTITY, "commit", "--all", "--allow-empty", "-m", "Add",
                    chdir: @folder)
  end

  def state = [output("config", "core.bare"), output("ls-files")]

  private

  def output(*) = Open3.capture2("git", *, chdir: @folder).first
end
