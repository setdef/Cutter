# frozen_string_literal: true

require "fileutils"

class HookInstaller
  BODY = "#!/usr/bin/env bash\nexec mise exec -- bundle exec rake\n"
  GATE_LINE = "mise exec -- bundle exec rake"
  OUTSIDE = "it is outside this repository's git directory, where other repositories may share it"
  FOREIGN = "it is not the hook bin/setup writes"

  def initialize(hook, git_directory)
    @hook = hook
    @hooks_directory = ResolvedPath.new(File.dirname(hook))
    @git_directory = ResolvedPath.new(git_directory)
  end

  def install
    return Result.left_alone(@hooks_directory, OUTSIDE) unless @hooks_directory.inside?(@git_directory)
    return Result.left_alone(@hook, FOREIGN) if foreign_hook?

    write
  end

  private

  def foreign_hook?
    (File.exist?(@hook) || File.symlink?(@hook)) && (!File.file?(@hook) || File.read(@hook) != BODY)
  end

  def write
    FileUtils.mkdir_p(File.dirname(@hook))
    File.write(@hook, BODY)
    File.chmod(0o755, @hook)
    Result.installed(@hook)
  end

  # A path with its symlinks resolved, whose last folders may not exist yet.
  class ResolvedPath
    def initialize(path)
      pathname = Pathname(path).expand_path
      @path =
        if pathname.exist?
          pathname.realpath.to_s
        else
          File.join(self.class.new(pathname.dirname).to_s, pathname.basename.to_s)
        end
    end

    def inside?(folder)
      to_s.start_with?("#{folder}/")
    end

    def to_s
      @path
    end
  end

  # What the installer did, and what to tell the person who ran bin/setup.
  class Result
    def self.installed(hook)
      new(true, "Installed #{hook}, which runs bundle exec rake before each commit.")
    end

    def self.left_alone(subject, reason)
      new(false, "Left #{subject} alone: #{reason}, so the quality gate does not run before each commit. " \
                 "To run it, add '#{GATE_LINE}' to the pre-commit hook there.")
    end

    # @dynamic written, message
    attr_reader :written, :message

    def initialize(written, message)
      @written = written
      @message = message
    end
  end
end
