# frozen_string_literal: true

require "cutter/pypi/refusal"

class FakePyPI
  def initialize(held: {}, said: {})
    # The projects a fake PyPI has, each a map of its files to their digests,
    # and what is wrong: with the token, under its own name, and with a check
    # or an upload of a file, under `check` or `publish` and its name.
    @held = held
    @said = said
    @published = []
    @tokens = 0
  end

  attr_reader :published, :tokens

  def for(audience) = "id for #{audience}"

  def files(project) = @held[project]

  def token(id_token)
    raise Cutter::PyPI::Refusal, @said["token"] if @said.key?("token")

    "token #{@tokens += 1} for #{id_token}"
  end

  def check(wheel) = @said["check #{wheel}"]

  def publish(wheel, token)
    @published << "#{wheel} with #{token}"
    @said.fetch("publish #{wheel}") { take(wheel.project, wheel.name => wheel.integrity) }
  end

  private

  def take(project, file)
    @held = @held.merge(project => @held.fetch(project, {}).merge(file))
    nil
  end
end
