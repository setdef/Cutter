# frozen_string_literal: true

require_relative "app_source"

class CommitBuild
  def initialize(root, version, shell)
    @root = root
    @version = version
    @shell = shell
  end

  def copy(folder)
    File.join(folder, "cutter").tap { AppSource.new(@root, @version, commit).write(it) }
  end

  def archive(folder)
    File.join(folder, "cutter-#{name}.tar.gz").tap do |file|
      git(["archive", "--format=tar.gz", "--prefix=cutter-#{name}/", "--output=#{file}", commit])
    end
  end

  def try(program)
    expected = "cutter #{name}"
    shown = @shell.read(program, "--version").chomp
    raise "the app shows #{shown}, not #{expected}" unless shown == expected

    @shell.read(program, "lint", "-C", @root)
  end

  private

  def name = @version.empty? ? commit[0, 7].to_s : @version

  def commit = @commit ||= git(%w[rev-parse HEAD]).chomp

  def git(command) = @shell.read("git", "-C", @root, *command)
end
