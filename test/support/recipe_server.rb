# frozen_string_literal: true

require "fileutils"
require "json"
require "stringio"
require "cutter/anonymous"
require "cutter/checkouts"
require "cutter/recipes/project"
require "support/bare_trunk"
require "support/git_itself"

class RecipeServer < BareTrunk
  # What GitHub says of the project.
  SAID = { "full_name" => "acme/invoice", "description" => "Sends invoices.",
           "license" => { "spdx_id" => "MIT" } }.freeze

  def self.serve(files, name = "acme/shelf")
    path = ENV.fetch("PATH")
    ENV["PATH"] = GitItself.first_in(path)
    Dir.mktmpdir { |root| yield new(root, name).tap { it.push(files) } }
  ensure
    ENV["PATH"] = path
  end

  def link(path, target)
    # A symbolic link is a file whose text is the target, with a mode of its
    # own.
    push({ path => target })
    text = BareTrunk.git("--git-dir", url, "rev-parse", "trunk:#{path}").strip
    steps = [["update-index", "--cacheinfo", "120000,#{text},#{path}"], %w[commit -q -m link],
             %w[push -q origin HEAD:trunk]]
    Dir.mktmpdir { commit_from(it, {}, steps) }
  end

  def project(name)
    @project ||= Cutter::Recipes::Project.new(SAID.merge("full_name" => name))
  end

  def checkout(_name, folder)
    FileUtils.mkdir_p(folder)
    Cutter::Checkouts.new(url:, folder:, credentials: Cutter::Anonymous, log: StringIO.new).call("trunk")
  end
end
