# frozen_string_literal: true

require_relative "run_token_try"

module Cutter
  class PlannedTag
    def initialize(github, tagged)
      @github = github
      @tagged = tagged
    end

    def make = (untagged unless there? || made?)

    private

    def name = @tagged.tag.to_s

    def commit = @tagged.commit

    def there? = @github.tags.key?(name)

    def made?
      tried = RunTokenTry.new(@github, commit)
      tried.refused? { @github.create_tag(name, commit) } ? made_with_app? : true
    end

    def made_with_app?
      app = @github.app?
      @github.create_tag_with_app(name, commit) if app
      app
    end

    def untagged
      "GitHub refused the run's token the tag #{name} at #{@tagged.short}, since a workflow file changed meanwhile. " \
        "Cutter takes its commit back and makes the version again, which it needn't with a GitHub App"
    end
  end
end
