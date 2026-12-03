# frozen_string_literal: true

require_relative "packages"
require_relative "tagged"

module Cutter
  class RecordedRelease
    def initialize(env)
      @env = env
    end

    def project = Packages.from(@env).of_tag(name)

    def tag = project.tag(name)

    def tagged = Tagged.new(tag, @env.fetch("GITHUB_SHA"))

    private

    def name = @env.fetch("GITHUB_REF_NAME")
  end
end
