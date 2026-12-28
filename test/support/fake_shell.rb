# frozen_string_literal: true

require "json"
require "cutter/npm_account/reply"

class FakeShell
  Place = Data.define(:url, :home)
  ERROR = ->(error) { Cutter::NpmAccount::Reply.new(JSON.pretty_generate({ "error" => error }), "", false) }

  def initialize(answers = {}, version: "11.20.0")
    # Stands in for the person's npm. Each command line, by how it starts, gets
    # the answers a test gives it in turn, the last one again and again: npm's
    # error, or what it writes on standard output. Unless a test says
    # otherwise, it has no package that the registry doesn't show.
    @answers = { "view" => [{ "code" => "E404" }], **answers }
    @version = version
    @asked = []
    @place = nil
  end

  attr_reader :version, :asked

  def at(url, home)
    # The registry that npm asks, and where it keeps its files.
    @place = Place.new(url, home)
    self
  end

  def url = @place.url

  def home = @place.home

  def run(words)
    asked << words.join(" ")
    given = answer(asked.last)
    given.is_a?(Hash) ? ERROR.call(given) : Cutter::NpmAccount::Reply.new(given, "", true)
  end

  def log_in
    # The answer of `login` is whether the person did.
    asked << "login"
    @answers.fetch("login", [true]).first
  end

  private

  def answer(line)
    start = @answers.keys.find { line.start_with?(it) }
    first, *rest = @answers.fetch(start, [""])
    @answers[start] = rest if rest.any?
    first
  end
end
