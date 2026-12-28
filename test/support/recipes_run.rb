# frozen_string_literal: true

require "json"
require "stringio"
require "cutter/recipes/place"
require "cutter/recipes/releases"
require "cutter/recipes/supply"
require "cutter/recipes_step"
require "cutter/step"
require "cutter/told_releases"
require "support/fake_release_files"
require "support/recording_desk"
require "support/step_environment"

# A run of the step that puts a release in a package manager's recipes, with
# what it wrote on standard output and in the summary, and the desk it told.
RecipesRun = Data.define(:out, :summary, :desk)

class RecipesRun
  REPOSITORY = "acme/shelf"

  def self.of(channel, place, files)
    # The files of each release by its tag. The run published those that have
    # files; the others are releases from before.
    desk = RecordingDesk.new
    wrote = stepping do |step|
      Cutter::RecipesStep.new(output(published(files)), channel.job, step)
                         .run(supply(files, place), Cutter::ToldReleases.new(desk, step, channel))
    end
    new(*wrote, desk)
  end

  def self.supply(files, place)
    Cutter::Recipes::Supply.new(Cutter::Recipes::Releases.new("acme/invoice", FakeReleaseFiles.new(files)), place)
  end

  def self.published(files) = files.reject { |tag, found| tag.empty? || found == {} }.keys

  def self.output(tags) = JSON.generate(tags.to_h { [it[%r{\A.*/}].to_s, { "tag" => it }] })

  def self.stepping
    out = StringIO.new
    StepEnvironment.open do |env|
      yield Cutter::Step.new(env, out)
      [out.string, File.read(env.fetch("GITHUB_STEP_SUMMARY"))]
    end
  end

  def warnings = out.lines(chomp: true).filter_map { it[/\A::warning::(.*)\z/, 1] }

  def issues
    # The titles of the issues that the step files, and the keys of those that
    # it closes.
    [desk.concerns.map(&:title), desk.cleared]
  end
end
